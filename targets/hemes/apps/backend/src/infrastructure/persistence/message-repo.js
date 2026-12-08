import { pool } from "./user-repo.js";

export async function saveMessage(sender, recipient, body, delivered = false) {
  const { rows } = await pool.query(
    `INSERT INTO messages (sender_username, recipient_username, body, delivered)
     VALUES ($1, $2, $3, $4)
     RETURNING id, sender_username AS "from", recipient_username AS "to", body AS text, delivered, created_at AS timestamp`,
    [sender, recipient, body, delivered]
  );
  return rows[0];
}

export async function getConversation(userA, userB, limit = 100) {
  const { rows } = await pool.query(
    `SELECT id, sender_username AS "from", recipient_username AS "to", body AS text, delivered, created_at AS timestamp
     FROM messages
     WHERE (sender_username = $1 AND recipient_username = $2)
        OR (sender_username = $2 AND recipient_username = $1)
     ORDER BY created_at ASC, id ASC
     LIMIT $3`,
    [userA, userB, limit]
  );
  return rows;
}
