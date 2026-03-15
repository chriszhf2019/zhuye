#!/bin/bash

# 清理所有node进程
echo "清理旧进程..."
pkill -f "node.*next" || true
sleep 2

# 检查端口是否释放
if lsof -i:3000 >/dev/null 2>&1; then
    echo "端口3000仍被占用，强制关闭..."
    lsof -ti:3000 | xargs kill -9 2>/dev/null || true
    sleep 2
fi

# 确认端口已释放
if lsof -i:3000 >/dev/null 2>&1; then
    echo "错误：端口3000仍被占用"
    exit 1
fi

echo "端口3000已释放"

# 进入项目目录
cd /var/www/velolabs-website

# 删除所有PM2进程
pm2 delete all 2>/dev/null || true

# 使用npm start启动（不使用PM2）
echo "启动Next.js应用..."
NODE_ENV=production PORT=3000 nohup npm start > /var/log/velolabs/app.log 2>&1 &
APP_PID=$!

echo "应用已启动，PID: $APP_PID"
echo "等待应用启动..."
sleep 15

# 检查应用是否运行
if ps -p $APP_PID > /dev/null; then
    echo "✓ 应用进程运行中 (PID: $APP_PID)"
    
    # 测试本地访问
    if curl -s http://localhost:3000 > /dev/null; then
        echo "✓ 应用响应正常"
        echo "✓ 部署成功！"
        echo ""
        echo "应用日志：tail -f /var/log/velolabs/app.log"
        echo "访问地址：http://118.25.141.173"
    else
        echo "⚠ 应用启动了但响应异常，请查看日志"
        echo "日志：tail -50 /var/log/velolabs/app.log"
    fi
else
    echo "✗ 应用启动失败"
    echo "查看日志：tail -50 /var/log/velolabs/app.log"
fi
