#!/bin/bash

# VeloLabs 服务验证脚本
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
    ssh -o ConnectTimeout=60 -o StrictHostKeyChecking=no ${SERVER_USER}@${SERVER_IP} "${command}" 2>&1
}

# 验证服务
verify_services() {
    print_message "$BLUE" "=========================================="
    print_message "$BLUE" "验证服务状态"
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
    
    # 测试应用端口
    print_message "$BLUE" "测试应用端口 (3000)..."
    execute_on_server "curl -I http://localhost:3000 2>&1" | head -10
    
    # 测试 Nginx 端口
    print_message "$BLUE" "测试 Nginx 端口 (80)..."
    execute_on_server "curl -I http://localhost 2>&1" | head -10
    
    # 测试外部访问
    print_message "$BLUE" "测试外部访问..."
    execute_on_server "curl -I http://${SERVER_IP} 2>&1" | head -10
    
    # 检查 PM2 状态
    print_message "$BLUE" "检查 PM2 状态..."
    execute_on_server "pm2 status 2>&1"
    
    # 检查 PM2 日志
    print_message "$BLUE" "检查 PM2 日志..."
    execute_on_server "pm2 logs velolabs --lines 10 --nostream 2>&1"
}

# 修复 PM2 应用
fix_pm2_app() {
    print_message "$BLUE" "=========================================="
    print_message "$BLUE" "修复 PM2 应用"
    print_message "$BLUE" "=========================================="
    echo ""
    
    # 停止所有应用
    print_message "$BLUE" "停止所有 PM2 应用..."
    execute_on_server "pm2 delete all 2>&1"
    
    # 直接启动 Next.js
    print_message "$BLUE" "直接启动 Next.js..."
    execute_on_server "cd /var/www/zhuye && pm2 start npx --name 'velolabs' -- next start -p 3000 2>&1"
    
    # 保存 PM2 配置
    execute_on_server "pm2 save 2>&1"
    
    # 等待应用启动
    sleep 5
    
    # 检查状态
    print_message "$BLUE" "检查应用状态..."
    execute_on_server "pm2 status 2>&1"
}

# 主函数
main() {
    print_message "$GREEN" "=========================================="
    print_message "$GREEN" "  VeloLabs 服务验证脚本"
    print_message "$GREEN" "=========================================="
    echo ""
    
    # 验证服务
    verify_services
    echo ""
    
    # 修复 PM2 应用
    fix_pm2_app
    echo ""
    
    # 再次验证服务
    verify_services
    echo ""
    
    print_message "$GREEN" "=========================================="
    print_message "$GREEN" "🎉 验证完成！"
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