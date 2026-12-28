-- One counter per subject (install or subscription), feature and period.
-- Subjects are hashes, and nothing a user sends for an analysis is saved.
CREATE TABLE usage (
  subject TEXT NOT NULL,
  bucket  TEXT NOT NULL,
  period  TEXT NOT NULL,
  used    INTEGER NOT NULL DEFAULT 0,
  PRIMARY KEY (subject, bucket, period)
) WITHOUT ROWID;

-- AI texts users reported as harmful or wrong. Not linked to who reported them.
CREATE TABLE flagged_texts (
  id         INTEGER PRIMARY KEY,
  created_at TEXT NOT NULL,
  content    TEXT NOT NULL
);
