#!/bin/bash

# 交互式部署脚本 - 分步执行，提示用户输入密码
# 用法: ./cvm-deploy-stepwise.sh <CVM_IP>

set -e

# 颜色定义
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# 检查参数
if [ -z "$1" ]; then
    echo -e "${RED}错误: 请提供 CVM IP 地址${NC}"
    echo "用法: $0 <CVM_IP_ADDRESS>"
    exit 1
fi

CVM_IP=$1
SERVER_USER="root"
SERVER_PORT=22
REMOTE_DIR="/var/www/velolabs-website"

echo "========================================="
echo "VeloLabs Website 交互式部署"
echo "========================================="
echo -e "${YELLOW}目标服务器: $SERVER_USER@$CVM_IP:$SERVER_PORT${NC}"
echo -e "${YELLOW}部署目录: $REMOTE_DIR${NC}"
echo ""
echo -e "${YELLOW}说明: 此脚本会提示您输入SSH密码${NC}"
echo ""

# 检查本地环境
echo -e "${YELLOW}步骤0: 检查本地环境...${NC}"
if ! command -v npm &> /dev/null; then
    echo -e "${RED}错误: 未找到 Node.js/npm${NC}"
    exit 1
fi
echo -e "${GREEN}✓ 本地环境检查完成${NC}"

# 本地构建
echo -e "\n${YELLOW}步骤1: 本地构建项目...${NC}"
npm run build || {
    echo -e "${RED}构建失败${NC}"
    exit 1
}
echo -e "${GREEN}✓ 构建完成${NC}"

# 打包文件
echo -e "\n${YELLOW}步骤2: 打包部署文件...${NC}"
TEMP_DIR=$(mktemp -d)
cp -r .next $TEMP_DIR/
cp -r public $TEMP_DIR/ 2>/dev/null || true
cp package.json $TEMP_DIR/
cp package-lock.json $TEMP_DIR/
rm -rf $TEMP_DIR/.next/cache
find $TEMP_DIR/.next -name "*.nft.json" -delete

# 创建部署包
tar -czf /tmp/velolabs-deploy.tar.gz -C $TEMP_DIR .
echo -e "${GREEN}✓ 打包完成${NC}"

# 创建服务器初始化脚本
echo -e "\n${YELLOW}步骤3: 创建服务器初始化脚本...${NC}"
cat > /tmp/server-init.sh << 'SERVERINIT'
#!/bin/bash
set -e

echo "开始初始化服务器环境..."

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
mkdir -p /var/www/velolabs-website
mkdir -p /var/log/velolabs

# 创建 PM2 配置
cat > /var/www/velolabs-website/ecosystem.config.js << 'EOF'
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
SERVERINIT

chmod +x /tmp/server-init.sh
echo -e "${GREEN}✓ 初始化脚本创建完成${NC}"

# 上传文件
echo -e "\n${YELLOW}步骤4: 上传文件到服务器...${NC}"
echo -e "${YELLOW}请输入SSH密码（会提示多次，请每次输入相同的密码）${NC}"
echo ""

# 上传初始化脚本
echo "上传初始化脚本..."
scp -P $SERVER_PORT -o StrictHostKeyChecking=no /tmp/server-init.sh $SERVER_USER@$CVM_IP:/tmp/

# 上传部署包
echo "上传应用文件..."
scp -P $SERVER_PORT -o StrictHostKeyChecking=no /tmp/velolabs-deploy.tar.gz $SERVER_USER@$CVM_IP:/tmp/

echo -e "${GREEN}✓ 文件上传完成${NC}"

# 在服务器上执行初始化
echo -e "\n${YELLOW}步骤5: 在服务器上初始化环境...${NC}"
echo -e "${YELLOW}请输入SSH密码...${NC}"
ssh -p $SERVER_PORT -o StrictHostKeyChecking=no $SERVER_USER@$CVM_IP "bash /tmp/server-init.sh"
echo -e "${GREEN}✓ 服务器环境初始化完成${NC}"

# 解压并安装依赖
echo -e "\n${YELLOW}步骤6: 解压文件并安装依赖...${NC}"
echo -e "${YELLOW}请输入SSH密码...${NC}"
ssh -p $SERVER_PORT -o StrictHostKeyChecking=no $SERVER_USER@$CVM_IP << ENDSSH
set -e

# 解压部署包
cd /var/www/velolabs-website
tar -xzf /tmp/velolabs-deploy.tar.gz
rm /tmp/velolabs-deploy.tar.gz

# 安装依赖
npm ci --production --silent

echo "✓ 文件解压和依赖安装完成"
ENDSSH
echo -e "${GREEN}✓ 文件解压和依赖安装完成${NC}"

# 启动应用
echo -e "\n${YELLOW}步骤7: 启动应用...${NC}"
echo -e "${YELLOW}请输入SSH密码...${NC}"
ssh -p $SERVER_PORT -o StrictHostKeyChecking=no $SERVER_USER@$CVM_IP << ENDSSH
set -e

# 重启 PM2
pm2 stop velolabs-website 2>/dev/null || true
pm2 delete velolabs-website 2>/dev/null || true
pm2 start /var/www/velolabs-website/ecosystem.config.js
pm2 save

echo "✓ 应用启动完成"
ENDSSH
echo -e "${GREEN}✓ 应用启动完成${NC}"

# 清理临时文件
rm -rf $TEMP_DIR /tmp/velolabs-deploy.tar.gz /tmp/server-init.sh

# 验证部署
echo -e "\n${YELLOW}步骤8: 验证部署...${NC}"
sleep 3
if curl -sf http://$CVM_IP/ > /dev/null; then
    echo -e "${GREEN}✓ 部署验证成功${NC}"
else
    echo -e "${YELLOW}⚠ 部署可能有问题，请检查：${NC}"
    echo "ssh root@$CVM_IP 'pm2 logs velolabs-website --lines 20'"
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
echo "  PM2 状态: ssh root@$CVM_IP 'pm2 status'"
echo "  PM2 日志: ssh root@$CVM_IP 'pm2 logs velolabs-website'"
echo "  Nginx 日志: ssh root@$CVM_IP 'tail -f /var/log/nginx/velolabs-error.log'"
echo ""
echo "下一步:"
echo "  1. 配置域名解析到 $CVM_IP"
echo "  2. 使用 certbot 配置 SSL:"
echo "     ssh root@$CVM_IP 'sudo certbot --nginx -d your-domain.com'"
echo ""
