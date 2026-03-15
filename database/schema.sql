-- VeloLabs MySQL 数据库 Schema
-- 创建时间: 2026-03-15

-- ============================================
-- 用户表
-- ===========================================

CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  email VARCHAR(255) UNIQUE NOT NULL,
  password VARCHAR(255) NOT NULL,
  name VARCHAR(255),
  role ENUM('admin', 'user') DEFAULT 'user',
  avatar_url VARCHAR(500),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_email (email),
  INDEX idx_role (role)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- 项目表
-- ===========================================

CREATE TABLE IF NOT EXISTS projects (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  slug VARCHAR(255) UNIQUE NOT NULL,
  description TEXT,
  cover_image VARCHAR(500),
  views INT DEFAULT 0,
  useful_count INT DEFAULT 0,
  cheers_count INT DEFAULT 0,
  type ENUM('web', 'mobile') DEFAULT 'web',
  status ENUM('draft', 'published', 'hidden') DEFAULT 'draft',
  author_id INT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_slug (slug),
  INDEX idx_status (status),
  INDEX idx_author (author_id),
  INDEX idx_type (type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- 文章表
-- ===========================================

CREATE TABLE IF NOT EXISTS articles (
  id INT AUTO_INCREMENT PRIMARY KEY,
  title VARCHAR(255) NOT NULL,
  slug VARCHAR(255) UNIQUE NOT NULL,
  content TEXT NOT NULL,
  excerpt TEXT,
  cover_image VARCHAR(500),
  author_id INT,
  status ENUM('draft', 'published', 'hidden') DEFAULT 'draft',
  seo_title VARCHAR(255),
  seo_description TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_slug (slug),
  INDEX idx_status (status),
  INDEX idx_author (author_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- 标签表
-- ===========================================

CREATE TABLE IF NOT EXISTS tags (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(255) UNIQUE NOT NULL,
  color VARCHAR(50) DEFAULT 'bg-zinc-600',
  count INT DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- 交互表
-- ===========================================

CREATE TABLE IF NOT EXISTS interactions (
  id INT AUTO_INCREMENT PRIMARY KEY,
  project_id INT NOT NULL,
  user_id INT NOT NULL,
  type ENUM('useful', 'cheer') NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_project (project_id),
  INDEX idx_user (user_id),
  INDEX idx_type (type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- IP 日志表
-- ===========================================

CREATE TABLE IF NOT EXISTS ip_logs (
  id INT AUTO_INCREMENT PRIMARY KEY,
  ip_address VARCHAR(45) UNIQUE NOT NULL,
  country VARCHAR(100),
  city VARCHAR(100),
  action_count INT DEFAULT 0,
  suspicious BOOLEAN DEFAULT FALSE,
  blocked BOOLEAN DEFAULT FALSE,
  last_activity TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_ip (ip_address),
  INDEX idx_blocked (blocked),
  INDEX idx_suspicious (suspicious)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- 系统设置表
-- ===========================================

CREATE TABLE IF NOT EXISTS system_settings (
  id INT AUTO_INCREMENT PRIMARY KEY,
  setting_key VARCHAR(255) UNIQUE NOT NULL,
  setting_value TEXT,
  description TEXT,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_setting_key (setting_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- 初始化数据
-- ===========================================

-- 创建默认管理员用户
INSERT INTO users (email, password, name, role) VALUES 
('admin@velolabs.top', SHA2('admin123456', '系统管理员', 'admin'),
('user@example.com', SHA2('user123456', '普通用户', 'user');

-- 创建默认标签
INSERT INTO tags (name, color, count) VALUES 
('React', 'bg-blue-500', 0),
('TypeScript', 'bg-blue-600', 0),
('Next.js', 'bg-indigo-500', 0),
('工具', 'bg-green-500', 0),
('开发', 'bg-purple-500', 0),
('设计', 'bg-pink-500', 0);

-- 创建示例项目
INSERT INTO projects (name, slug, description, views, useful_count, cheers_count, type, status, author_id) VALUES 
('代码片段管理器', 'code-snippet-manager', '一个强大的代码片段管理工具', 0, 0, 0, 'web', 'published', 1),
('API 测试工具', 'api-test-tool', '一个简单易用的 API 测试工具', 0, 0, 0, 'web', 'published', 1),
('JSON 格式化工具', 'json-formatter', '一个美观的 JSON 格式化工具', 0, 0, 0, 'web', 'published', 1);

-- 创建示例文章
INSERT INTO articles (title, slug, content, excerpt, author_id, status, seo_title, seo_description) VALUES 
('如何使用 Next.js 优化应用性能', 'how-to-optimize-nextjs-app-performance', '本文将介绍 Next.js 应用的性能优化技巧，包括代码分割、图片优化、缓存策略等。', 'Next.js 性能优化是现代 Web 开发中的重要话题。通过合理的优化策略，可以显著提升应用的加载速度和用户体验。本文将详细介绍...', '本文将介绍 Next.js 应用的性能优化技巧，包括代码分割、图片优化、缓存策略等。', 'admin', 'published', 'Next.js 性能优化指南', 'Next.js 性能优化技巧，包括代码分割、图片优化、缓存策略等。'),
('React Hooks 最佳实践', 'react-hooks-best-practices', 'React Hooks 是 React 16.8+ 版本引入的新特性，它让函数组件能够使用状态和其他 React 特性。本文将详细介绍...', 'React Hooks 是 React 16.8+ 版本引入的新特性，它让函数组件能够使用状态和其他 React 特性。本文将详细介绍...', 'admin', 'published', 'React Hooks 最佳实践', 'React Hooks 最佳实践指南');
