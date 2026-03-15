#!/bin/bash

# VeloLabs 网站管理脚本
# 用于管理Next.js应用的启动、停止、重启和查看状态

APP_NAME="velolabs-website"
APP_DIR="/var/www/velolabs-website/.next/standalone"
APP_PID_FILE="/tmp/velolabs.pid"
LOG_FILE="/tmp/app.log"

# 颜色定义
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 检查应用是否运行
is_running() {
    if [ -f "$APP_PID_FILE" ]; then
        PID=$(cat $APP_PID_FILE)
        if ps -p $PID > /dev/null 2>&1; then
            return 0
        fi
    fi
    return 1
}

# 启动应用
start_app() {
    if is_running; then
        print_warning "应用已经在运行中 (PID: $(cat $APP_PID_FILE))"
        return 1
    fi
    
    print_status "启动应用..."
    
    # 检查端口是否被占用
    if lsof -i:3000 >/dev/null 2>&1; then
        print_error "端口3000被占用，尝试清理..."
        pkill -9 -f 'node.*next' || true
        sleep 2
    fi
    
    # 启动应用
    cd $APP_DIR
    PORT=3000 nohup node server.js > $LOG_FILE 2>&1 &
    PID=$!
    
    echo $PID > $APP_PID_FILE
    sleep 5
    
    if is_running; then
        print_status "应用启动成功 (PID: $PID)"
        print_status "日志文件: $LOG_FILE"
        
        # 测试应用
        if curl -s http://localhost:3000 > /dev/null; then
            print_status "应用响应正常"
        else
            print_warning "应用启动了但可能有问题，请查看日志"
        fi
        return 0
    else
        print_error "应用启动失败，请查看日志: $LOG_FILE"
        return 1
    fi
}

# 停止应用
stop_app() {
    if ! is_running; then
        print_warning "应用未运行"
        return 1
    fi
    
    print_status "停止应用..."
    PID=$(cat $APP_PID_FILE)
    kill $PID
    sleep 2
    
    if ps -p $PID > /dev/null 2>&1; then
        print_warning "正常关闭失败，强制关闭..."
        kill -9 $PID
        sleep 1
    fi
    
    rm -f $APP_PID_FILE
    print_status "应用已停止"
}

# 重启应用
restart_app() {
    stop_app
    sleep 2
    start_app
}

# 查看状态
status_app() {
    if is_running; then
        PID=$(cat $APP_PID_FILE)
        print_status "应用正在运行"
        print_status "PID: $PID"
        print_status "内存使用: $(ps -p $PID -o rss= | awk '{printf "%.2f MB", $1/1024}')"
        
        # 检查端口
        if lsof -i:3000 >/dev/null 2>&1; then
            print_status "端口3000: 监听中"
        else
            print_error "端口3000: 未监听"
        fi
        
        # 测试应用响应
        if curl -s http://localhost:3000 > /dev/null 2>&1; then
            print_status "应用响应: 正常"
        else
            print_error "应用响应: 异常"
        fi
    else
        print_warning "应用未运行"
    fi
    
    # 显示进程信息
    NODE_PROCESSES=$(ps aux | grep 'node.*server' | grep -v grep | wc -l)
    print_status "Node进程数: $NODE_PROCESSES"
}

# 查看日志
logs_app() {
    if [ -f "$LOG_FILE" ]; then
        print_status "应用日志 (最后50行):"
        echo ""
        tail -50 $LOG_FILE
    else
        print_error "日志文件不存在: $LOG_FILE"
    fi
}

# 主菜单
case "$1" in
    start)
        start_app
        ;;
    stop)
        stop_app
        ;;
    restart)
        restart_app
        ;;
    status)
        status_app
        ;;
    logs)
        logs_app
        ;;
    *)
        echo "VeloLabs 网站管理脚本"
        echo ""
        echo "用法: $0 {start|stop|restart|status|logs}"
        echo ""
        echo "命令:"
        echo "  start   - 启动应用"
        echo "  stop    - 停止应用"
        echo "  restart - 重启应用"
        echo "  status  - 查看应用状态"
        echo "  logs    - 查看应用日志"
        echo ""
        echo "示例:"
        echo "  $0 status"
        echo "  $0 restart"
        exit 1
        ;;
esac
