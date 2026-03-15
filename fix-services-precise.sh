#!/bin/bash

# VeloLabs 精确修复脚本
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

# 修复 Nginx
fix_nginx() {
    print_message "$BLUE" "=========================================="
    print_message "$BLUE" "修复 Nginx 服务"
    print_message "$BLUE" "=========================================="
    echo ""
    
    # 检查 Nginx 配置
    print_message "$BLUE" "检查 Nginx 配置..."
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

# 修复应用依赖
fix_app_dependencies() {
    print_message "$BLUE" "=========================================="
    print_message "$BLUE" "修复应用依赖"
    print_message "$BLUE" "=========================================="
    echo ""
    
    # 检查 node_modules
    print_message "$BLUE" "检查 node_modules..."
    execute_on_server "ls -la /var/www/zhuye/node_modules 2>&1" | head -10
    
    # 删除旧的 node_modules
    print_message "$BLUE" "删除旧的 node_modules..."
    execute_on_server "cd /var/www/zhuye && rm -rf node_modules package-lock.json 2>&1"
    
    # 重新安装依赖
    print_message "$BLUE" "重新安装依赖..."
    execute_on_server "cd /var/www/zhuye && npm install 2>&1"
    
    # 验证 next 命令
    print_message "$BLUE" "验证 next 命令..."
    execute_on_server "cd /var/www/zhuye && npx next --version 2>&1"
    
    # 重新构建
    print_message "$BLUE" "重新构建项目..."
    execute_on_server "cd /var/www/zhuye && npm run build 2>&1"
    
    print_message "$GREEN" "✅ 依赖修复完成"
}

# 启动应用
start_app() {
    print_message "$BLUE" "=========================================="
    print_message "$BLUE" "启动应用"
    print_message "$BLUE" "=========================================="
    echo ""
    
    # 停止现有应用
    print_message "$BLUE" "停止现有应用..."
    execute_on_server "pm2 delete velolabs 2>&1"
    
    # 启动应用
    print_message "$BLUE" "启动应用..."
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
    execute_on_server "pm2 logs velolabs --lines 20 --nostream 2>&1"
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
    execute_on_server "curl -I http://localhost:3000 2>&1" | head -10
    
    print_message "$BLUE" "测试外部访问..."
    execute_on_server "curl -I http://localhost 2>&1" | head -10
}

# 主函数
main() {
    print_message "$GREEN" "=========================================="
    print_message "$GREEN" "  VeloLabs 精确修复脚本"
    print_message "$GREEN" "=========================================="
    echo ""
    
    # 修复 Nginx
    fix_nginx
    echo ""
    
    # 修复应用依赖
    fix_app_dependencies
    echo ""
    
    # 启动应用
    start_app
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