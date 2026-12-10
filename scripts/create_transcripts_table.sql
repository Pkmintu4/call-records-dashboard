-- Additive PostgreSQL migration for the current Transcript ORM model.
-- Existing legacy columns are retained so older exports remain readable.
CREATE TABLE IF NOT EXISTS transcripts (
    id SERIAL PRIMARY KEY,
    text TEXT,
    language VARCHAR(20),
    confidence FLOAT,
    reviewed BOOLEAN DEFAULT FALSE,
    human_reviewed BOOLEAN DEFAULT FALSE,
    human_feedback TEXT,
    reviewer VARCHAR(100)
);

ALTER TABLE transcripts ADD COLUMN IF NOT EXISTS drive_file_id VARCHAR(255);
ALTER TABLE transcripts ADD COLUMN IF NOT EXISTS file_name VARCHAR(512);
ALTER TABLE transcripts ADD COLUMN IF NOT EXISTS modified_time TIMESTAMPTZ;
ALTER TABLE transcripts ADD COLUMN IF NOT EXISTS content TEXT;
ALTER TABLE transcripts ADD COLUMN IF NOT EXISTS source_type VARCHAR(16) DEFAULT 'text';
ALTER TABLE transcripts ADD COLUMN IF NOT EXISTS transcription_language VARCHAR(16);
ALTER TABLE transcripts ADD COLUMN IF NOT EXISTS transcription_status VARCHAR(32) DEFAULT 'completed';
ALTER TABLE transcripts ADD COLUMN IF NOT EXISTS duration_seconds FLOAT;
ALTER TABLE transcripts ADD COLUMN IF NOT EXISTS transcription_provider VARCHAR(32);
ALTER TABLE transcripts ADD COLUMN IF NOT EXISTS transcription_confidence FLOAT;
ALTER TABLE transcripts ADD COLUMN IF NOT EXISTS transcription_rescue_used BOOLEAN DEFAULT FALSE;
ALTER TABLE transcripts ADD COLUMN IF NOT EXISTS transcription_rescue_provider VARCHAR(32);
ALTER TABLE transcripts ADD COLUMN IF NOT EXISTS transcription_rescue_reason VARCHAR(64);
ALTER TABLE transcripts ADD COLUMN IF NOT EXISTS created_at TIMESTAMPTZ DEFAULT NOW();

UPDATE transcripts
SET content = COALESCE(content, text, '')
WHERE content IS NULL;
UPDATE transcripts
SET file_name = 'legacy-' || id::text
WHERE file_name IS NULL OR file_name = '';
UPDATE transcripts
SET drive_file_id = 'legacy-' || id::text
WHERE drive_file_id IS NULL OR drive_file_id = '';
UPDATE transcripts
SET source_type = 'text'
WHERE source_type IS NULL OR source_type = '';
UPDATE transcripts
SET transcription_status = 'completed'
WHERE transcription_status IS NULL OR transcription_status = '';
UPDATE transcripts
SET transcription_rescue_used = FALSE
WHERE transcription_rescue_used IS NULL;
UPDATE transcripts SET created_at = NOW() WHERE created_at IS NULL;

ALTER TABLE transcripts ALTER COLUMN drive_file_id SET NOT NULL;
ALTER TABLE transcripts ALTER COLUMN file_name SET NOT NULL;
ALTER TABLE transcripts ALTER COLUMN content SET NOT NULL;
ALTER TABLE transcripts ALTER COLUMN source_type SET NOT NULL;
ALTER TABLE transcripts ALTER COLUMN transcription_status SET NOT NULL;
ALTER TABLE transcripts ALTER COLUMN transcription_rescue_used SET NOT NULL;
ALTER TABLE transcripts ALTER COLUMN created_at SET NOT NULL;
CREATE UNIQUE INDEX IF NOT EXISTS uq_transcripts_drive_file_id ON transcripts (drive_file_id);
CREATE INDEX IF NOT EXISTS ix_transcripts_drive_file_id ON transcripts (drive_file_id);
