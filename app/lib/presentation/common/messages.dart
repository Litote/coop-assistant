import 'package:coop_assistant/data/network/coop_api.dart';
import 'package:coop_assistant/domain/model/product.dart';
import 'package:coop_assistant/domain/model/product_label.dart';
import 'package:coop_assistant/domain/prices/reference_price.dart';
import 'package:coop_assistant/domain/shifts/member_shifts.dart';
import 'package:coop_assistant/domain/shopping/shopping_list.dart';
import 'package:intl/intl.dart';

/// French message for a failed API call.
String errorMessage(String code) => switch (code) {
  CoopApiException.network => 'Connexion impossible. Vérifiez votre accès à Internet.',
  CoopApiException.notACoopServer => "Cette adresse n'est pas celle d'une coopérative compatible.",
  'INVALID_CREDENTIALS' => 'Identifiant ou mot de passe incorrect.',
  'MFA_NOT_SUPPORTED' => 'Les comptes protégés par une double authentification ne sont pas encore pris en charge.',
  'NOT_A_MEMBER' => "L'application est réservée aux coopérateurs et à leurs personnes associées.",
  'INVALID_CODE' => 'Code incorrect.',
  'CODE_EXPIRED' => 'Ce code a expiré. Demandez-en un nouveau.',
  'NO_EMAIL' => "Aucune adresse mail n'est connue pour ce compte : demandez à la coopérative d'en ajouter une.",
  'TOO_MANY_CODES' => 'Trop de codes envoyés. Réessayez dans quelques minutes.',
  'MAIL_UNAVAILABLE' => "Le code n'a pas pu être envoyé. Réessayez plus tard.",
  'SERVICE_UNAVAILABLE' =>
    'Les données de la coopérative sont en cours de mise à jour. Réessayez dans quelques minutes.',
  _ => 'Une erreur est survenue ($code). Réessayez plus tard.',
};

final _quantityFormat = NumberFormat('#.##', 'fr');
final _priceFormat = NumberFormat.currency(locale: 'fr', symbol: '€');
final _dayFormat = DateFormat('d MMM', 'fr');
final _dayYearFormat = DateFormat('d MMM y', 'fr');

/// "2" (pieces need no unit), "0,75 kg".
String quantityLabel(double quantity, String uom) =>
    isPieceUnit(uom) ? _quantityFormat.format(quantity) : '${_quantityFormat.format(quantity)} $uom';

/// "9,80 €"
String priceLabel(double amount) => _priceFormat.format(amount);

/// "4,90 €" — per unit of measure when the product is not sold by the piece.
String unitPriceLabel(double price, String uom) =>
    isPieceUnit(uom) ? _priceFormat.format(price) : '${_priceFormat.format(price)} / $uom';

/// [stock] as shown, to two decimals: a remainder of a few grams is no stock, not "-0 kg".
double _shownStock(double stock) => stock.abs() < 0.005 ? 0 : stock;

/// Whether Odoo counts less than nothing, once rounded as shown.
bool isNegativeStock(double stock) => _shownStock(stock) < 0;

/// "Stock estimé : 12", "Stock estimé : 3,5 kg"; "Stock estimé : indisponible" when negative.
String stockLabel(double stock, String uom) =>
    'Stock estimé : ${isNegativeStock(stock) ? 'indisponible' : quantityLabel(_shownStock(stock), uom)}';

/// "Stock actuellement estimé à -4".
String negativeStockLabel(double stock, String uom) => 'Stock actuellement estimé à ${quantityLabel(stock, uom)}';

/// "19,60 € / kg", "2,06 € / L".
String referencePriceLabel(ReferencePrice reference) => '${_priceFormat.format(reference.price)} / ${reference.unit}';

/// What is copied of a product, one piece of information per line: nothing about the member's purchases.
String productDescription(Product product) => [
  product.name,
  [
    unitPriceLabel(product.priceIncl, product.uom),
    if (referencePrice(product) case final reference?) referencePriceLabel(reference),
  ].join(' · '),
  if (product.labels.isNotEmpty) product.labels.map(labelName).join(', '),
  product.category,
  if (product.barcode case final barcode?) 'Code-barres $barcode',
  if (product.lastSale case final day?) 'Dernière vente en magasin le ${fullDayLabel(day)}',
  if (product.stock case final stock?) stockLabel(stock, product.uom),
].join('\n');

/// "Bio", "Local".
String labelName(ProductLabel label) => switch (label) {
  ProductLabel.organic => 'Bio',
  ProductLabel.local => 'Local',
};

/// "+0,40 €", "−0,30 €".
String priceDeltaLabel(double delta) => '${delta < 0 ? '−' : '+'}${_priceFormat.format(delta.abs())}';

final _longDayFormat = DateFormat('d MMMM y', 'fr');

/// "2 décembre 2025": the month in full.
String longDayLabel(DateTime day) => _longDayFormat.format(day);

/// "2 nov. 2026", whatever the year.
String fullDayLabel(DateTime day) => _dayYearFormat.format(day);

/// "2 nov." this year, "2 nov. 2024" another year.
String dayLabel(DateTime day, {DateTime? now}) =>
    day.year == (now ?? DateTime.now()).year ? _dayFormat.format(day) : _dayYearFormat.format(day);

final _monthFormat = DateFormat('MMMM y', 'fr');
final _weekdayFormat = DateFormat('EEE', 'fr');
final _orderDateFormat = DateFormat('EEEE d MMMM y', 'fr');
final _timeFormat = DateFormat('HH:mm', 'fr');

String _capitalized(String text) => text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

/// "Novembre 2026"
String monthLabel(DateTime month) => _capitalized(_monthFormat.format(month));

/// "MAR.", the weekday of [instant] in the device's time.
String weekdayShortLabel(DateTime instant) => _weekdayFormat.format(instant.toLocal()).toUpperCase();

/// "24", the day of the month of [instant] in the device's time.
String dayOfMonthLabel(DateTime instant) => '${instant.toLocal().day}';

/// "17:30", in the device's time.
String timeLabel(DateTime instant) => _timeFormat.format(instant.toLocal());

/// "Mardi 24 novembre 2026 à 17:30", in the device's time.
String orderDateTimeLabel(DateTime instant) {
  final local = instant.toLocal();
  return '${_capitalized(_orderDateFormat.format(local))} à ${_timeFormat.format(local)}';
}

final _percentFormat = NumberFormat.percentPattern('fr');
final _monthNameFormat = DateFormat('MMMM', 'fr');

/// "12 %".
String percentLabel(double fraction) => _percentFormat.format(fraction);

/// "+12 % par rapport à octobre", "−5 % par rapport à décembre".
String changeLabel(double change, DateTime previousMonth) =>
    _changeLabel(change, _monthNameFormat.format(previousMonth));

/// "+12 % par rapport à novembre 2025": the same month, a year before.
String yearChangeLabel(double change, DateTime sameMonthLastYear) =>
    _changeLabel(change, _monthFormat.format(sameMonthLastYear));

String _changeLabel(double change, String reference) =>
    '${change < 0 ? '−' : '+'}${_percentFormat.format(change.abs())} par rapport à $reference';

/// "3 achetés en novembre 2026", "0,75 kg acheté en mai 2025", "rien acheté en juin 2025".
String boughtInMonthLabel(double quantity, String uom, DateTime month) {
  if (quantity <= 0) {
    return 'rien acheté en ${_monthFormat.format(month)}';
  }
  final bought = quantity > 1 ? 'achetés' : 'acheté';
  return '${quantityLabel(quantity, uom)} $bought en ${_monthFormat.format(month)}';
}

/// "N" for November: the axis label of a month's bar.
String monthInitialLabel(DateTime month) => _monthNameFormat.format(month)[0].toUpperCase();

/// "2026-11": a month in a link.
String monthKey(DateTime month) => '${month.year}-${month.month.toString().padLeft(2, '0')}';

/// The month of a [monthKey], or `null`.
DateTime? parseMonthKey(String key) {
  final match = RegExp(r'^(\d{4})-(\d{2})$').firstMatch(key);
  final month = match == null ? null : int.parse(match.group(2)!);
  return month == null || month < 1 || month > 12 ? null : DateTime(int.parse(match!.group(1)!), month);
}

/// "Parmi les 15 % qui dépensent le plus" / "… le moins".
String amountRankLabel((bool, int) percentile) => switch (percentile) {
  (true, final percent) => 'Parmi les $percent % qui dépensent le plus',
  (false, final percent) => 'Parmi les $percent % qui dépensent le moins',
};

/// "Parmi les 30 % qui viennent le plus souvent" / "… le moins souvent".
String ordersRankLabel((bool, int) percentile) => switch (percentile) {
  (true, final percent) => 'Parmi les $percent % qui viennent le plus souvent',
  (false, final percent) => 'Parmi les $percent % qui viennent le moins souvent',
};

/// "+12 %", "−5 %".
String signedPercentLabel(double change) => '${change < 0 ? '−' : '+'}${_percentFormat.format(change.abs())}';

/// "+5 visites", "−1 visite".
String signedCountLabel(int delta) => '${delta < 0 ? '−' : '+'}${visitCountLabel(delta.abs())}';

/// "1 visite", "12 visites".
String visitCountLabel(int count) => count <= 1 ? '$count visite' : '$count visites';

final _weekdayLongFormat = DateFormat('EEEE', 'fr');

/// "Samedi matin": [weekday] 1 is Monday.
String shoppingSlotLabel(int weekday, String partOfDay) =>
    '${_capitalized(_weekdayLongFormat.format(DateTime(2024, 1, weekday)))} $partOfDay';

/// "1 achat", "12 achats".
String purchaseCountLabel(int count) => count == 1 ? '1 achat' : '$count achats';

/// "1 produit acheté", "12 produits achetés".
String productsBoughtLabel(int count) => count == 1 ? '1 produit acheté' : '$count produits achetés';

/// "1 article", "3 articles".
String articleCountLabel(int count) => count == 1 ? '1 article' : '$count articles';

/// "Lundi 28 décembre 2026", in the device's time.
String shiftDayLabel(DateTime instant) => _capitalized(_orderDateFormat.format(instant.toLocal()));

final _shortMonthFormat = DateFormat('MMM', 'fr');

/// "déc.", in the device's time.
String shortMonthLabel(DateTime instant) => _shortMonthFormat.format(instant.toLocal());

/// "de 14:15 à 17:15", in the device's time.
String shiftHoursLabel(DateTime start, DateTime end) => 'de ${timeLabel(start)} à ${timeLabel(end)}';

/// "CSam-07h00 LIVR": the week of the four-week cycle, the weekday, the time, then the kind of shift if any.
final _shiftNamePattern = RegExp(
  r'^([A-D])(?:lun|mar|mer|jeu|ven|sam|dim)\S*?-\d{1,2}h\d{2}(?:\s+(.+))?$',
  caseSensitive: false,
);

/// The kinds of shift the cooperative abbreviates; another one is shown as is.
const _shiftKinds = {'LIVR': 'Livraison', 'FROM': 'Fromage', 'VRAC': 'Vrac', 'NOEL': 'Noël', 'INVE': 'Inventaire'};

/// "Semaine C · Livraison" for "CSam-07h00 LIVR": the day and the time are shown
/// apart. A name in another form is kept as is.
String shiftNameLabel(String name) {
  final match = _shiftNamePattern.firstMatch(name.trim());
  if (match == null) {
    return name;
  }
  final week = 'Semaine ${match.group(1)!.toUpperCase()}';
  final kind = match.group(2);
  if (kind == null) {
    return week;
  }
  return '$week · ${_shiftKinds[kind.toUpperCase()] ?? kind}';
}

/// "aujourd'hui", "demain", "dans 5 jours".
String daysUntilLabel(int days) => switch (days) {
  <= 0 => "aujourd'hui",
  1 => 'demain',
  _ => 'dans $days jours',
};

/// "1 décembre 2026 à 21:54", in the device's time.
String dateTimeLabel(DateTime instant) => '${longDayLabel(instant.toLocal())} à ${timeLabel(instant)}';

/// "2", "0,5".
String countLabel(double count) => _quantityFormat.format(count);

/// "+2", "0", "−1".
String pointsLabel(double points) => switch (points) {
  0 => '0',
  < 0 => '−${_quantityFormat.format(points.abs())}',
  _ => '+${_quantityFormat.format(points)}',
};

String shiftStatusLabel(ShiftStatus status) => switch (status) {
  ShiftStatus.upToDate => 'Vous êtes à jour',
  ShiftStatus.alert => 'Alerte : service à rattraper',
  ShiftStatus.delay => 'Délai accordé pour vos rattrapages',
  ShiftStatus.suspended => 'Compte suspendu',
  ShiftStatus.unsubscribed => 'Désinscription de votre équipe',
  ShiftStatus.contactOffice => 'Un incident concerne votre compte',
  ShiftStatus.noShiftDue => 'Aucun service exigé en ce moment',
};

/// What to do about the status, if anything; [until] is the day an alert or a delay ends.
String? shiftStatusDetail(ShiftStatus status, DateTime? until) => switch (status) {
  ShiftStatus.upToDate || ShiftStatus.noShiftDue => null,
  ShiftStatus.alert || ShiftStatus.delay =>
    until == null ? 'Rattrapez vos services pour rester à jour.' : 'À rattraper avant le ${longDayLabel(until)}.',
  ShiftStatus.suspended ||
  ShiftStatus.unsubscribed ||
  ShiftStatus.contactOffice => 'Contactez le bureau des membres de votre coopérative.',
};
