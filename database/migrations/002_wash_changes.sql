ALTER TABLE wash_requests
  ADD COLUMN version INTEGER NOT NULL DEFAULT 0 CHECK (version >= 0),
  ADD COLUMN started_latitude DOUBLE PRECISION CHECK (started_latitude BETWEEN -90 AND 90),
  ADD COLUMN started_longitude DOUBLE PRECISION CHECK (started_longitude BETWEEN -180 AND 180),
  ADD CHECK ((started_latitude IS NULL) = (started_longitude IS NULL));

CREATE TABLE wash_changes (
  owner_id TEXT NOT NULL REFERENCES users(id),
  operation_key TEXT NOT NULL,
  fingerprint TEXT NOT NULL,
  http_status INTEGER,
  response_body TEXT,
  PRIMARY KEY (owner_id, operation_key)
);
