#!/bin/bash

# 使用 SSH 密码的一键部署脚本
# 用法: ./cvm-deploy-with-password.sh <CVM_IP> <SSH_PASSWORD>

set -e

# 颜色定义
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# 检查参数
if [ -z "$1" ]; then
    echo -e "${RED}错误: 请提供 CVM IP 地址${NC}"
    echo "用法: $0 <CVM_IP_ADDRESS> <SSH_PASSWORD>"
    echo "示例: $0 123.45.67.89 your_password"
    exit 1
fi

CVM_IP=$1
SSH_PASSWORD=${2}
SERVER_USER="root"
SERVER_PORT=22
REMOTE_DIR="/var/www/velolabs-website"

if [ -z "$SSH_PASSWORD" ]; then
    echo -e "${YELLOW}请输入SSH密码:${NC}"
    read -s SSH_PASSWORD
    echo ""
fi

echo "========================================="
echo "VeloLabs Website 快速部署"
echo "========================================="
echo -e "${YELLOW}目标服务器: $SERVER_USER@$CVM_IP:$SERVER_PORT${NC}"
echo -e "${YELLOW}部署目录: $REMOTE_DIR${NC}"
echo ""

# 使用 SSH 密码的函数
SSH_CMD="sshpass -p '$SSH_PASSWORD' ssh -p $SERVER_PORT -o StrictHostKeyChecking=no $SERVER_USER@$CVM_IP"
SCP_CMD="sshpass -p '$SSH_PASSWORD' scp -P $SERVER_PORT -o StrictHostKeyChecking=no"

# 检查 sshpass 是否安装
if ! command -v sshpass &> /dev/null; then
    echo -e "${YELLOW}正在安装 sshpass...${NC}"
    if [[ "$OSTYPE" == "darwin"* ]]; then
        brew install hudochenkov/sshpass/sshpass
    else
        sudo apt-get install -y sshpass || sudo yum install -y sshpass
    fi
fi

# 测试连接
echo -e "${YELLOW}测试服务器连接...${NC}"
eval $SSH_CMD "echo '连接成功'" || {
    echo -e "${RED}无法连接到服务器，请检查：${NC}"
    echo "1. CVM IP 地址是否正确"
    echo "2. SSH 密码是否正确"
    echo "3. SSH 端口是否开放"
    exit 1
}

# 检查本地环境
echo -e "${YELLOW}检查本地环境...${NC}"
if ! command -v npm &> /dev/null; then
    echo -e "${RED}错误: 未找到 Node.js/npm${NC}"
    exit 1
fi

# 本地构建
echo -e "\n${YELLOW}步骤1: 本地构建项目...${NC}"
npm run build || {
    echo -e "${RED}构建失败${NC}"
    exit 1
}
echo -e "${GREEN}✓ 构建完成${NC}"

# 在服务器上初始化环境
echo -e "\n${YELLOW}步骤2: 初始化服务器环境...${NC}"
eval $SSH_CMD << 'ENDSSH'
set -e

# 更新系统
if command -v apt-get &> /dev/null; then
    apt-get update -qq
    DEBIAN_FRONTEND=noninteractive apt-get install -y -qq nodejs npm nginx
elif command -v yum &> /dev/null; then
    yum install -y -q nodejs npm nginx
fi

# 安装 PM2
npm install -g pm2 --silent

# 创建应用目录
mkdir -p $REMOTE_DIR
mkdir -p /var/log/velolabs

# 创建 PM2 配置
cat > $REMOTE_DIR/ecosystem.config.js << 'EOF'
module.exports = {
  apps: [{
    name: 'velolabs-website',
    script: 'npm',
    args: 'start',
    cwd: '/var/www/velolabs-website',
    instances: 1,
    autorestart: true,
    watch: false,
    max_memory_restart: '1G',
    env: {
      NODE_ENV: 'production',
      PORT: 3000
    },
    error_file: '/var/log/velolabs/err.log',
    out_file: '/var/log/velolabs/out.log',
    log_date_format: 'YYYY-MM-DD HH:mm:ss Z'
  }]
};
EOF

# 配置 Nginx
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
    gzip_types text/plain text/css text/xml text/javascript 
               application/json application/javascript application/xml+rss;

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

ln -sf /etc/nginx/sites-available/velolabs /etc/nginx/sites-enabled/
rm -f /etc/nginx/sites-enabled/default
nginx -t && systemctl restart nginx

echo "✓ 服务器环境初始化完成"
ENDSSH
echo -e "${GREEN}✓ 服务器环境初始化完成${NC}"

# 上传文件
echo -e "\n${YELLOW}步骤3: 上传文件到服务器...${NC}"
TEMP_DIR=$(mktemp -d)

# 复制必要文件
cp -r .next $TEMP_DIR/
cp -r public $TEMP_DIR/ 2>/dev/null || true
cp package.json $TEMP_DIR/
cp package-lock.json $TEMP_DIR/

# 清理缓存
rm -rf $TEMP_DIR/.next/cache
find $TEMP_DIR/.next -name "*.nft.json" -delete

# 上传
tar -czf /tmp/velolabs-deploy.tar.gz -C $TEMP_DIR .
eval $SCP_CMD /tmp/velolabs-deploy.tar.gz $SERVER_USER@$CVM_IP:/tmp/
eval $SSH_CMD "tar -xzf /tmp/velolabs-deploy.tar.gz -C $REMOTE_DIR && rm /tmp/velolabs-deploy.tar.gz"

# 清理
rm -rf $TEMP_DIR /tmp/velolabs-deploy.tar.gz
echo -e "${GREEN}✓ 文件上传完成${NC}"

# 安装依赖并启动
echo -e "\n${YELLOW}步骤4: 安装依赖并启动应用...${NC}"
eval $SSH_CMD << ENDSSH
set -e
cd $REMOTE_DIR

# 安装依赖
npm ci --production --silent

# 重启 PM2
pm2 stop velolabs-website 2>/dev/null || true
pm2 delete velolabs-website 2>/dev/null || true
pm2 start ecosystem.config.js
pm2 save

echo "✓ 应用启动完成"
ENDSSH
echo -e "${GREEN}✓ 应用启动完成${NC}"

# 验证部署
echo -e "\n${YELLOW}步骤5: 验证部署...${NC}"
sleep 3
if curl -sf http://$CVM_IP/ > /dev/null; then
    echo -e "${GREEN}✓ 部署验证成功${NC}"
else
    echo -e "${YELLOW}⚠ 部署可能有问题，请检查：${NC}"
    echo "检查 PM2 日志查看详细信息"
fi

# 完成
echo ""
echo "========================================="
echo -e "${GREEN}部署完成！${NC}"
echo "========================================="
echo ""
echo "访问地址: ${GREEN}http://$CVM_IP${NC}"
echo ""
echo "常用命令:"
echo "  PM2 状态: sshpass -p 'YOUR_PASSWORD' ssh root@$CVM_IP 'pm2 status'"
echo "  PM2 日志: sshpass -p 'YOUR_PASSWORD' ssh root@$CVM_IP 'pm2 logs velolabs-website'"
echo "  Nginx 日志: sshpass -p 'YOUR_PASSWORD' ssh root@$CVM_IP 'tail -f /var/log/nginx/velolabs-error.log'"
echo ""
echo "下一步:"
echo "  1. 配置域名解析到 $CVM_IP"
echo "  2. 使用 certbot 配置 SSL"
echo ""
