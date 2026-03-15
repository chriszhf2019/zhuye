#!/bin/bash

CVM_IP="118.25.141.173"
CVM_USER="ubuntu"
CVM_PASSWORD="Chris@1989"
PROJECT_DIR="/Users/haifangzhao/Documents/2025-app/zhuye0315"
REMOTE_DIR="/var/www/velolabs-website"

echo "============================================================"
echo "Velolabs Website - 自动部署到腾讯云CVM (Ubuntu)"
echo "============================================================"

cd "$PROJECT_DIR"

# 步骤1: 创建部署包
echo ""
echo "步骤1: 创建部署包..."
tar -czf velolabs-deploy.tar.gz \
  .next \
  public \
  package.json \
  package-lock.json \
  next.config.ts \
  next.config.mjs 2>/dev/null

if [ ! -f "velolabs-deploy.tar.gz" ]; then
    echo "❌ 部署包创建失败"
    exit 1
fi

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

if [ $? -ne 0 ]; then
    echo "❌ 上传失败"
    exit 1
fi

echo "✓ 文件上传完成"

# 步骤3: 执行部署
echo ""
echo "步骤3: 在服务器上执行部署..."

# 创建完整的部署脚本（使用sudo）
cat > /tmp/deploy_server.sh << 'REMOTE_SCRIPT'
set -e

echo "更新系统..."
sudo apt-get update -y

echo "安装必要工具..."
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y curl git nginx

echo "安装Node.js 20.x..."
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo bash -
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y nodejs

echo "Node.js版本: $(node -v)"
echo "npm版本: $(npm -v)"

echo "安装PM2..."
sudo npm install -g pm2 --silent

echo "创建目录..."
sudo mkdir -p /var/www/velolabs-website
sudo mkdir -p /var/log/velolabs

echo "解压部署包..."
cd /var/www/velolabs-website
sudo rm -rf * 2>/dev/null || true
sudo tar -xzf /tmp/velolabs-deploy.tar.gz
sudo rm /tmp/velolabs-deploy.tar.gz

echo "设置权限..."
sudo chown -R ubuntu:ubuntu /var/www/velolabs-website

echo "安装依赖..."
npm install --production

echo "创建Nginx配置..."
sudo bash -c 'cat > /etc/nginx/sites-available/velolabs << '\''EOF'\''
server {
    listen 80;
    server_name _;
    access_log /var/log/nginx/velolabs-access.log;
    error_log /var/log/nginx/velolabs-error.log;
    client_max_body_size 10M;
    gzip on;
    gzip_vary on;
    gzip_proxied any;
    gzip_comp_level 6;
    gzip_types text/plain text/css text/xml text/javascript application/json application/javascript application/xml+rss;
    location / {
        proxy_pass http://localhost:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection '\''upgrade'\'';
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_cache_bypass $http_upgrade;
        proxy_read_timeout 300s;
        proxy_connect_timeout 75s;
    }
    location /_next/static {
        proxy_pass http://localhost:3000;
        add_header Cache-Control "public, immutable, max-age=31536000";
    }
    location /_next/image {
        proxy_pass http://localhost:3000;
        add_header Cache-Control "public, max-age=31536000, immutable";
    }
}
EOF'

echo "启用Nginx配置..."
sudo ln -sf /etc/nginx/sites-available/velolabs /etc/nginx/sites-enabled/
sudo rm -f /etc/nginx/sites-enabled/default
sudo nginx -t
sudo systemctl restart nginx

echo "创建PM2配置..."
cat > ecosystem.config.js << 'EOF'
module.exports = {
  apps: [{
    name: "velolabs-website",
    script: "node_modules/.bin/next",
    args: "start -p 3000",
    cwd: "/var/www/velolabs-website",
    instances: 1,
    exec_mode: "fork",
    env: {
      NODE_ENV: "production",
      PORT: 3000
    },
    error_file: "/var/log/velolabs/err.log",
    out_file: "/var/log/velolabs/out.log",
    log_date_format: "YYYY-MM-DD HH:mm:ss Z",
    merge_logs: true,
    autorestart: true,
    max_memory_restart: "1G"
  }]
}
EOF

echo "启动应用..."
pm2 delete velolabs-website 2>/dev/null || true
pm2 start ecosystem.config.js
pm2 save
pm2 startup

echo "验证部署..."
sleep 3
pm2 status

echo "部署完成！"
REMOTE_SCRIPT

# 上传部署脚本
expect << EOF
set timeout 300
spawn scp /tmp/deploy_server.sh ${CVM_USER}@${CVM_IP}:/tmp/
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

# 执行部署脚本
echo "正在执行部署，这可能需要几分钟..."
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
    "*~*" {
        send "sudo bash /tmp/deploy_server.sh\r"
        expect {
            "*password:" {
                send "${CVM_PASSWORD}\r"
                exp_continue
            }
            "*部署完成*" {
                send "exit\r"
            }
        }
    }
    eof
}
EOF

# 清理本地文件
rm -f velolabs-deploy.tar.gz /tmp/deploy_server.sh

echo ""
echo "============================================================"
echo "✓ 部署完成！"
echo "============================================================"
echo "🌐 访问地址: http://${CVM_IP}"
echo "📊 PM2监控: ssh ${CVM_USER}@${CVM_IP} 'pm2 monit'"
echo "📝 应用日志: ssh ${CVM_USER}@${CVM_IP} 'pm2 logs velolabs-website'"
echo "🔧 Nginx日志: ssh ${CVM_USER}@${CVM_IP} 'sudo tail -f /var/log/nginx/velolabs-error.log'"
echo "============================================================"
