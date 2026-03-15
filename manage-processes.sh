#!/bin/bash

# VeloLabs 进程管理脚本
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

# 清理进程
cleanup_processes() {
    print_message "$BLUE" "=========================================="
    print_message "$BLUE" "清理进程"
    print_message "$BLUE" "=========================================="
    echo ""
    
    # 查找占用 3000 端口的进程
    print_message "$BLUE" "查找占用 3000 端口的进程..."
    execute_on_server "sudo lsof -i :3000 2>&1"
    
    # 停止 PM2 管理的进程
    print_message "$BLUE" "停止 PM2 管理的进程..."
    execute_on_server "pm2 delete all 2>&1"
    
    # 杀死占用 3000 端口的进程
    print_message "$BLUE" "杀死占用 3000 端口的进程..."
    execute_on_server "sudo pkill -f 'next start' 2>&1"
    execute_on_server "sudo pkill -f 'node.*3000' 2>&1"
    
    # 等待进程完全停止
    sleep 3
    
    # 验证端口已释放
    print_message "$BLUE" "验证端口 3000 已释放..."
    local port_status=$(execute_on_server "sudo lsof -i :3000 2>&1" | grep -q "LISTEN" && echo "occupied" || echo "free")
    if [ "$port_status" = "free" ]; then
        print_message "$GREEN" "✅ 端口 3000 已释放"
    else
        print_message "$YELLOW" "⚠️  端口 3000 仍被占用"
    fi
}

# 启动应用
start_app() {
    print_message "$BLUE" "=========================================="
    print_message "$BLUE" "启动应用"
    print_message "$BLUE" "=========================================="
    echo ""
    
    # 使用 PM2 启动应用
    print_message "$BLUE" "使用 PM2 启动应用..."
    execute_on_server "cd /var/www/zhuye && pm2 start npm --name 'velolabs' -- start 2>&1"
    
    # 保存 PM2 配置
    execute_on_server "pm2 save 2>&1"
    
    # 等待应用启动
    sleep 5
    
    # 检查状态
    print_message "$BLUE" "检查应用状态..."
    execute_on_server "pm2 status velolabs 2>&1"
    
    # 查看日志
    print_message "$BLUE" "查看应用日志..."
    execute_on_server "pm2 logs velolabs --lines 10 --nostream 2>&1"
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
    execute_on_server "curl -I http://localhost:3000 2>&1" | head -10
    
    print_message "$BLUE" "测试外部访问..."
    execute_on_server "curl -I http://localhost 2>&1" | head -10
}

# 主函数
main() {
    print_message "$GREEN" "=========================================="
    print_message "$GREEN" "  VeloLabs 进程管理脚本"
    print_message "$GREEN" "=========================================="
    echo ""
    
    # 清理进程
    cleanup_processes
    echo ""
    
    # 启动应用
    start_app
    echo ""
    
    # 验证服务
    verify_services
    echo ""
    
    print_message "$GREEN" "=========================================="
    print_message "$GREEN" "🎉 进程管理完成！"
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