-- SHA-256 of res_users.password (itself a salted hash) when the token was issued: a token stops
-- working once the password has changed. NULL for a token issued before this column: set at its next use.
ALTER TABLE device_token ADD COLUMN password_fingerprint bytea;
