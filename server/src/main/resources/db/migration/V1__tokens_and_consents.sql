-- The server's own data: nothing is ever written to the Odoo copy.

CREATE TABLE device_token (
    id          bigserial   PRIMARY KEY,
    -- SHA-256 of the token: the token itself is never stored.
    token_hash  bytea       NOT NULL UNIQUE,
    -- res_users.id and res_users.login in Odoo when the token was issued.
    user_id     integer     NOT NULL,
    login       text        NOT NULL,
    device_name text        NOT NULL,
    created_at  timestamptz NOT NULL,
    expires_at  timestamptz NOT NULL
);
CREATE INDEX device_token_user_id ON device_token (user_id);

-- A member's choice to share their purchase history (res_partner.id in Odoo).
CREATE TABLE purchase_consent (
    partner_id integer     PRIMARY KEY,
    enabled    boolean     NOT NULL,
    changed_at timestamptz NOT NULL
);
