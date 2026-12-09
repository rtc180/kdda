CREATE TABLE IF NOT EXISTS users (
 id BIGSERIAL PRIMARY KEY, full_name VARCHAR(140) NOT NULL, email VARCHAR(180) UNIQUE NOT NULL,
 password_hash TEXT NOT NULL, role VARCHAR(20) NOT NULL CHECK(role IN ('admin','club_manager','scorer')),
 club_id BIGINT, active BOOLEAN NOT NULL DEFAULT TRUE, created_at TIMESTAMPTZ DEFAULT NOW()
);
CREATE TABLE IF NOT EXISTS clubs (
 id BIGSERIAL PRIMARY KEY, name VARCHAR(140) UNIQUE NOT NULL, short_name VARCHAR(30), contact_name VARCHAR(140),
 email VARCHAR(180), phone VARCHAR(50), venue_id BIGINT, active BOOLEAN NOT NULL DEFAULT TRUE, created_at TIMESTAMPTZ DEFAULT NOW()
);
CREATE TABLE IF NOT EXISTS venues (
 id BIGSERIAL PRIMARY KEY, name VARCHAR(160) NOT NULL, address TEXT, contact_name VARCHAR(140), phone VARCHAR(50), notes TEXT
);
ALTER TABLE clubs DROP CONSTRAINT IF EXISTS clubs_venue_id_fkey;
ALTER TABLE clubs ADD CONSTRAINT clubs_venue_id_fkey FOREIGN KEY (venue_id) REFERENCES venues(id) ON DELETE SET NULL;
ALTER TABLE users DROP CONSTRAINT IF EXISTS users_club_id_fkey;
ALTER TABLE users ADD CONSTRAINT users_club_id_fkey FOREIGN KEY (club_id) REFERENCES clubs(id) ON DELETE SET NULL;
CREATE TABLE IF NOT EXISTS players (
 id BIGSERIAL PRIMARY KEY, club_id BIGINT NOT NULL REFERENCES clubs(id) ON DELETE CASCADE,
 first_name VARCHAR(80) NOT NULL, last_name VARCHAR(80) NOT NULL, email VARCHAR(180), phone VARCHAR(50),
 date_of_birth DATE, active BOOLEAN NOT NULL DEFAULT TRUE, created_at TIMESTAMPTZ DEFAULT NOW()
);
CREATE TABLE IF NOT EXISTS seasons (id BIGSERIAL PRIMARY KEY, name VARCHAR(80) NOT NULL, year INT NOT NULL, active BOOLEAN DEFAULT FALSE);
CREATE UNIQUE INDEX IF NOT EXISTS one_active_season ON seasons(active) WHERE active = TRUE;
CREATE TABLE IF NOT EXISTS game_weeks (
 id BIGSERIAL PRIMARY KEY, season_id BIGINT NOT NULL REFERENCES seasons(id) ON DELETE CASCADE,
 week_number INT NOT NULL, match_date DATE, status VARCHAR(20) DEFAULT 'scheduled', UNIQUE(season_id,week_number)
);
CREATE TABLE IF NOT EXISTS matches (
 id BIGSERIAL PRIMARY KEY, game_week_id BIGINT NOT NULL REFERENCES game_weeks(id) ON DELETE CASCADE,
 home_club_id BIGINT REFERENCES clubs(id), away_club_id BIGINT REFERENCES clubs(id),
 home_score INT, away_score INT, home_doubles INT DEFAULT 0, away_doubles INT DEFAULT 0,
 home_singles INT DEFAULT 0, away_singles INT DEFAULT 0, status VARCHAR(20) DEFAULT 'scheduled',
 venue_id BIGINT REFERENCES venues(id) ON DELETE SET NULL, notes TEXT, submitted_by BIGINT REFERENCES users(id),
 approved_by BIGINT REFERENCES users(id), updated_at TIMESTAMPTZ DEFAULT NOW(),
 CHECK(home_club_id IS DISTINCT FROM away_club_id)
);
CREATE TABLE IF NOT EXISTS match_player_stats (
 id BIGSERIAL PRIMARY KEY, match_id BIGINT NOT NULL REFERENCES matches(id) ON DELETE CASCADE,
 player_id BIGINT NOT NULL REFERENCES players(id) ON DELETE CASCADE, legs_won INT DEFAULT 0,
 checkouts_180 INT DEFAULT 0, high_checkout INT DEFAULT 0, UNIQUE(match_id,player_id)
);
CREATE TABLE IF NOT EXISTS tournaments (
 id BIGSERIAL PRIMARY KEY, name VARCHAR(180) NOT NULL, event_date DATE, venue_id BIGINT REFERENCES venues(id),
 status VARCHAR(30) DEFAULT 'upcoming', description TEXT, winner_player_id BIGINT REFERENCES players(id)
);
CREATE TABLE IF NOT EXISTS tournament_results (
 id BIGSERIAL PRIMARY KEY, tournament_id BIGINT REFERENCES tournaments(id) ON DELETE CASCADE,
 player_id BIGINT REFERENCES players(id) ON DELETE CASCADE, position INT, points INT DEFAULT 0
);
CREATE TABLE IF NOT EXISTS documents (
 id BIGSERIAL PRIMARY KEY, title VARCHAR(180) NOT NULL, category VARCHAR(80), file_url TEXT NOT NULL,
 description TEXT, published BOOLEAN DEFAULT TRUE, created_at TIMESTAMPTZ DEFAULT NOW()
);
CREATE TABLE IF NOT EXISTS payments (
 id BIGSERIAL PRIMARY KEY, club_id BIGINT REFERENCES clubs(id) ON DELETE SET NULL,
 amount NUMERIC(12,2) NOT NULL CHECK(amount >= 0), currency VARCHAR(8) DEFAULT 'USD',
 payment_type VARCHAR(80) NOT NULL, reference VARCHAR(120), payment_date DATE DEFAULT CURRENT_DATE,
 status VARCHAR(20) DEFAULT 'pending', notes TEXT, recorded_by BIGINT REFERENCES users(id)
);
CREATE TABLE IF NOT EXISTS audit_logs (
 id BIGSERIAL PRIMARY KEY, user_id BIGINT REFERENCES users(id) ON DELETE SET NULL,
 action VARCHAR(100) NOT NULL, entity VARCHAR(80), entity_id BIGINT, details JSONB DEFAULT '{}'::jsonb,
 created_at TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS matches_week_idx ON matches(game_week_id);
CREATE INDEX IF NOT EXISTS players_club_idx ON players(club_id);
CREATE INDEX IF NOT EXISTS payments_date_idx ON payments(payment_date);
