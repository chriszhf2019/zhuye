-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Create project_stats table
CREATE TABLE IF NOT EXISTS project_stats (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  project_key VARCHAR(100) UNIQUE NOT NULL,
  view_count INTEGER DEFAULT 0,
  useful_count INTEGER DEFAULT 0,
  cheers_count INTEGER DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create index on project_key for faster lookups
CREATE INDEX IF NOT EXISTS idx_project_stats_key ON project_stats(project_key);

-- Create trigger to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_project_stats_updated_at
  BEFORE UPDATE ON project_stats
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- Create RPC functions for incrementing counts
CREATE OR REPLACE FUNCTION increment_view_count(project_key VARCHAR)
RETURNS VOID AS $$
BEGIN
  INSERT INTO project_stats (project_key, view_count)
  VALUES (project_key, 1)
  ON CONFLICT (project_key)
  DO UPDATE SET
    view_count = project_stats.view_count + 1,
    updated_at = NOW();
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION increment_useful_count(project_key VARCHAR)
RETURNS VOID AS $$
BEGIN
  INSERT INTO project_stats (project_key, useful_count)
  VALUES (project_key, 1)
  ON CONFLICT (project_key)
  DO UPDATE SET
    useful_count = project_stats.useful_count + 1,
    updated_at = NOW();
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION increment_cheers_count(project_key VARCHAR)
RETURNS VOID AS $$
BEGIN
  INSERT INTO project_stats (project_key, cheers_count)
  VALUES (project_key, 1)
  ON CONFLICT (project_key)
  DO UPDATE SET
    cheers_count = project_stats.cheers_count + 1,
    updated_at = NOW();
END;
$$ LANGUAGE plpgsql;

-- Enable Realtime for project_stats table
ALTER PUBLICATION supabase_realtime ADD TABLE project_stats;

-- Insert initial data for demo projects
INSERT INTO project_stats (project_key, view_count, useful_count, cheers_count) VALUES
  ('app-code-snippet', 1234, 89, 34),
  ('app-api-tester', 892, 67, 23),
  ('app-json-formatter', 2156, 134, 56),
  ('app-markdown-editor', 756, 45, 18),
  ('app-image-optimizer', 1567, 98, 42),
  ('app-color-palette', 623, 51, 27),
  ('app-tasks', 2341, 156, 78),
  ('app-finance', 3421, 234, 112),
  ('app-health', 1876, 123, 67),
  ('app-weather', 4234, 289, 145),
  ('article-react-19', 1234, 89, 45),
  ('article-golang-concurrency', 987, 67, 34),
  ('article-algorithms', 2341, 156, 78),
  ('article-product-thinking', 756, 51, 27),
  ('article-nextjs-performance', 1567, 112, 56),
  ('article-typescript', 892, 67, 34)
ON CONFLICT (project_key) DO NOTHING;

-- Create function to reset stats (for testing)
CREATE OR REPLACE FUNCTION reset_project_stats(project_key VARCHAR)
RETURNS VOID AS $$
BEGIN
  UPDATE project_stats
  SET view_count = 0, useful_count = 0, cheers_count = 0
  WHERE project_key = project_key_key;
END;
$$ LANGUAGE plpgsql;

-- Grant necessary permissions
GRANT USAGE ON SCHEMA public TO anon, authenticated;
GRANT ALL ON TABLE project_stats TO anon, authenticated;
GRANT EXECUTE ON FUNCTION increment_view_count(VARCHAR) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION increment_useful_count(VARCHAR) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION increment_cheers_count(VARCHAR) TO anon, authenticated;
