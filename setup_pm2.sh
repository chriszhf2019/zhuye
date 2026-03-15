#!/bin/bash

# PM2配置脚本

# 进入standalone目录
cd /var/www/velolabs-website/.next/standalone

# 创建PM2配置文件
cat > ecosystem.config.js << 'EOF'
module.exports = {
  apps: [{
    name: "velolabs-website",
    script: "server.js",
    cwd: "/var/www/velolabs-website/.next/standalone",
    env: {
      PORT: 3000,
      NODE_ENV: "production"
    },
    instances: 1,
    exec_mode: "fork",
    autorestart: true,
    watch: false,
    max_memory_restart: "1G",
    error_file: "/var/log/velolabs/pm2-error.log",
    out_file: "/var/log/velolabs/pm2-out.log",
    log_date_format: "YYYY-MM-DD HH:mm:ss Z",
    merge_logs: true
  }]
}
EOF

# 确保日志目录存在
sudo mkdir -p /var/log/velolabs
sudo chown ubuntu:ubuntu /var/log/velolabs

# 获取当前运行进程的PID
CURRENT_PID=$(lsof -t -i:3000)

if [ ! -z "$CURRENT_PID" ]; then
    echo "停止当前进程 (PID: $CURRENT_PID)..."
    kill -9 $CURRENT_PID
    sleep 2
fi

# 使用PM2启动应用
echo "使用PM2启动应用..."
pm2 start ecosystem.config.js

# 保存PM2配置
pm2 save

# 配置PM2开机自启
pm2 startup

echo "✓ PM2配置完成"
echo ""
echo "PM2状态："
pm2 status
