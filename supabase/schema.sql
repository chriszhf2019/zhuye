-- VeloLabs 数据库表结构
-- 创建时间: 2024-03-15
-- 备注: 本程序使用 VeloLabs Admin Dashboard

-- 1. 项目表 (projects)
-- 存储所有项目信息（Web 应用、小程序、文章）
CREATE TABLE IF NOT EXISTS projects (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name VARCHAR(255) NOT NULL,
  slug VARCHAR(255) UNIQUE NOT NULL,
  type VARCHAR(50) NOT NULL CHECK (type IN ('web', 'mobile', 'article')),
  status VARCHAR(50) NOT NULL DEFAULT 'draft' CHECK (status IN ('draft', 'beta', 'published', 'hidden')),
  views INTEGER DEFAULT 0,
  useful_count INTEGER DEFAULT 0,
  cheers_count INTEGER DEFAULT 0,
  featured BOOLEAN DEFAULT FALSE,
  tags TEXT[] DEFAULT '{}',
  cover_image TEXT,
  excerpt TEXT,
  content TEXT,
  seo_title VARCHAR(255),
  seo_description TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 创建索引
CREATE INDEX IF NOT EXISTS idx_projects_slug ON projects(slug);
CREATE INDEX IF NOT EXISTS idx_projects_type ON projects(type);
CREATE INDEX IF NOT EXISTS idx_projects_status ON projects(status);
CREATE INDEX IF NOT EXISTS idx_projects_featured ON projects(featured);
CREATE INDEX IF NOT EXISTS idx_projects_created_at ON projects(created_at DESC);

-- 2. 互动记录表 (interactions)
-- 记录用户的所有互动行为（访问量、有用、加油）
CREATE TABLE IF NOT EXISTS interactions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id UUID REFERENCES projects(id) ON DELETE CASCADE,
  type VARCHAR(50) NOT NULL CHECK (type IN ('view', 'useful', 'cheer')),
  user_ip VARCHAR(45) NOT NULL,
  user_agent TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 创建索引
CREATE INDEX IF NOT EXISTS idx_interactions_project_id ON interactions(project_id);
CREATE INDEX IF NOT EXISTS idx_interactions_type ON interactions(type);
CREATE INDEX IF NOT EXISTS idx_interactions_created_at ON interactions(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_interactions_user_ip ON interactions(user_ip);

-- 3. IP 日志表 (ip_logs)
-- 记录 IP 地址的访问历史和可疑行为
CREATE TABLE IF NOT EXISTS ip_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  ip_address VARCHAR(45) NOT NULL,
  action_count INTEGER DEFAULT 1,
  suspicious BOOLEAN DEFAULT FALSE,
  blocked BOOLEAN DEFAULT FALSE,
  country VARCHAR(100),
  city VARCHAR(100),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 创建索引
CREATE INDEX IF NOT EXISTS idx_ip_logs_ip_address ON ip_logs(ip_address);
CREATE INDEX IF NOT EXISTS idx_ip_logs_suspicious ON ip_logs(suspicious);
CREATE INDEX IF NOT EXISTS idx_ip_logs_blocked ON ip_logs(blocked);
CREATE INDEX IF NOT EXISTS idx_ip_logs_created_at ON ip_logs(created_at DESC);

-- 4. 标签表 (tags)
-- 存储所有标签信息
CREATE TABLE IF NOT EXISTS tags (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name VARCHAR(100) UNIQUE NOT NULL,
  color VARCHAR(50) NOT NULL,
  usage_count INTEGER DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 创建索引
CREATE INDEX IF NOT EXISTS idx_tags_name ON tags(name);
CREATE INDEX IF NOT EXISTS idx_tags_usage_count ON tags(usage_count DESC);

-- 5. 文章表 (articles)
-- 存储文章内容
CREATE TABLE IF NOT EXISTS articles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title VARCHAR(255) NOT NULL,
  slug VARCHAR(255) UNIQUE NOT NULL,
  content TEXT NOT NULL,
  excerpt TEXT,
  cover_image TEXT,
  status VARCHAR(50) NOT NULL DEFAULT 'draft' CHECK (status IN ('draft', 'published', 'hidden')),
  tags TEXT[] DEFAULT '{}',
  seo_title VARCHAR(255),
  seo_description TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 创建索引
CREATE INDEX IF NOT EXISTS idx_articles_slug ON articles(slug);
CREATE INDEX IF NOT EXISTS idx_articles_status ON articles(status);
CREATE INDEX IF NOT EXISTS idx_articles_created_at ON articles(created_at DESC);

-- 6. Webhook 通知表 (webhooks)
-- 存储 Webhook 配置和通知历史
CREATE TABLE IF NOT EXISTS webhooks (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name VARCHAR(255) NOT NULL,
  url TEXT NOT NULL,
  event_types TEXT[] DEFAULT '{}',
  enabled BOOLEAN DEFAULT TRUE,
  last_triggered_at TIMESTAMP,
  trigger_count INTEGER DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 创建索引
CREATE INDEX IF NOT EXISTS idx_webhooks_enabled ON webhooks(enabled);
CREATE INDEX IF NOT EXISTS idx_webhooks_last_triggered_at ON webhooks(last_triggered_at DESC);

-- 7. 系统配置表 (system_settings)
-- 存储系统级别的配置
CREATE TABLE IF NOT EXISTS system_settings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  key VARCHAR(100) UNIQUE NOT NULL,
  value TEXT NOT NULL,
  description TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 创建索引
CREATE INDEX IF NOT EXISTS idx_system_settings_key ON system_settings(key);

-- 8. 管理员表 (admins)
-- 存储管理员信息
CREATE TABLE IF NOT EXISTS admins (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email VARCHAR(255) UNIQUE NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  name VARCHAR(255),
  role VARCHAR(50) DEFAULT 'admin',
  last_login_at TIMESTAMP,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 创建索引
CREATE INDEX IF NOT EXISTS idx_admins_email ON admins(email);
CREATE INDEX IF NOT EXISTS idx_admins_last_login_at ON admins(last_login_at DESC);

-- 插入初始数据
INSERT INTO projects (name, slug, type, status, views, useful_count, cheers_count, featured, tags, excerpt, seo_title, seo_description) VALUES
('代码片段管理器', 'code-snippet-manager', 'web', 'published', 1000, 50, 10, TRUE, '["React", "TypeScript", "工具"]', '高效的代码片段管理工具', '代码片段管理器', '代码片段管理器', '提升开发效率'),
('API 测试工具', 'api-test-tool', 'web', 'beta', 800, 100, 15, FALSE, '["API", "测试", "开发"]', '全面的 API 测试和调试工具', 'API 测试工具', 'API 测试工具'),
('JSON 格式化工具', 'json-formatter', 'web', 'published', 1500, 80, 20, TRUE, '["JSON", "格式化", "工具"]', '强大的 JSON 格式化和验证工具', 'JSON 格式化工具', 'JSON 格式化工具'),
('任务清单小程序', 'task-list-miniapp', 'mobile', 'published', 2000, 120, 25, TRUE, '["小程序", "任务", "效率"]', '简洁高效的任务管理小程序', '任务清单小程序', '任务清单小程序');

-- 插入初始标签
INSERT INTO tags (name, color, usage_count) VALUES
('React', 'bg-blue-500', 8),
('TypeScript', 'bg-blue-600', 12),
('Next.js', 'bg-indigo-500', 6),
('工具', 'bg-green-500', 15),
('API', 'bg-purple-500', 9),
('开发', 'bg-pink-500', 7),
('设计', 'bg-yellow-500', 4);

-- 启用 Row Level Security (RLS)
ALTER TABLE projects ENABLE ROW LEVEL SECURITY;

-- 创建触发器函数
CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 为所有表创建更新时间触发器
CREATE TRIGGER update_projects_updated_at BEFORE UPDATE ON projects
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER update_interactions_updated_at BEFORE INSERT ON interactions
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER update_ip_logs_updated_at BEFORE INSERT ON ip_logs
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER update_tags_updated_at BEFORE INSERT ON tags
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER update_articles_updated_at BEFORE INSERT ON articles
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER update_webhooks_updated_at BEFORE INSERT ON webhooks
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER update_system_settings_updated_at BEFORE INSERT ON system_settings
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER update_admins_updated_at BEFORE INSERT ON admins
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

-- 创建视图用于常用查询
CREATE OR REPLACE VIEW v_projects_summary AS
SELECT 
  p.id,
  p.name,
  p.slug,
  p.type,
  p.status,
  p.views,
  p.useful_count,
  p.cheers_count,
  p.featured,
  p.tags,
  p.created_at,
  p.updated_at,
  COUNT(i.id) FILTER (i.type = 'view' AND i.project_id = p.id) AS view_count,
  COUNT(i.id) FILTER (i.type = 'useful' AND i.project_id = p.id) AS useful_count,
  COUNT(i.id) FILTER (i.type = 'cheer' AND i.project_id = p.id) AS cheer_count
FROM projects p
LEFT JOIN interactions i ON p.id = i.project_id
GROUP BY p.id, p.name, p.slug, p.type, p.status, p.views, p.useful_count, p.cheers_count, p.featured, p.tags, p.created_at, p.updated_at;
