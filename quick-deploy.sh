#!/bin/bash

# VeloLabs 快速部署脚本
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

# 第一步：初始化服务器环境
step1_init_server() {
    print_message "$GREEN" "=========================================="
    print_message "$GREEN" "第一步：初始化服务器环境"
    print_message "$GREEN" "=========================================="
    echo ""
    
    # 更新系统
    print_message "$BLUE" "更新系统..."
    execute_on_server "sudo apt update && sudo apt upgrade -y"
    
    # 安装基础工具
    print_message "$BLUE" "安装基础工具..."
    execute_on_server "sudo apt install -y git curl wget nano unzip"
    
    # 安装 Node.js
    print_message "$BLUE" "安装 Node.js 18.x..."
    execute_on_server "curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -"
    execute_on_server "sudo apt install -y nodejs"
    execute_on_server "node -v"
    
    # 安装 npm
    print_message "$BLUE" "安装 npm..."
    execute_on_server "sudo apt install -y npm"
    execute_on_server "npm -v"
    
    # 安装 MySQL/MariaDB
    print_message "$BLUE" "安装 MySQL/MariaDB..."
    execute_on_server "sudo apt install -y mariadb-server mariadb-client"
    execute_on_server "sudo systemctl start mariadb"
    execute_on_server "sudo systemctl enable mariadb"
    
    # 配置 MySQL
    print_message "$BLUE" "配置 MySQL 数据库..."
    execute_on_server "mysql -u root -p'${SERVER_PASSWORD}' << 'EOFMYSQL'
CREATE DATABASE IF NOT EXISTS velolabs;
CREATE USER IF NOT EXISTS 'velolabs_admin'@'%' IDENTIFIED BY 'velolabs_secure_password_2024';
GRANT ALL PRIVILEGES ON velolabs.* TO 'velolabs_admin'@'%';
FLUSH PRIVILEGES;
EXIT;
EOFMYSQL"
    
    print_message "$GREEN" "✅ MySQL 数据库配置完成"
}

# 第二步：部署应用
step2_deploy_app() {
    print_message "$GREEN" "=========================================="
    print_message "$GREEN" "第二步：部署应用"
    print_message "$GREEN" "=========================================="
    echo ""
    
    # 创建项目目录
    print_message "$BLUE" "创建项目目录..."
    execute_on_server "sudo mkdir -p /var/www"
    execute_on_server "sudo chown -R \${SERVER_USER}:\${SERVER_USER} /var/www"
    execute_on_server "sudo chmod -R 755 /var/www"
    
    # 克隆项目
    print_message "$BLUE" "克隆项目代码..."
    execute_on_server "cd /var/www && git clone https://github.com/chriszhf2019/zhuye.git"
    
    # 安装依赖
    print_message "$BLUE" "安装项目依赖..."
    execute_on_server "cd /var/www/zhuye && npm install --production"
    
    # 构建项目
    print_message "$BLUE" "构建项目..."
    execute_on_server "cd /var/www/zhuye && npm run build"
    
    # 配置环境变量
    print_message "$BLUE" "配置环境变量..."
    execute_on_server "cd /var/www/zhuye && cat > .env.production << 'EOFENV'
DATABASE_URL=mysql://localhost:3306/velolabs
DATABASE_USER=velolabs_admin
DATABASE_PASSWORD=velolabs_secure_password_2024
NODE_ENV=production
NEXT_PUBLIC_APP_URL=https://velolabs.top
EOFENV'"
    
    print_message "$GREEN" "✅ 应用部署完成"
}

# 第三步：开放端口
step3_open_ports() {
    print_message "$GREEN" "=========================================="
    print_message "$GREEN" "第三步：开放端口 80/443"
    print_message "$GREEN" "=========================================="
    echo ""
    
    # 开放 HTTP 端口
    print_message "$BLUE" "开放 HTTP 端口 80..."
    execute_on_server "sudo ufw allow 80/tcp"
    
    # 开放 HTTPS 端口
    print_message "$BLUE" "开放 HTTPS 端口 443..."
    execute_on_server "sudo ufw allow 443/tcp"
    
    # 开放应用端口
    print_message "$BLUE" "开放应用端口 3000..."
    execute_on_server "sudo ufw allow 3000/tcp"
    
    # 启用防火墙
    print_message "$BLUE" "启用防火墙..."
    execute_on_server "sudo ufw enable"
    execute_on_server "sudo ufw status"
    
    print_message "$GREEN" "✅ 端口开放完成"
}

# 第四步：启动服务
step4_start_services() {
    print_message "$GREEN" "=========================================="
    print_message "$GREEN" "第四步：启动服务"
    print_message "$GREEN" "=========================================="
    echo ""
    
    # 安装 PM2
    print_message "$BLUE" "安装 PM2..."
    execute_on_server "sudo npm install -g pm2"
    execute_on_server "pm2 -v"
    
    # 启动应用
    print_message "$BLUE" "启动应用..."
    execute_on_server "cd /var/www/zhuye && pm2 start npm --name 'velolabs' -- start"
    execute_on_server "pm2 save"
    execute_on_server "pm2 status"
    
    # 配置 Nginx
    print_message "$BLUE" "配置 Nginx..."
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
EOFNGINX'"
    
    # 启用 Nginx 配置
    execute_on_server "sudo ln -sf /etc/nginx/sites-available/velolabs.top /etc/nginx/sites-enabled/"
    execute_on_server "sudo nginx -t"
    execute_on_server "sudo systemctl restart nginx"
    execute_on_server "sudo systemctl status nginx"
    
    print_message "$GREEN" "✅ 服务启动完成"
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
    print_message "$GREEN" "✅ 快速部署脚本执行完成！"
}

# 主函数
main() {
    print_message "$GREEN" "=========================================="
    print_message "$GREEN" "  VeloLabs 快速部署脚本"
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
    print_message "$BLUE" "开始快速部署..."
    echo ""
    
    # 执行部署步骤
    step1_init_server
    step2_deploy_app
    step3_open_ports
    step4_start_services
    
    # 部署完成总结
    deployment_summary
}

# 运行主函数
main
