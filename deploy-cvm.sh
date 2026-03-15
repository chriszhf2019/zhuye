#!/bin/bash

# 腾讯云 CVM 部署脚本
# 用法: ./deploy-cvm.sh

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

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

# 检查必需的工具
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# 检查是否为 root 用户
check_root() {
    if [ "$EUID" -ne 0 ]; then
        error_exit "请使用 root 用户运行此脚本"
    fi
}

# 检查系统版本
check_system() {
    print_message "$BLUE" "检查系统版本..."
    if [ -f /etc/os-release ]; then
        . /etc/os-release
        print_message "$GREEN" "系统: $PRETTY_NAME"
    else
        error_exit "无法检测系统版本"
    fi
}

# 更新系统
update_system() {
    print_message "$BLUE" "更新系统包..."
    apt update -y
    print_message "$GREEN" "✅ 系统更新完成"
}

# 安装 Node.js
install_nodejs() {
    print_message "$BLUE" "安装 Node.js 18.x..."
    
    if command_exists node; then
        print_message "$YELLOW" "Node.js 已安装: $(node -v)"
        return
    fi
    
    curl -fsSL https://deb.nodesource.com/setup_18.x | bash -
    apt install -y nodejs
    
    if command_exists node; then
        print_message "$GREEN" "✅ Node.js 安装成功: $(node -v)"
    else
        error_exit "Node.js 安装失败"
    fi
}

# 安装 npm
install_npm() {
    print_message "$BLUE" "安装 npm..."
    
    if command_exists npm; then
        print_message "$YELLOW" "npm 已安装: $(npm -v)"
        return
    fi
    
    apt install -y npm
    
    if command_exists npm; then
        print_message "$GREEN" "✅ npm 安装成功: $(npm -v)"
    else
        error_exit "npm 安装失败"
    fi
}

# 安装 MySQL/MariaDB
install_mysql() {
    print_message "$BLUE" "安装 MySQL/MariaDB..."
    
    if command_exists mysql || command_exists mariadb; then
        print_message "$YELLOW" "MySQL/MariaDB 已安装"
        return
    fi
    
    apt install -y mariadb-server mariadb-client
    
    if command_exists mysql || command_exists mariadb; then
        print_message "$GREEN" "✅ MySQL/MariaDB 安装成功"
    else
        error_exit "MySQL/MariaDB 安装失败"
    fi
    
    # 启动数据库服务
    systemctl start mariadb
    systemctl enable mariadb
    print_message "$GREEN" "✅ 数据库服务已启动"
}

# 配置 MySQL
configure_mysql() {
    print_message "$BLUE" "配置 MySQL 数据库..."
    
    # 检查是否已配置
    if mysql -u root -e "USE velolabs;" 2>/dev/null; then
        print_message "$YELLOW" "数据库 velolabs 已存在"
        return
    fi
    
    # 创建数据库和用户
    mysql -u root << EOF
CREATE DATABASE IF NOT EXISTS velolabs;
CREATE USER IF NOT EXISTS 'velolabs_admin'@'%' IDENTIFIED BY 'velolabs_secure_password_2024';
GRANT ALL PRIVILEGES ON velolabs.* TO 'velolabs_admin'@'%';
FLUSH PRIVILEGES;
EOF
    
    print_message "$GREEN" "✅ 数据库配置完成"
}

# 导入数据库 Schema
import_schema() {
    print_message "$BLUE" "导入数据库 Schema..."
    
    if [ ! -f "database/schema.sql" ]; then
        error_exit "数据库 Schema 文件不存在: database/schema.sql"
    fi
    
    mysql -u velolabs_admin -p'velolabs_secure_password_2024' velolabs < database/schema.sql
    
    print_message "$GREEN" "✅ 数据库 Schema 导入完成"
}

# 安装 PM2
install_pm2() {
    print_message "$BLUE" "安装 PM2..."
    
    if command_exists pm2; then
        print_message "$YELLOW" "PM2 已安装: $(pm2 -v)"
        return
    fi
    
    npm install -g pm2
    
    if command_exists pm2; then
        print_message "$GREEN" "✅ PM2 安装成功: $(pm2 -v)"
    else
        error_exit "PM2 安装失败"
    fi
}

# 安装 Nginx
install_nginx() {
    print_message "$BLUE" "安装 Nginx..."
    
    if command_exists nginx; then
        print_message "$YELLOW" "Nginx 已安装: $(nginx -v 2>&1 | head -1)"
        return
    fi
    
    apt install -y nginx
    
    if command_exists nginx; then
        print_message "$GREEN" "✅ Nginx 安装成功"
    else
        error_exit "Nginx 安装失败"
    fi
    
    # 启动 Nginx
    systemctl start nginx
    systemctl enable nginx
    print_message "$GREEN" "✅ Nginx 服务已启动"
}

# 克隆项目代码
clone_project() {
    print_message "$BLUE" "克隆项目代码..."
    
    if [ -d "/var/www/zhuye" ]; then
        print_message "$YELLOW" "项目目录已存在"
        read -p "是否删除并重新克隆？(y/n): " choice
        if [[ "$choice" =~ ^[Yy]$ ]]; then
            rm -rf /var/www/zhuye
        else
            return
        fi
    fi
    
    mkdir -p /var/www
    cd /var/www
    
    git clone https://github.com/chriszhf2019/zhuye.git
    
    if [ -d "/var/www/zhuye" ]; then
        print_message "$GREEN" "✅ 项目代码克隆成功"
    else
        error_exit "项目代码克隆失败"
    fi
}

# 安装项目依赖
install_dependencies() {
    print_message "$BLUE" "安装项目依赖..."
    
    cd /var/www/zhuye
    
    npm install --production
    
    print_message "$GREEN" "✅ 项目依赖安装完成"
}

# 构建项目
build_project() {
    print_message "$BLUE" "构建项目..."
    
    cd /var/www/zhuye
    
    npm run build
    
    if [ -d ".next" ]; then
        print_message "$GREEN" "✅ 项目构建成功"
    else
        error_exit "项目构建失败"
    fi
}

# 配置环境变量
configure_env() {
    print_message "$BLUE" "配置环境变量..."
    
    cd /var/www/zhuye
    
    if [ ! -f ".env.production" ]; then
        print_message "$YELLOW" "创建 .env.production 文件..."
        
        cat > .env.production << EOF
# MySQL 数据库配置
DATABASE_URL=mysql://localhost:3306/velolabs
DATABASE_USER=velolabs_admin
DATABASE_PASSWORD=velolabs_secure_password_2024

# Node 环境
NODE_ENV=production

# 应用配置
NEXT_PUBLIC_APP_URL=https://velolabs.top
EOF
        
        print_message "$GREEN" "✅ 环境变量配置完成"
        print_message "$YELLOW" "请根据实际情况修改 .env.production 文件"
    else
        print_message "$YELLOW" ".env.production 文件已存在"
    fi
}

# 启动应用
start_app() {
    print_message "$BLUE" "启动应用..."
    
    cd /var/www/zhuye
    
    pm2 start npm --name "velolabs" -- start
    pm2 save
    
    print_message "$GREEN" "✅ 应用已启动"
    print_message "$GREEN" "应用状态: $(pm2 status velolabs)"
}

# 配置 Nginx
configure_nginx() {
    print_message "$BLUE" "配置 Nginx..."
    
    cat > /etc/nginx/sites-available/velolabs.top << EOF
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
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_cache_bypass \$http_upgrade;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
    }
}
EOF
    
    ln -sf /etc/nginx/sites-available/velolabs.top /etc/nginx/sites-enabled/
    
    nginx -t
    
    systemctl reload nginx
    
    print_message "$GREEN" "✅ Nginx 配置完成"
}

# 主函数
main() {
    print_message "$GREEN" "=========================================="
    print_message "$GREEN" "  腾讯云 CVM 部署脚本"
    print_message "$GREEN" "=========================================="
    echo ""
    
    # 检查 root 权限
    check_root
    
    # 检查系统
    check_system
    
    # 更新系统
    update_system
    
    # 安装基础软件
    install_nodejs
    install_npm
    install_mysql
    install_pm2
    install_nginx
    
    # 配置 MySQL
    configure_mysql
    
    # 导入数据库 Schema
    import_schema
    
    # 克隆项目
    clone_project
    
    # 安装依赖
    install_dependencies
    
    # 构建项目
    build_project
    
    # 配置环境变量
    configure_env
    
    # 启动应用
    start_app
    
    # 配置 Nginx
    configure_nginx
    
    echo ""
    print_message "$GREEN" "=========================================="
    print_message "$GREEN" "  部署完成！"
    print_message "$GREEN" "=========================================="
    echo ""
    print_message "$BLUE" "访问地址: http://YOUR_SERVER_IP"
    print_message "$BLUE" "管理后台: http://YOUR_SERVER_IP/admin"
    echo ""
    print_message "$YELLOW" "后续步骤:"
    print_message "$YELLOW" "1. 配置域名 DNS 指向服务器 IP"
    print_message "$YELLOW" "2. 配置 SSL 证书（可选）"
    print_message "$YELLOW" "3. 配置 Clerk 生产环境密钥"
    print_message "$YELLOW" "4. 测试所有功能"
    echo ""
    print_message "$GREEN" "✅ 部署脚本执行完成！"
}

# 运行主函数
main
