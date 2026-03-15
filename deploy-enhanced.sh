#!/bin/bash

# VeloLabs 增强部署脚本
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
    
    # 检查网络连接
    if ! ping -c 3 ${SERVER_IP} >/dev/null 2>&1; then
        print_message "$RED" "❌ 无法访问服务器 ${SERVER_IP}"
        print_message "$YELLOW" "请检查："
        print_message "$YELLOW" "1. 网络连接是否正常"
        print_message "$YELLOW" "2. 服务器 IP: ${SERVER_IP}"
        print_message "$YELLOW" "3. 服务器是否在线"
        print_message "$YELLOW" "4. 防火墙是否允许 SSH (端口 22)"
        return 1
    fi
    
    # 尝试 SSH 连接
    if ssh -o ConnectTimeout=10 -o StrictHostKeyChecking=no ${SERVER_USER}@${SERVER_IP} "echo 'SSH 连接成功'" 2>/dev/null; then
        print_message "$GREEN" "✅ SSH 连接成功"
        return 0
    else
        print_message "$RED" "❌ SSH 连接失败"
        print_message "$YELLOW" "请检查："
        print_message "$YELLOW" "1. 网络连接是否正常"
        print_message "$YELLOW" "2. 服务器 IP: ${SERVER_IP}"
        print_message "$YELLOW" "3. 服务器是否在线"
        print_message "$YELLOW" "4. 防火墙是否允许 SSH (端口 22)"
        return 1
    fi
}

# 在服务器上执行命令
execute_on_server() {
    local command=$1
    local timeout=${2:-30}
    
    print_message "$BLUE" "执行命令: ${command}"
    
    # 使用 timeout 防止命令挂起
    ssh -o ConnectTimeout=${timeout} -o StrictHostKeyChecking=no ${SERVER_USER}@${SERVER_IP} "${command}" 2>&1
    
    local exit_code=$?
    
    if [ $exit_code -eq 0 ]; then
        print_message "$GREEN" "✅ 命令执行成功"
        return 0
    else
        print_message "$RED" "❌ 命令执行失败 (退出码: ${exit_code})"
        return 1
    fi
}

# 检查服务状态
check_service_status() {
    local service=$1
    print_message "$BLUE" "检查 ${service} 服务状态..."
    
    local status=$(execute_on_server "sudo systemctl is-active ${service}" 2>&1 | grep -q "active")
    
    if [ "$status" = "active" ]; then
        print_message "$GREEN" "✅ ${service} 服务运行中"
        return 0
    else
        print_message "$RED" "❌ ${service} 服务未运行"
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
    if ! execute_on_server "sudo apt update && sudo apt upgrade -y"; then
        print_message "$RED" "❌ 系统更新失败"
        return 1
    fi
    print_message "$GREEN" "✅ 系统更新完成"
    
    # 安装基础工具
    print_message "$BLUE" "安装基础工具..."
    if ! execute_on_server "sudo apt install -y git curl wget nano unzip"; then
        print_message "$RED" "❌ 基础工具安装失败"
        return 1
    fi
    print_message "$GREEN" "✅ 基础工具安装完成"
    
    # 安装 Node.js
    print_message "$BLUE" "安装 Node.js 18.x..."
    if ! execute_on_server "curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -"; then
        print_message "$RED" "❌ Node.js 安装失败"
        return 1
    fi
    
    # 验证 Node.js 安装
    if ! execute_on_server "node -v"; then
        print_message "$RED" "❌ Node.js 验证失败"
        return 1
    fi
    
    local node_version=$(execute_on_server "node -v" 2>&1 | head -1)
    print_message "$GREEN" "✅ Node.js 安装成功: ${node_version}"
    
    # 安装 npm
    print_message "$BLUE" "安装 npm..."
    if ! execute_on_server "sudo apt install -y npm"; then
        print_message "$RED" "❌ npm 安装失败"
        return 1
    fi
    
    # 验证 npm 安装
    if ! execute_on_server "npm -v"; then
        print_message "$RED" "❌ npm 验证失败"
        return 1
    fi
    
    local npm_version=$(execute_on_server "npm -v" 2>&1 | head -1)
    print_message "$GREEN" "✅ npm 安装成功: ${npm_version}"
    
    # 安装 MySQL/MariaDB
    print_message "$BLUE" "安装 MySQL/MariaDB..."
    if ! execute_on_server "sudo apt install -y mariadb-server mariadb-client"; then
        print_message "$RED" "❌ MySQL/MariaDB 安装失败"
        return 1
    fi
    
    # 启动数据库服务
    print_message "$BLUE" "启动数据库服务..."
    if ! execute_on_server "sudo systemctl start mariadb"; then
        print_message "$RED" "❌ 数据库服务启动失败"
        return 1
    fi
    
    # 启用数据库服务
    if ! execute_on_server "sudo systemctl enable mariadb"; then
        print_message "$RED" "❌ 数据库服务自启失败"
        return 1
    fi
    
    # 验证数据库服务
    if ! check_service_status "mariadb"; then
        return 1
    fi
    
    print_message "$GREEN" "✅ MySQL/MariaDB 安装并启动完成"
    
    # 配置 MySQL
    print_message "$BLUE" "配置 MySQL 数据库..."
    
    # 使用 heredoc 创建多行 SQL
    if ! execute_on_server "mysql -u root -p'${SERVER_PASSWORD}' << 'EOFSQL'
CREATE DATABASE IF NOT EXISTS velolabs;
CREATE USER IF NOT EXISTS 'velolabs_admin'@'%' IDENTIFIED BY 'velolabs_secure_password_2024';
GRANT ALL PRIVILEGES ON velolabs.* TO 'velolabs_admin'@'%';
FLUSH PRIVILEGES;
EXIT;
EOFSQL'" 2>&1; then
        print_message "$RED" "❌ MySQL 配置失败"
        return 1
    fi
    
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
    if ! execute_on_server "sudo mkdir -p /var/www"; then
        print_message "$RED" "❌ 项目目录创建失败"
        return 1
    fi
    
    # 设置目录权限
    if ! execute_on_server "sudo chown -R ${SERVER_USER}:${SERVER_USER} /var/www"; then
        print_message "$RED" "❌ 目录权限设置失败"
        return 1
    fi
    
    if ! execute_on_server "sudo chmod -R 755 /var/www"; then
        print_message "$RED" "❌ 目录权限设置失败"
        return 1
    fi
    
    print_message "$GREEN" "✅ 项目目录创建完成"
    
    # 克隆项目
    print_message "$BLUE" "克隆项目代码..."
    if ! execute_on_server "cd /var/www && git clone https://github.com/chriszhf2019/zhuye.git"; then
        print_message "$RED" "❌ 项目克隆失败"
        return 1
    fi
    
    # 验证克隆
    if ! execute_on_server "ls /var/www/zhuye"; then
        print_message "$RED" "❌ 项目目录验证失败"
        return 1
    fi
    
    print_message "$GREEN" "✅ 项目代码克隆完成"
    
    # 安装依赖
    print_message "$BLUE" "安装项目依赖..."
    if ! execute_on_server "cd /var/www/zhuye && npm install --production"; then
        print_message "$RED" "❌ 项目依赖安装失败"
        return 1
    fi
    
    # 验证依赖安装
    if ! execute_on_server "ls /var/www/zhuye/node_modules | head -10"; then
        print_message "$RED" "❌ 依赖验证失败"
        return 1
    fi
    
    print_message "$GREEN" "✅ 项目依赖安装完成"
    
    # 构建项目
    print_message "$BLUE" "构建项目..."
    if ! execute_on_server "cd /var/www/zhuye && npm run build"; then
        print_message "$RED" "❌ 项目构建失败"
        return 1
    fi
    
    # 验证构建
    if ! execute_on_server "ls /var/www/zhuye/.next"; then
        print_message "$RED" "❌ 项目构建验证失败"
        return 1
    fi
    
    print_message "$GREEN" "✅ 项目构建完成"
    
    # 配置环境变量
    print_message "$BLUE" "配置环境变量..."
    if ! execute_on_server "cd /var/www/zhuye && cat > .env.production << 'EOFENV'
DATABASE_URL=mysql://localhost:3306/velolabs
DATABASE_USER=velolabs_admin
DATABASE_PASSWORD=velolabs_secure_password_2024
NODE_ENV=production
NEXT_PUBLIC_APP_URL=https://velolabs.top
EOFENV'" 2>&1; then
        print_message "$RED" "❌ 环境变量配置失败"
        return 1
    fi
    
    print_message "$GREEN" "✅ 环境变量配置完成"
}

# 第三步：开放端口
step3_open_ports() {
    print_message "$GREEN" "=========================================="
    print_message "$GREEN" "第三步：开放端口 80/443"
    print_message "$GREEN" "=========================================="
    echo ""
    
    # 开放 HTTP 端口
    print_message "$BLUE" "开放 HTTP 端口 80..."
    if ! execute_on_server "sudo ufw allow 80/tcp"; then
        print_message "$RED" "❌ HTTP 端口开放失败"
        return 1
    fi
    
    # 开放 HTTPS 端口
    print_message "$BLUE" "开放 HTTPS 端口 443..."
    if ! execute_on_server "sudo ufw allow 443/tcp"; then
        print_message "$RED" "❌ HTTPS 端口开放失败"
        return 1
    fi
    
    # 开放应用端口
    print_message "$BLUE" "开放应用端口 3000..."
    if ! execute_on_server "sudo ufw allow 3000/tcp"; then
        print_message "$RED" "❌ 应用端口开放失败"
        return 1
    fi
    
    # 启用防火墙
    print_message "$BLUE" "启用防火墙..."
    if ! execute_on_server "sudo ufw enable"; then
        print_message "$RED" "❌ 防火墙启用失败"
        return 1
    fi
    
    # 验证防火墙状态
    if ! execute_on_server "sudo ufw status"; then
        print_message "$RED" "❌ 防火墙状态验证失败"
        return 1
    fi
    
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
    if ! execute_on_server "sudo npm install -g pm2"; then
        print_message "$RED" "❌ PM2 安装失败"
        return 1
    fi
    
    # 验证 PM2 安装
    if ! execute_on_server "pm2 -v"; then
        print_message "$RED" "❌ PM2 验证失败"
        return 1
    fi
    
    local pm2_version=$(execute_on_server "pm2 -v" 2>&1 | head -1)
    print_message "$GREEN" "✅ PM2 安装成功: ${pm2_version}"
    
    # 启动应用
    print_message "$BLUE" "启动应用..."
    if ! execute_on_server "cd /var/www/zhuye && pm2 start npm --name 'velolabs' -- start"; then
        print_message "$RED" "❌ 应用启动失败"
        return 1
    fi
    
    # 保存 PM2 配置
    if ! execute_on_server "pm2 save"; then
        print_message "$RED" "❌ PM2 配置保存失败"
        return 1
    fi
    
    # 验证应用状态
    if ! execute_on_server "pm2 status velolabs"; then
        print_message "$RED" "❌ 应用状态验证失败"
        return 1
    fi
    
    print_message "$GREEN" "✅ 应用启动完成"
    
    # 配置 Nginx
    print_message "$BLUE" "配置 Nginx..."
    
    # 创建 Nginx 配置文件
    if ! execute_on_server "sudo cat > /etc/nginx/sites-available/velolabs.top << 'EOFNGINX'
server {
    listen 80;
    server_name velolabs.top www.velolabs.top;
    
    access_log /var/log/nginx/velolabs.access.log;
    error_log /var/log/nginx/velolabs.error.log;
    
    location /_next/static {
        alias /var/www/zhuye/.next/static;
        expires 365d;
        add_header Cache-Control \"public, immutable\";
    }
    
    location /_next/image {
        alias /var/www/zhuye/.next/image;
        expires 365d;
        add_header Cache-Control \"public, immutable\";
    }
    
    location / {
        proxy_pass http://localhost:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \\\\$http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_cache_bypass \\\\$http_upgrade;
        proxy_set_header Host \\\\$host;
        proxy_set_header X-Real-IP \\\\$remote_addr;
        proxy_set_header X-Forwarded-For \\\\$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \\\\$scheme;
    }
}
EOFNGINX'" 2>&1; then
        print_message "$RED" "❌ Nginx 配置文件创建失败"
        return 1
    fi
    
    # 启用 Nginx 配置
    if ! execute_on_server "sudo ln -sf /etc/nginx/sites-available/velolabs.top /etc/nginx/sites-enabled/"; then
        print_message "$RED" "❌ Nginx 配置启用失败"
        return 1
    fi
    
    # 测试 Nginx 配置
    if ! execute_on_server "sudo nginx -t"; then
        print_message "$RED" "❌ Nginx 配置测试失败"
        return 1
    fi
    
    # 重启 Nginx
    if ! execute_on_server "sudo systemctl restart nginx"; then
        print_message "$RED" "❌ Nginx 重启失败"
        return 1
    fi
    
    # 验证 Nginx 状态
    if ! check_service_status "nginx"; then
        return 1
    fi
    
    print_message "$GREEN" "✅ Nginx 配置完成"
}

# 诊断问题
diagnose_issues() {
    print_message "$YELLOW" "=========================================="
    print_message "$YELLOW" "诊断问题"
    print_message "$YELLOW" "=========================================="
    echo ""
    
    # 检查服务器在线状态
    print_message "$BLUE" "检查服务器在线状态..."
    if ! ping -c 3 ${SERVER_IP} >/dev/null 2>&1; then
        print_message "$RED" "❌ 服务器无法访问"
        return 1
    fi
    
    print_message "$GREEN" "✅ 服务器在线"
    
    # 检查端口占用
    print_message "$BLUE" "检查端口占用..."
    local ports=$(execute_on_server "sudo netstat -tlnp 2>&1" || echo "")
    
    if echo "$ports" | grep -q ":80 "; then
        print_message "$YELLOW" "⚠️  端口 80 已被占用"
    fi
    if echo "$ports" | grep -q ":443 "; then
        print_message "$YELLOW" "⚠️  端口 443 已被占用"
    fi
    if echo "$ports" | grep -q ":3000 "; then
        print_message "$YELLOW" "⚠️  端口 3000 已被占用"
    fi
    
    print_message "$GREEN" "✅ 端口检查完成"
    
    # 检查服务状态
    print_message "$BLUE" "检查服务状态..."
    
    if ! check_service_status "nginx"; then
        print_message "$RED" "❌ Nginx 服务未运行"
    fi
    
    if ! check_service_status "mariadb"; then
        print_message "$RED" "❌ MySQL 服务未运行"
    fi
    
    if ! execute_on_server "pm2 status velolabs" 2>&1 | grep -q "online"; then
        print_message "$RED" "❌ 应用未运行"
    fi
    
    print_message "$GREEN" "✅ 服务状态检查完成"
}

# 修复服务启动
fix_services() {
    print_message "$YELLOW" "=========================================="
    print_message "$YELLOW" "修复服务启动"
    print_message "$YELLOW" "=========================================="
    echo ""
    
    # 检查并修复 Nginx
    print_message "$BLUE" "检查并修复 Nginx..."
    
    local nginx_status=$(execute_on_server "sudo systemctl is-active nginx" 2>&1 | grep -q "active")
    
    if [ "$nginx_status" != "active" ]; then
        print_message "$YELLOW" "Nginx 未运行，尝试启动..."
        
        if ! execute_on_server "sudo systemctl start nginx"; then
            print_message "$RED" "❌ Nginx 启动失败"
        else
            print_message "$GREEN" "✅ Nginx 启动成功"
        fi
    else
        print_message "$GREEN" "✅ Nginx 已运行"
    fi
    
    # 检查并修复 MySQL
    print_message "$BLUE" "检查并修复 MySQL..."
    
    local mysql_status=$(execute_on_server "sudo systemctl is-active mariadb" 2>&1 | grep -q "active")
    
    if [ "$mysql_status" != "active" ]; then
        print_message "$YELLOW" "MySQL 未运行，尝试启动..."
        
        if ! execute_on_server "sudo systemctl start mariadb"; then
            print_message "$RED" "❌ MySQL 启动失败"
        else
            print_message "$GREEN" "✅ MySQL 启动成功"
        fi
    else
        print_message "$GREEN" "✅ MySQL 已运行"
    fi
    
    # 检查并修复应用
    print_message "$BLUE" "检查并修复应用..."
    
    local app_status=$(execute_on_server "pm2 status velolabs" 2>&1 | grep -q "online")
    
    if [ "$app_status" != "online" ]; then
        print_message "$YELLOW" "应用未运行，尝试启动..."
        
        if ! execute_on_server "cd /var/www/zhuye && pm2 restart velolabs"; then
            print_message "$RED" "❌ 应用重启失败"
        else
            print_message "$GREEN" "✅ 应用重启成功"
        fi
    else
        print_message "$GREEN" "✅ 应用已运行"
    fi
    
    print_message "$GREEN" "✅ 服务修复完成"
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
    print_message "$YELLOW" "5. 如果服务不可用，运行：./deploy-enhanced.sh fix"
    echo ""
    print_message "$GREEN" "✅ 增强部署脚本执行完成！"
}

# 主函数
main() {
    print_message "$GREEN" "=========================================="
    print_message "$GREEN" "  VeloLabs 增强部署脚本"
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
    print_message "$BLUE" "请选择操作："
    print_message "$YELLOW" "1. 完整部署（初始化 + 部署 + 启动服务）"
    print_message "$YELLOW" "2. 仅启动服务（修复现有部署）"
    print_message "$YELLOW" "3. 诊断问题（检查服务状态）"
    print_message "$YELLOW" "4. 修复服务（自动修复启动问题）"
    print_message "$YELLOW" "5. 重新部署（完整流程）"
    echo ""
    read -p "请输入选项 (1/2/3/4/5): " choice
    
    case $choice in
        1)
            echo ""
            print_message "$BLUE" "开始完整部署..."
            echo ""
            
            # 执行部署步骤
            if ! step1_init_server; then
                error_exit "服务器初始化失败"
            fi
            
            if ! step2_deploy_app; then
                error_exit "应用部署失败"
            fi
            
            if ! step3_open_ports; then
                error_exit "端口开放失败"
            fi
            
            if ! step4_start_services; then
                error_exit "服务启动失败"
            fi
            
            # 部署完成总结
            deployment_summary
            ;;
            
        2)
            echo ""
            print_message "$BLUE" "尝试启动服务..."
            echo ""
            
            # 修复服务
            if ! fix_services; then
                error_exit "服务修复失败"
            fi
            
            echo ""
            print_message "$GREEN" "✅ 服务修复完成"
            ;;
            
        3)
            echo ""
            print_message "$BLUE" "诊断问题..."
            echo ""
            
            # 诊断
            if ! diagnose_issues; then
                error_exit "诊断失败"
            fi
            
            echo ""
            print_message "$GREEN" "✅ 诊断完成"
            ;;
            
        4)
            echo ""
            print_message "$BLUE" "重新部署..."
            echo ""
            
            # 执行完整部署
            if ! step1_init_server; then
                error_exit "服务器初始化失败"
            fi
            
            if ! step2_deploy_app; then
                error_exit "应用部署失败"
            fi
            
            if ! step3_open_ports; then
                error_exit "端口开放失败"
            fi
            
            if ! step4_start_services; then
                error_exit "服务启动失败"
            fi
            
            # 部署完成总结
            deployment_summary
            ;;
            
        *)
            print_message "$YELLOW" "无效选项"
            exit 1
            ;;
    esac
}
