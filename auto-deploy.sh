#!/bin/bash

# VeloLabs 自动部署脚本
# 服务器信息
SERVER_IP="118.25.141.173"
SERVER_USER="ubuntu"
SERVER_PASSWORD="Chris@1989"

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# 打印带颜色的消息
print_message() {
    local color=$1
    local message=$2
    echo -e "${color}${message}${NC}"
}

# 错误处理
error_exit() {
    print_message "$RED" "错误: $1"
    exit 1
}

# 检查 SSH 连接
check_ssh_connection() {
    print_message "$BLUE" "检查 SSH 连接..."
    
    if ssh -o ConnectTimeout=5 -o StrictHostKeyChecking=no ${SERVER_USER}@${SERVER_IP} "echo 'SSH 连接成功'" 2>/dev/null; then
        print_message "$GREEN" "✅ SSH 连接成功"
        return 0
    else
        print_message "$RED" "❌ SSH 连接失败"
        print_message "$YELLOW" "请检查："
        print_message "$YELLOW" "1. 服务器 IP: ${SERVER_IP}"
        print_message "$YELLOW" "2. 服务器用户: ${SERVER_USER}"
        print_message "$YELLOW" "3. 服务器密码: ${SERVER_PASSWORD}"
        print_message "$YELLOW" "4. 网络连接是否正常"
        return 1
    fi
}

# 在服务器上执行命令
execute_on_server() {
    local command=$1
    print_message "$BLUE" "执行命令: ${command}"
    
    ssh -o ConnectTimeout=30 -o StrictHostKeyChecking=no ${SERVER_USER}@${SERVER_IP} "${command}" 2>&1
    
    if [ $? -eq 0 ]; then
        print_message "$GREEN" "✅ 命令执行成功"
        return 0
    else
        print_message "$RED" "❌ 命令执行失败"
        return 1
    fi
}

# 第一步：更新系统
step1_update_system() {
    print_message "$BLUE" "=========================================="
    print_message "$GREEN" "第一步：更新系统"
    print_message "$BLUE" "=========================================="
    echo ""
    
    execute_on_server "sudo apt update && sudo apt upgrade -y"
}

# 第二步：安装基础工具
step2_install_tools() {
    print_message "$BLUE" "=========================================="
    print_message "$GREEN" "第二步：安装基础工具"
    print_message "$BLUE" "=========================================="
    echo ""
    
    execute_on_server "sudo apt install -y git curl wget nano unzip"
}

# 第三步：安装 Node.js
step3_install_nodejs() {
    print_message "$BLUE" "=========================================="
    print_message "$GREEN" "第三步：安装 Node.js 18.x"
    print_message "$BLUE" "=========================================="
    echo ""
    
    execute_on_server "curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -"
    execute_on_server "sudo apt install -y nodejs"
    execute_on_server "node -v"
}

# 第四步：安装 npm
step4_install_npm() {
    print_message "$BLUE" "=========================================="
    print_message "$GREEN" "第四步：安装 npm"
    print_message "$BLUE" "=========================================="
    echo ""
    
    execute_on_server "sudo apt install -y npm"
    execute_on_server "npm -v"
}

# 第五步：安装 MySQL/MariaDB
step5_install_mysql() {
    print_message "$BLUE" "=========================================="
    print_message "$GREEN" "第五步：安装 MySQL/MariaDB"
    print_message "$BLUE" "=========================================="
    echo ""
    
    execute_on_server "sudo apt install -y mariadb-server mariadb-client"
    execute_on_server "sudo systemctl start mariadb"
    execute_on_server "sudo systemctl enable mariadb"
    execute_on_server "sudo systemctl status mariadb"
}

# 第六步：配置 MySQL
step6_configure_mysql() {
    print_message "$BLUE" "=========================================="
    print_message "$GREEN" "第六步：配置 MySQL 数据库"
    print_message "$BLUE" "=========================================="
    echo ""
    
    # 创建数据库和用户
    execute_on_server "mysql -u root -p'${SERVER_PASSWORD}' << EOF
CREATE DATABASE IF NOT EXISTS velolabs;
CREATE USER IF NOT EXISTS 'velolabs_admin'@'%' IDENTIFIED BY 'velolabs_secure_password_2024';
GRANT ALL PRIVILEGES ON velolabs.* TO 'velolabs_admin'@'%';
FLUSH PRIVILEGES;
EXIT;
EOF"
    
    print_message "$GREEN" "✅ MySQL 数据库配置完成"
}

# 第七步：导入数据库 Schema
step7_import_schema() {
    print_message "$BLUE" "=========================================="
    print_message "$GREEN" "第七步：导入数据库 Schema"
    print_message "$BLUE" "=========================================="
    echo ""
    
    # 创建数据库 Schema 文件
    execute_on_server "cat > /tmp/database_schema.sql << 'EOFSCHEMA'
-- VeloLabs MySQL 数据库 Schema
-- 创建时间: $(date +%Y-%m-%d)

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
('admin@velolabs.top', SHA2('admin123456'), '系统管理员', 'admin'),
('user@example.com', SHA2('user123456'), '普通用户', 'user');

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
EOFSCHEMA"
    
    # 导入数据库 Schema
    execute_on_server "mysql -u velolabs_admin -p'velolabs_secure_password_2024' velolabs < /tmp/database_schema.sql"
    
    print_message "$GREEN" "✅ 数据库 Schema 导入完成"
}

# 第八步：创建项目目录
step8_create_project_dir() {
    print_message "$BLUE" "=========================================="
    print_message "$GREEN" "第八步：创建项目目录"
    print_message "$BLUE" "=========================================="
    echo ""
    
    execute_on_server "sudo mkdir -p /var/www"
    execute_on_server "sudo chown -R \${SERVER_USER}:\${SERVER_USER} /var/www"
    execute_on_server "sudo chmod -R 755 /var/www"
    
    print_message "$GREEN" "✅ 项目目录创建完成"
}

# 第九步：克隆项目代码
step9_clone_project() {
    print_message "$BLUE" "=========================================="
    print_message "$GREEN" "第九步：克隆项目代码"
    print_message "$BLUE" "=========================================="
    echo ""
    
    execute_on_server "cd /var/www && git clone https://github.com/chriszhf2019/zhuye.git"
    
    print_message "$GREEN" "✅ 项目代码克隆完成"
}

# 第十步：安装项目依赖
step10_install_dependencies() {
    print_message "$BLUE" "=========================================="
    print_message "$GREEN" "第十步：安装项目依赖"
    print_message "$BLUE" "=========================================="
    echo ""
    
    execute_on_server "cd /var/www/zhuye && npm install --production"
    
    print_message "$GREEN" "✅ 项目依赖安装完成"
}

# 第十一步：构建项目
step11_build_project() {
    print_message "$BLUE" "=========================================="
    print_message "$GREEN" "第十一步：构建项目"
    print_message "$BLUE" "=========================================="
    echo ""
    
    execute_on_server "cd /var/www/zhuye && npm run build"
    
    print_message "$GREEN" "✅ 项目构建完成"
}

# 第十二步：创建环境变量文件
step12_create_env() {
    print_message "$BLUE" "=========================================="
    print_message "$GREEN" "第十二步：创建环境变量文件"
    print_message "$BLUE" "=========================================="
    echo ""
    
    execute_on_server "cd /var/www/zhuye && cat > .env.production << 'EOFENV'
# MySQL 数据库配置
DATABASE_URL=mysql://localhost:3306/velolabs
DATABASE_USER=velolabs_admin
DATABASE_PASSWORD=velolabs_secure_password_2024

# Node 环境
NODE_ENV=production

# 应用配置
NEXT_PUBLIC_APP_URL=https://velolabs.top

# Clerk 认证系统（生产环境）
NEXT_PUBLIC_CLERK_PUBLISHABLE_KEY=pk_live_YOUR_REAL_PUBLISHABLE_KEY
CLERK_SECRET_KEY=sk_live_YOUR_REAL_SECRET_KEY
NEXT_PUBLIC_CLERK_SIGN_IN_URL=/sign-in
NEXT_PUBLIC_CLERK_SIGN_UP_URL=/sign-up
NEXT_PUBLIC_CLERK_AFTER_SIGN_IN_URL=/admin
NEXT_PUBLIC_CLERK_AFTER_SIGN_UP_URL=/admin

# Supabase 数据库（如果继续使用）
NEXT_PUBLIC_SUPABASE_URL=https://your-real-project.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9_YOUR_REAL_ANON_KEY
EOFENV"
    
    print_message "$GREEN" "✅ 环境变量文件创建完成"
    print_message "$YELLOW" "⚠️  请手动配置 Clerk 生产密钥"
}

# 第十三步：安装 PM2 并启动应用
step13_start_app() {
    print_message "$BLUE" "=========================================="
    print_message "$GREEN" "第十三步：安装 PM2 并启动应用"
    print_message "$BLUE" "=========================================="
    echo ""
    
    execute_on_server "sudo npm install -g pm2"
    execute_on_server "pm2 -v"
    execute_on_server "cd /var/www/zhuye && pm2 start npm --name 'velolabs' -- start"
    execute_on_server "pm2 save"
    execute_on_server "pm2 status"
    
    print_message "$GREEN" "✅ 应用启动完成"
}

# 第十四步：配置 Nginx
step14_configure_nginx() {
    print_message "$BLUE" "=========================================="
    print_message "$GREEN" "第十四步：配置 Nginx"
    print_message "$BLUE" "=========================================="
    echo ""
    
    # 创建 Nginx 配置文件
    execute_on_server "sudo cat > /etc/nginx/sites-available/velolabs.top << 'EOFNGINX'
server {
    listen 80;
    server_name velolabs.top www.velolabs.top;
    
    access_log /var/log/nginx/velolabs.access.log;
    error_log /var/log/nginx/velolabs.error.log;
    
    location /_next/static {
        alias /var/www/zhuye/.next/static;
        expires 365d;
        add_header Cache-Control "public, immutable";
    }
    
    location /_next/image {
        alias /var/www/zhuye/.next/image;
        expires 365d;
        add_header Cache-Control "public, immutable";
    }
    
    location / {
        proxy_pass http://localhost:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \\\$http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_cache_bypass \\\$http_upgrade;
        proxy_set_header Host \\\$host;
        proxy_set_header X-Real-IP \\\$remote_addr;
        proxy_set_header X-Forwarded-For \\\$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \\\$scheme;
    }
}
EOFNGINX"
    
    # 启用配置
    execute_on_server "sudo ln -sf /etc/nginx/sites-available/velolabs.top /etc/nginx/sites-enabled/"
    execute_on_server "sudo nginx -t"
    execute_on_server "sudo systemctl restart nginx"
    execute_on_server "sudo systemctl status nginx"
    
    print_message "$GREEN" "✅ Nginx 配置完成"
}

# 第十五步：配置防火墙
step15_configure_firewall() {
    print_message "$BLUE" "=========================================="
    print_message "$GREEN" "第十五步：配置防火墙"
    print_message "$BLUE" "=========================================="
    echo ""
    
    execute_on_server "sudo ufw allow 80/tcp"
    execute_on_server "sudo ufw allow 443/tcp"
    execute_on_server "sudo ufw allow 3000/tcp"
    execute_on_server "sudo ufw allow 22/tcp"
    execute_on_server "sudo ufw enable"
    execute_on_server "sudo ufw status"
    
    print_message "$GREEN" "✅ 防火墙配置完成"
}

# 部署完成总结
deployment_summary() {
    print_message "$GREEN" "=========================================="
    print_message "$GREEN" "🎉 部署完成！"
    print_message "$GREEN" "=========================================="
    echo ""
    print_message "$BLUE" "访问地址："
    print_message "$GREEN" "  主页: http://${SERVER_IP}"
    print_message "$GREEN" "  管理后台: http://${SERVER_IP}/admin"
    print_message "$GREEN" "  登录页面: http://${SERVER_IP}/login"
    echo ""
    print_message "$YELLOW" "后续步骤："
    print_message "$YELLOW" "1. 配置域名 DNS 指向 ${SERVER_IP}"
    print_message "$YELLOW" "2. 配置 Clerk 生产密钥（编辑 .env.production 文件）"
    print_message "$YELLOW" "3. 配置 SSL 证书（可选）"
    print_message "$YELLOW" "4. 测试所有功能"
    echo ""
    print_message "$GREEN" "✅ 自动部署脚本执行完成！"
}

# 主函数
main() {
    print_message "$GREEN" "=========================================="
    print_message "$GREEN" "  VeloLabs 自动部署脚本"
    print_message "$GREEN" "=========================================="
    echo ""
    print_message "$BLUE" "服务器信息："
    print_message "$GREEN" "  IP 地址: ${SERVER_IP}"
    print_message "$GREEN" "  用户名: ${SERVER_USER}"
    print_message "$GREEN" "  密码: ${SERVER_PASSWORD}"
    echo ""
    
    # 检查 SSH 连接
    if ! check_ssh_connection; then
        error_exit "无法连接到服务器，请检查网络和服务器信息"
    fi
    
    echo ""
    read -p "是否继续部署？(y/n): " confirm
    
    if [[ ! "$confirm" =~ ^[Yy]$ ]]; then
        print_message "$YELLOW" "部署已取消"
        exit 0
    fi
    
    echo ""
    print_message "$BLUE" "开始自动部署..."
    echo ""
    
    # 执行部署步骤
    step1_update_system
    step2_install_tools
    step3_install_nodejs
    step4_install_npm
    step5_install_mysql
    step6_configure_mysql
    step7_import_schema
    step8_create_project_dir
    step9_clone_project
    step10_install_dependencies
    step11_build_project
    step12_create_env
    step13_start_app
    step14_configure_nginx
    step15_configure_firewall
    
    # 部署完成总结
    deployment_summary
}

# 运行主函数
main
