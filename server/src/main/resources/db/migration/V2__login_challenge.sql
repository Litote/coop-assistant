-- Second step of a login: a code sent by email, which must be entered before a device token is issued.
CREATE TABLE login_challenge (
    -- SHA-256 of the challenge id given to the app: the id itself is never stored.
    id_hash     bytea       PRIMARY KEY,
    -- res_users.id and res_users.login in Odoo when the password was checked.
    user_id     integer     NOT NULL,
    login       text        NOT NULL,
    device_name text        NOT NULL,
    -- SHA-256 of the challenge id followed by the code.
    code_hash   bytea       NOT NULL,
    attempts    integer     NOT NULL DEFAULT 0,
    created_at  timestamptz NOT NULL,
    expires_at  timestamptz NOT NULL
);
CREATE INDEX login_challenge_user_created ON login_challenge (user_id, created_at);
