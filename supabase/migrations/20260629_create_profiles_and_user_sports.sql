-- ─────────────────────────────────────────────────────────────────────────────
-- Migration: profiles & user_sports
-- ─────────────────────────────────────────────────────────────────────────────

-- ── Skill level enum ──────────────────────────────────────────────────────────
CREATE TYPE skill_level AS ENUM (
  'beginner',
  'intermediate',
  'advanced',
  'expert'
);

-- ── profiles ──────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS profiles (
  id          UUID PRIMARY KEY REFERENCES auth.users (id) ON DELETE CASCADE,
  full_name   TEXT,
  phone       TEXT,  
  city        TEXT,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Auto-update updated_at on row change
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER profiles_updated_at
  BEFORE UPDATE ON profiles
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- RLS on profiles
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view their own profile"
  ON profiles FOR SELECT
  USING (auth.uid() = id);

CREATE POLICY "Users can insert their own profile"
  ON profiles FOR INSERT
  WITH CHECK (auth.uid() = id);

CREATE POLICY "Users can update their own profile"
  ON profiles FOR UPDATE
  USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id);

-- ── user_sports ───────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS user_sports (
  id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id      UUID NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
  sport_name   TEXT NOT NULL,
  skill_level  skill_level NOT NULL DEFAULT 'beginner',
  created_at   TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at   TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Index for fast per-user queries
CREATE INDEX IF NOT EXISTS idx_user_sports_user_id ON user_sports (user_id);

CREATE TRIGGER user_sports_updated_at
  BEFORE UPDATE ON user_sports
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- RLS on user_sports
ALTER TABLE user_sports ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view their own sports"
  ON user_sports FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own sports"
  ON user_sports FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own sports"
  ON user_sports FOR UPDATE
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete their own sports"
  ON user_sports FOR DELETE
  USING (auth.uid() = user_id);
