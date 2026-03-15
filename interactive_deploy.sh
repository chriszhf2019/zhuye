#!/bin/bash

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

CVM_IP="118.25.141.173"
CVM_USER="root"
PROJECT_DIR="/Users/haifangzhao/Documents/2025-app/zhuye0315"
REMOTE_DIR="/var/www/velolabs-website"

echo "============================================================"
echo "Velolabs Website - 交互式部署到腾讯云CVM (Ubuntu)"
echo "============================================================"

# 步骤1: 创建部署包
echo ""
echo "步骤1: 创建部署包..."
cd "$PROJECT_DIR"
tar -czf velolabs-deploy.tar.gz \
  .next \
  public \
  package.json \
  package-lock.json \
  next.config.ts \
  next.config.mjs 2>/dev/null

if [ ! -f "velolabs-deploy.tar.gz" ]; then
    echo -e "${RED}❌ 部署包创建失败${NC}"
    exit 1
fi

echo -e "${GREEN}✓ 部署包创建完成${NC}"

# 步骤2: 上传到服务器
echo ""
echo "步骤2: 上传部署包到服务器..."
scp velolabs-deploy.tar.gz ${CVM_USER}@${CVM_IP}:/tmp/

if [ $? -ne 0 ]; then
    echo -e "${RED}❌ 上传失败${NC}"
    exit 1
fi

echo -e "${GREEN}✓ 文件上传完成${NC}"

# 步骤3: 在服务器上执行部署
echo ""
echo "步骤3: 在服务器上执行部署..."
echo -e "${YELLOW}需要SSH密码认证，请在提示时输入密码...${NC}"

ssh ${CVM_USER}@${CVM_IP} << 'REMOTE_SCRIPT'
set -e

echo "更新系统..."
apt-get update -y

echo "安装必要工具..."
DEBIAN_FRONTEND=noninteractive apt-get install -y curl git nginx

echo "安装Node.js 20.x..."
curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
DEBIAN_FRONTEND=noninteractive apt-get install -y nodejs

echo "Node.js版本: $(node -v)"
echo "npm版本: $(npm -v)"

echo "安装PM2..."
npm install -g pm2 --silent

echo "创建目录..."
mkdir -p /var/www/velolabs-website
mkdir -p /var/log/velolabs

echo "解压部署包..."
cd /var/www/velolabs-website
rm -rf * 2>/dev/null || true
tar -xzf /tmp/velolabs-deploy.tar.gz
rm /tmp/velolabs-deploy.tar.gz

echo "安装依赖..."
npm install --production

echo "创建Nginx配置..."
cat > /etc/nginx/sites-available/velolabs << 'EOF'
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
        proxy_set_header Connection 'upgrade';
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
EOF

echo "启用Nginx配置..."
ln -sf /etc/nginx/sites-available/velolabs /etc/nginx/sites-enabled/
rm -f /etc/nginx/sites-enabled/default
nginx -t
systemctl restart nginx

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

if [ $? -ne 0 ]; then
    echo -e "${RED}❌ 部署失败${NC}"
    exit 1
fi

# 清理本地文件
rm velolabs-deploy.tar.gz

echo ""
echo "============================================================"
echo -e "${GREEN}✓ 部署完成！${NC}"
echo "============================================================"
echo "🌐 访问地址: http://${CVM_IP}"
echo "📊 PM2监控: ssh ${CVM_USER}@${CVM_IP} 'pm2 monit'"
echo "📝 应用日志: ssh ${CVM_USER}@${CVM_IP} 'pm2 logs velolabs-website'"
echo "🔧 Nginx日志: ssh ${CVM_USER}@${CVM_IP} 'tail -f /var/log/nginx/velolabs-error.log'"
echo "============================================================"
