package coop.assistant.server.images

import coop.assistant.server.odoo.Attachment
import coop.assistant.server.odoo.OdooDatabase
import kotlinx.coroutines.CoroutineDispatcher
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import org.slf4j.LoggerFactory
import java.awt.RenderingHints
import java.awt.image.BufferedImage
import java.io.ByteArrayOutputStream
import java.nio.file.Files
import java.nio.file.Path
import java.nio.file.StandardCopyOption
import javax.imageio.ImageIO

class ProductImage(
    val bytes: ByteArray,
    val contentType: String,
    val etag: String?,
)

/**
 * Product pictures at 256 px, as the Odoo module serves `image_256`.
 *
 * Odoo 12 keeps a 1024 px `image` (and a variant's `image_variant`); it is read
 * from the filestore, or from the database when stored there, then scaled down
 * and cached on disk under its checksum.
 */
class ProductImages(
    private val odoo: OdooDatabase,
    private val filestoreDir: Path?,
    private val cacheDir: Path?,
    /** Reads and writes the files. */
    private val io: CoroutineDispatcher = Dispatchers.IO,
    /** Resizes the pictures. */
    private val compute: CoroutineDispatcher = Dispatchers.Default,
) {
    private val log = LoggerFactory.getLogger(ProductImages::class.java)

    suspend fun image(productId: Int): ProductImage? {
        val attachment = odoo.productImage(productId) ?: return null
        val format = if (attachment.mimetype == "image/jpeg") "jpeg" else "png"
        val contentType = "image/$format"
        val cached = cacheFile(attachment, format)
        if (cached != null && withContext(io) { Files.isRegularFile(cached) }) {
            return ProductImage(withContext(io) { Files.readAllBytes(cached) }, contentType, attachment.checksum)
        }
        val original = original(attachment) ?: return null
        val resized = withContext(compute) { resize(original, format) } ?: return null
        if (cached != null) store(cached, resized)
        return ProductImage(resized, contentType, attachment.checksum)
    }

    private suspend fun original(attachment: Attachment): ByteArray? {
        attachment.storeFname?.let { name ->
            val dir = filestoreDir ?: return null
            val file = dir.resolve(name).normalize()
            if (!file.startsWith(dir.normalize())) return null
            return withContext(io) {
                if (Files.isRegularFile(file)) Files.readAllBytes(file) else null.also { log.warn("Missing filestore file {}", name) }
            }
        }
        return odoo.attachmentData(attachment.id)
    }

    private fun cacheFile(
        attachment: Attachment,
        format: String,
    ): Path? {
        val checksum = attachment.checksum?.takeIf { it.matches(CHECKSUM) } ?: return null
        return cacheDir?.resolve("$checksum-$SIZE.$format")
    }

    private suspend fun store(
        file: Path,
        bytes: ByteArray,
    ) = withContext(io) {
        try {
            Files.createDirectories(file.parent)
            val temporary = Files.createTempFile(file.parent, "image", ".tmp")
            Files.write(temporary, bytes)
            Files.move(temporary, file, StandardCopyOption.REPLACE_EXISTING, StandardCopyOption.ATOMIC_MOVE)
        } catch (e: java.io.IOException) {
            log.warn("Could not cache {}: {}", file, e.message)
        }
    }

    private companion object {
        const val SIZE = 256
        val CHECKSUM = Regex("[0-9a-f]{40}")

        /** [bytes] scaled to fit [SIZE] × [SIZE] (never enlarged), encoded as [format]; `null` if unreadable. */
        fun resize(
            bytes: ByteArray,
            format: String,
        ): ByteArray? {
            val source = ImageIO.read(bytes.inputStream()) ?: return null
            val scale = minOf(1.0, SIZE.toDouble() / maxOf(source.width, source.height))
            val width = maxOf(1, Math.round(source.width * scale).toInt())
            val height = maxOf(1, Math.round(source.height * scale).toInt())
            // JPEG has no alpha channel.
            val type = if (format == "jpeg") BufferedImage.TYPE_INT_RGB else BufferedImage.TYPE_INT_ARGB
            val target = BufferedImage(width, height, type)
            target.createGraphics().apply {
                setRenderingHint(RenderingHints.KEY_INTERPOLATION, RenderingHints.VALUE_INTERPOLATION_BICUBIC)
                setRenderingHint(RenderingHints.KEY_RENDERING, RenderingHints.VALUE_RENDER_QUALITY)
                drawImage(source, 0, 0, width, height, null)
                dispose()
            }
            return ByteArrayOutputStream().use { out ->
                ImageIO.write(target, format, out)
                out.toByteArray()
            }
        }
    }
}
