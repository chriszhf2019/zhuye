#!/bin/bash

CVM_IP="118.25.141.173"
CVM_USER="ubuntu"
CVM_PASSWORD="Chris@1989"

echo "============================================================"
echo "Velolabs Website - 完整自动部署"
echo "============================================================"

# 步骤1: 创建部署包
echo ""
echo "步骤1: 创建部署包..."
cd /Users/haifangzhao/Documents/2025-app/zhuye0315
mkdir -p public
npm run build 2>&1 | tail -5
tar -czf velolabs-deploy.tar.gz .next public package.json package-lock.json next.config.ts next.config.optimized.ts 2>/dev/null
echo "✓ 部署包创建完成"

# 步骤2: 上传到服务器
echo ""
echo "步骤2: 上传部署包到服务器..."

expect << EOF
set timeout 300
spawn scp velolabs-deploy.tar.gz ${CVM_USER}@${CVM_IP}:/tmp/
expect {
    "password:" {
        send "${CVM_PASSWORD}\r"
    }
    "yes/no?" {
        send "yes\r"
        exp_continue
    }
    eof
}
EOF

echo "✓ 文件上传完成"

# 步骤3: 在服务器上执行完整部署
echo ""
echo "步骤3: 在服务器上执行部署..."

expect << EOF
set timeout 600
spawn ssh ${CVM_USER}@${CVM_IP}
expect {
    "password:" {
        send "${CVM_PASSWORD}\r"
    }
    "yes/no?" {
        send "yes\r"
        exp_continue
    }
}
expect {
    "*~*" {
        send "cd /var/www/velolabs-website\r"
        expect "*~*"
        send "echo '清理旧文件...'\r"
        expect "*~*"
        send "sudo rm -rf * 2>/dev/null || true\r"
        expect "*~*"
        send "echo '解压部署包...'\r"
        expect "*~*"
        send "sudo tar -xzf /tmp/velolabs-deploy.tar.gz\r"
        expect "*~*"
        send "echo '删除部署包...'\r"
        expect "*~*"
        send "sudo rm /tmp/velolabs-deploy.tar.gz\r"
        expect "*~*"
        send "echo '设置权限...'\r"
        expect "*~*"
        send "sudo chown -R ubuntu:ubuntu /var/www/velolabs-website\r"
        expect "*~*"
        send "echo '安装依赖...'\r"
        expect "*~*"
        send "npm install --production\r"
        expect "*~*"
        send "echo '创建PM2配置...'\r"
        expect "*~*"
        send "cat > ecosystem.config.js << 'PM2EOF'\r"
        send "module.exports = { apps: [{ name: \"velolabs-website\", script: \"node_modules/.bin/next\", args: \"start -p 3000\", cwd: \"/var/www/velolabs-website\", instances: 1, exec_mode: \"fork\", env: { NODE_ENV: \"production\", PORT: 3000 }, error_file: \"/var/log/velolabs/err.log\", out_file: \"/var/log/velolabs/out.log\", log_date_format: \"YYYY-MM-DD HH:mm:ss Z\", merge_logs: true, autorestart: true, max_memory_restart: \"1G\" }]}\r"
        send "PM2EOF\r"
        expect "*~*"
        send "echo '停止旧进程...'\r"
        expect "*~*"
        send "pm2 delete velolabs-website 2>/dev/null || true\r"
        expect "*~*"
        send "echo '启动应用...'\r"
        expect "*~*"
        send "pm2 start ecosystem.config.js\r"
        expect "*~*"
        send "echo '保存PM2配置...'\r"
        expect "*~*"
        send "pm2 save\r"
        expect "*~*"
        send "echo '设置开机自启...'\r"
        expect "*~*"
        send "pm2 startup\r"
        expect "*~*"
        send "echo '等待应用启动...'\r"
        expect "*~*"
        send "sleep 8\r"
        expect "*~*"
        send "echo '=== PM2状态 ==='\r"
        expect "*~*"
        send "pm2 status\r"
        expect "*~*"
        send "echo '=== 测试本地访问 ==='\r"
        expect "*~*"
        send "curl -s http://localhost:3000 | head -15\r"
        expect "*~*"
        send "exit\r"
    }
    eof
}
EOF

# 清理本地文件
rm -f velolabs-deploy.tar.gz

echo ""
echo "============================================================"
echo "✓ 部署完成！"
echo "============================================================"
echo "🌐 访问地址: http://${CVM_IP}"
echo "📊 PM2监控: ssh ${CVM_USER}@${CVM_IP} 'pm2 monit'"
echo "📝 应用日志: ssh ${CVM_USER}@${CVM_IP} 'pm2 logs velolabs-website'"
echo "============================================================"
