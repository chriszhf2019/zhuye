#!/bin/bash

# VeloLabs 服务修复脚本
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

# 在服务器上执行命令
execute_on_server() {
    local command=$1
    ssh -o ConnectTimeout=30 -o StrictHostKeyChecking=no ${SERVER_USER}@${SERVER_IP} "${command}" 2>&1
}

# 诊断服务状态
diagnose_services() {
    print_message "$BLUE" "=========================================="
    print_message "$BLUE" "诊断服务状态"
    print_message "$BLUE" "=========================================="
    echo ""
    
    # 检查 Nginx
    print_message "$BLUE" "检查 Nginx 服务..."
    local nginx_status=$(execute_on_server "sudo systemctl is-active nginx" 2>&1)
    print_message "$YELLOW" "Nginx 状态: ${nginx_status}"
    
    # 检查 MySQL
    print_message "$BLUE" "检查 MySQL 服务..."
    local mysql_status=$(execute_on_server "sudo systemctl is-active mariadb" 2>&1)
    print_message "$YELLOW" "MySQL 状态: ${mysql_status}"
    
    # 检查应用
    print_message "$BLUE" "检查应用服务..."
    local app_status=$(execute_on_server "pm2 status velolabs 2>&1" | grep -E "online|stopped|errored" || echo "not found")
    print_message "$YELLOW" "应用状态: ${app_status}"
    
    # 检查端口占用
    print_message "$BLUE" "检查端口占用..."
    execute_on_server "sudo netstat -tlnp 2>&1 | grep -E ':80 |:443 |:3000 '"
    
    # 检查 Nginx 错误日志
    print_message "$BLUE" "检查 Nginx 错误日志..."
    execute_on_server "sudo tail -20 /var/log/nginx/error.log 2>&1"
}

# 修复 Nginx
fix_nginx() {
    print_message "$BLUE" "=========================================="
    print_message "$BLUE" "修复 Nginx 服务"
    print_message "$BLUE" "=========================================="
    echo ""
    
    # 检查 Nginx 配置
    print_message "$BLUE" "测试 Nginx 配置..."
    execute_on_server "sudo nginx -t 2>&1"
    
    # 重启 Nginx
    print_message "$BLUE" "重启 Nginx..."
    execute_on_server "sudo systemctl restart nginx 2>&1"
    
    # 检查状态
    local nginx_status=$(execute_on_server "sudo systemctl is-active nginx" 2>&1)
    if [ "$nginx_status" = "active" ]; then
        print_message "$GREEN" "✅ Nginx 启动成功"
    else
        print_message "$RED" "❌ Nginx 启动失败"
        print_message "$YELLOW" "查看错误日志..."
        execute_on_server "sudo journalctl -u nginx -n 20 --no-pager 2>&1"
    fi
}

# 修复 MySQL
fix_mysql() {
    print_message "$BLUE" "=========================================="
    print_message "$BLUE" "修复 MySQL 服务"
    print_message "$BLUE" "=========================================="
    echo ""
    
    # 启动 MySQL
    print_message "$BLUE" "启动 MySQL..."
    execute_on_server "sudo systemctl start mariadb 2>&1"
    
    # 检查状态
    local mysql_status=$(execute_on_server "sudo systemctl is-active mariadb" 2>&1)
    if [ "$mysql_status" = "active" ]; then
        print_message "$GREEN" "✅ MySQL 启动成功"
    else
        print_message "$RED" "❌ MySQL 启动失败"
        print_message "$YELLOW" "查看错误日志..."
        execute_on_server "sudo journalctl -u mariadb -n 20 --no-pager 2>&1"
    fi
}

# 修复应用
fix_app() {
    print_message "$BLUE" "=========================================="
    print_message "$BLUE" "修复应用服务"
    print_message "$BLUE" "=========================================="
    echo ""
    
    # 检查应用目录
    print_message "$BLUE" "检查应用目录..."
    execute_on_server "ls -la /var/www/zhuye 2>&1"
    
    # 检查环境变量
    print_message "$BLUE" "检查环境变量..."
    execute_on_server "cat /var/www/zhuye/.env.production 2>&1"
    
    # 停止现有应用
    print_message "$BLUE" "停止现有应用..."
    execute_on_server "pm2 delete velolabs 2>&1"
    
    # 启动应用
    print_message "$BLUE" "启动应用..."
    execute_on_server "cd /var/www/zhuye && pm2 start npm --name 'velolabs' -- start 2>&1"
    
    # 保存 PM2 配置
    execute_on_server "pm2 save 2>&1"
    
    # 检查状态
    sleep 3
    local app_status=$(execute_on_server "pm2 status velolabs 2>&1")
    print_message "$YELLOW" "应用状态: ${app_status}"
    
    # 查看日志
    print_message "$BLUE" "查看应用日志..."
    execute_on_server "pm2 logs velolabs --lines 20 --nostream 2>&1"
}

# 更新云端代码
update_cloud_code() {
    print_message "$BLUE" "=========================================="
    print_message "$BLUE" "更新云端代码"
    print_message "$BLUE" "=========================================="
    echo ""
    
    # 备份当前代码
    print_message "$BLUE" "备份当前代码..."
    execute_on_server "cd /var/www && sudo mv zhuye zhuye.backup.$(date +%Y%m%d_%H%M%S) 2>&1"
    
    # 拉取最新代码
    print_message "$BLUE" "拉取最新代码..."
    execute_on_server "cd /var/www && git clone https://github.com/chriszhf2019/zhuye.git 2>&1"
    
    # 安装依赖
    print_message "$BLUE" "安装依赖..."
    execute_on_server "cd /var/www/zhuye && npm install --production 2>&1"
    
    # 构建项目
    print_message "$BLUE" "构建项目..."
    execute_on_server "cd /var/www/zhuye && npm run build 2>&1"
    
    # 配置环境变量
    print_message "$BLUE" "配置环境变量..."
    execute_on_server "cd /var/www/zhuye && cat > .env.production << 'EOFENV'
DATABASE_URL=mysql://localhost:3306/velolabs
DATABASE_USER=velolabs_admin
DATABASE_PASSWORD=velolabs_secure_password_2024
NODE_ENV=production
NEXT_PUBLIC_APP_URL=https://velolabs.top
NEXT_PUBLIC_CLERK_PUBLISHABLE_KEY=pk_test_ZGlzY3JldGUtbGFiLTcwSqe9a7wn3b6HLr7qtEFIqW1
CLERK_SECRET_KEY=sk_test_vh6i5eQUmJbzzWbSCP9stqm3JXPGkfANzuCupEaxYi
NEXT_PUBLIC_CLERK_SIGN_IN_URL=/sign-in
NEXT_PUBLIC_CLERK_SIGN_UP_URL=/sign-up
NEXT_PUBLIC_CLERK_AFTER_SIGN_IN_URL=/admin
NEXT_PUBLIC_CLERK_AFTER_SIGN_UP_URL=/admin
EOFENV" 2>&1
    
    print_message "$GREEN" "✅ 代码更新完成"
}

# 验证服务
verify_services() {
    print_message "$BLUE" "=========================================="
    print_message "$BLUE" "验证服务"
    print_message "$BLUE" "=========================================="
    echo ""
    
    # 验证 Nginx
    print_message "$BLUE" "验证 Nginx..."
    local nginx_status=$(execute_on_server "sudo systemctl is-active nginx" 2>&1)
    if [ "$nginx_status" = "active" ]; then
        print_message "$GREEN" "✅ Nginx 运行正常"
    else
        print_message "$RED" "❌ Nginx 未运行"
    fi
    
    # 验证 MySQL
    print_message "$BLUE" "验证 MySQL..."
    local mysql_status=$(execute_on_server "sudo systemctl is-active mariadb" 2>&1)
    if [ "$mysql_status" = "active" ]; then
        print_message "$GREEN" "✅ MySQL 运行正常"
    else
        print_message "$RED" "❌ MySQL 未运行"
    fi
    
    # 验证应用
    print_message "$BLUE" "验证应用..."
    local app_status=$(execute_on_server "pm2 status velolabs 2>&1" | grep -q "online" && echo "online" || echo "offline")
    if [ "$app_status" = "online" ]; then
        print_message "$GREEN" "✅ 应用运行正常"
    else
        print_message "$RED" "❌ 应用未运行"
    fi
    
    # 测试端口
    print_message "$BLUE" "测试端口访问..."
    execute_on_server "curl -I http://localhost:3000 2>&1" | head -5
}

# 主函数
main() {
    print_message "$GREEN" "=========================================="
    print_message "$GREEN" "  VeloLabs 服务修复脚本"
    print_message "$GREEN" "=========================================="
    echo ""
    
    # 诊断服务
    diagnose_services
    echo ""
    
    # 修复 Nginx
    fix_nginx
    echo ""
    
    # 修复 MySQL
    fix_mysql
    echo ""
    
    # 修复应用
    fix_app
    echo ""
    
    # 更新云端代码
    update_cloud_code
    echo ""
    
    # 修复应用（重新启动）
    fix_app
    echo ""
    
    # 验证服务
    verify_services
    echo ""
    
    print_message "$GREEN" "=========================================="
    print_message "$GREEN" "🎉 修复完成！"
    print_message "$GREEN" "=========================================="
    echo ""
    print_message "$BLUE" "访问地址："
    print_message "$GREEN" "  主页: http://${SERVER_IP}"
    print_message "$GREEN" "  管理后台: http://${SERVER_IP}/admin"
    print_message "$GREEN" "  登录页面: http://${SERVER_IP}/login"
    echo ""
}

# 执行主函数
main