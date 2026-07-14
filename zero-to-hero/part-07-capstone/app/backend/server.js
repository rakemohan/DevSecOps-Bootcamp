// Minimal Express backend for the capstone blogging app.
// Talks to Postgres; exposes a tiny posts API. Kept small on purpose -
// the point of Part 7 is the DevSecOps pipeline around it, not the app.
const express = require("express");
const { Pool } = require("pg");

const app = express();
app.use(express.json());

const pool = new Pool({
  host: process.env.DB_HOST || "postgres",
  port: process.env.DB_PORT || 5432,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME || "blog",
});

async function init() {
  await pool.query(`
    CREATE TABLE IF NOT EXISTS posts (
      id SERIAL PRIMARY KEY,
      title TEXT NOT NULL,
      author TEXT NOT NULL,
      content TEXT NOT NULL,
      created_at TIMESTAMPTZ DEFAULT now()
    );
  `);
}

app.get("/healthz", (_req, res) => res.json({ status: "ok" }));

app.get("/api/posts", async (_req, res) => {
  const { rows } = await pool.query(
    "SELECT id, title, author, content, created_at FROM posts ORDER BY id DESC"
  );
  res.json(rows);
});

app.post("/api/posts", async (req, res) => {
  const { title, author, content } = req.body;
  if (!title || !author || !content) {
    return res.status(400).json({ error: "title, author, content required" });
  }
  // Parameterised query - no SQL injection (contrast with Part 6).
  const { rows } = await pool.query(
    "INSERT INTO posts (title, author, content) VALUES ($1, $2, $3) RETURNING *",
    [title, author, content]
  );
  res.status(201).json(rows[0]);
});

const port = process.env.PORT || 3000;
init()
  .then(() => app.listen(port, () => console.log(`backend listening on ${port}`)))
  .catch((err) => {
    console.error("db init failed", err);
    process.exit(1);
  });
