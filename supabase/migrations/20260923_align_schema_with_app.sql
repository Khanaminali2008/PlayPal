-- -----------------------------------------------------------------------------
-- Migration: align actual DB schema with intended app schema
--
-- The database was set up manually with column names that differ from the
-- migration files and the Flutter code. This migration:
--   1. Renames mismatched columns to their intended names
--   2. Adds all missing columns with safe defaults
--
-- Safe to run on an empty database (no data loss).
-- -----------------------------------------------------------------------------


-- -- matches --------------------------------------------------------------------

-- Rename organizer_id -> created_by  (FK to auth.users already exists)
ALTER TABLE matches RENAME COLUMN organizer_id TO created_by;

-- Rename start_datetime -> scheduled_at
ALTER TABLE matches RENAME COLUMN start_datetime TO scheduled_at;

-- Add title (required — NOT NULL, temporary DEFAULT for safety)
ALTER TABLE matches ADD COLUMN IF NOT EXISTS title TEXT NOT NULL DEFAULT '';
ALTER TABLE matches ALTER COLUMN title DROP DEFAULT;

-- Add location_note (optional)
ALTER TABLE matches ADD COLUMN IF NOT EXISTS location_note TEXT;

-- Add updated_at with auto-update trigger
ALTER TABLE matches ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW();

DO $$ BEGIN
  CREATE TRIGGER matches_updated_at
    BEFORE UPDATE ON matches
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;


-- -- teams ----------------------------------------------------------------------

-- Rename captain_id -> created_by  (FK to auth.users already exists)
ALTER TABLE teams RENAME COLUMN captain_id TO created_by;

-- Add sport (required — NOT NULL, temporary DEFAULT for safety)
ALTER TABLE teams ADD COLUMN IF NOT EXISTS sport TEXT NOT NULL DEFAULT 'Other';
ALTER TABLE teams ALTER COLUMN sport DROP DEFAULT;

-- Add optional fields
ALTER TABLE teams ADD COLUMN IF NOT EXISTS description TEXT;
ALTER TABLE teams ADD COLUMN IF NOT EXISTS city         TEXT;

-- Add max_members (required)
ALTER TABLE teams ADD COLUMN IF NOT EXISTS max_members INTEGER NOT NULL DEFAULT 15
  CHECK (max_members BETWEEN 2 AND 100);

-- Add is_open flag
ALTER TABLE teams ADD COLUMN IF NOT EXISTS is_open BOOLEAN NOT NULL DEFAULT TRUE;

-- Add updated_at with auto-update trigger
ALTER TABLE teams ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW();

DO $$ BEGIN
  CREATE TRIGGER teams_updated_at
    BEFORE UPDATE ON teams
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;


-- -- team_members ---------------------------------------------------------------

-- Add status column (enum team_member_status already exists)
ALTER TABLE team_members ADD COLUMN IF NOT EXISTS status team_member_status NOT NULL DEFAULT 'active';

-- Add joined_at (separate from created_at)
ALTER TABLE team_members ADD COLUMN IF NOT EXISTS joined_at TIMESTAMPTZ NOT NULL DEFAULT NOW();


-- -- match_players --------------------------------------------------------------

-- Add role column (enum match_player_role already exists)
ALTER TABLE match_players ADD COLUMN IF NOT EXISTS role match_player_role NOT NULL DEFAULT 'player';

-- Add joined_at (separate from created_at)
ALTER TABLE match_players ADD COLUMN IF NOT EXISTS joined_at TIMESTAMPTZ NOT NULL DEFAULT NOW();
