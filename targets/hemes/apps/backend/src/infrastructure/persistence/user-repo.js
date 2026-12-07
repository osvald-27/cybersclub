import pg from 'pg';
const { Pool } = pg;

export const pool = new Pool({
  host: process.env.DB_HOST || '127.0.0.1',
  port: Number(process.env.DB_PORT || 5432),
  user: process.env.DB_USER || 'postgres',
  password: process.env.DB_PASSWORD || 'postgres',
  database: process.env.DB_NAME || 'hemes'
});

export async function createUser(username, passwordHash) {
  const { rows } = await pool.query(
    'INSERT INTO users (username, password_hash) VALUES ($1, $2) RETURNING id, username, created_at',
    [username, passwordHash]
  );
  return rows[0];
}

export async function findUserByUsername(username) {
  const { rows } = await pool.query(
    'SELECT id, username, password_hash FROM users WHERE username = $1',
    [username]
  );
  return rows[0] || null;
}

export async function searchUsersByPrefix(query, excludeUsername) {
  const { rows } = await pool.query(
    'SELECT id, username FROM users WHERE username ILIKE $1 AND username != $2 ORDER BY username LIMIT 20',
    [`%${query}%`, excludeUsername]
  );
  return rows;
}
