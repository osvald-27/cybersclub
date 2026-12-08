CREATE TABLE IF NOT EXISTS messages (
    id BIGSERIAL PRIMARY KEY,
    sender_username VARCHAR(64) NOT NULL REFERENCES users(username) ON DELETE CASCADE,
    recipient_username VARCHAR(64) NOT NULL REFERENCES users(username) ON DELETE CASCADE,
    body TEXT NOT NULL,
    delivered BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_messages_conversation ON messages (sender_username, recipient_username, created_at);
