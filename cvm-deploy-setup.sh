#!/bin/bash

# VeloLabs Website CVM 部署脚本
# 适用于腾讯云 CVM (Ubuntu/CentOS)

set -e

echo "========================================="
echo "VeloLabs Website CVM 部署脚本"
echo "========================================="

# 颜色定义
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# 检查是否为root用户
if [ "$EUID" -ne 0 ]; then 
    echo -e "${RED}请使用root用户或sudo运行此脚本${NC}"
    exit 1
fi

# 系统检测
if [ -f /etc/os-release ]; then
    . /etc/os-release
    OS=$ID
    VERSION=$VERSION_ID
else
    echo -e "${RED}无法检测操作系统版本${NC}"
    exit 1
fi

echo -e "${GREEN}检测到系统: $OS $VERSION${NC}"

# 更新系统软件包
echo -e "\n${YELLOW}正在更新系统软件包...${NC}"
if [ "$OS" = "ubuntu" ] || [ "$OS" = "debian" ]; then
    apt update && apt upgrade -y
elif [ "$OS" = "centos" ] || [ "$OS" = "rhel" ]; then
    yum update -y
fi

# 安装必要工具
echo -e "\n${YELLOW}正在安装必要工具...${NC}"
if [ "$OS" = "ubuntu" ] || [ "$OS" = "debian" ]; then
    apt install -y curl wget git nginx supervisor certbot python3-certbot-nginx
elif [ "$OS" = "centos" ] || [ "$OS" = "rhel" ]; then
    yum install -y curl wget git nginx supervisor
fi

# 安装 Node.js 20.x
echo -e "\n${YELLOW}正在安装 Node.js 20.x...${NC}"
if command -v node &> /dev/null; then
    echo -e "${GREEN}Node.js 已安装: $(node -v)${NC}"
else
    curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
    if [ "$OS" = "ubuntu" ] || [ "$OS" = "debian" ]; then
        apt install -y nodejs
    elif [ "$OS" = "centos" ] || [ "$OS" = "rhel" ]; then
        yum install -y nodejs
    fi
    echo -e "${GREEN}Node.js 安装完成: $(node -v)${NC}"
fi

# 安装 PM2
echo -e "\n${YELLOW}正在安装 PM2...${NC}"
npm install -g pm2
echo -e "${GREEN}PM2 安装完成${NC}"

# 安装 Docker（可选）
echo -e "\n${YELLOW}是否安装 Docker? (y/n)"
read -r install_docker
if [ "$install_docker" = "y" ] || [ "$install_docker" = "Y" ]; then
    curl -fsSL https://get.docker.com | sh
    systemctl start docker
    systemctl enable docker
    echo -e "${GREEN}Docker 安装完成${NC}"
fi

# 创建应用目录
echo -e "\n${YELLOW}正在创建应用目录...${NC}"
APP_DIR="/var/www/velolabs-website"
mkdir -p $APP_DIR
mkdir -p /var/log/velolabs
mkdir -p /var/www/velolabs-website/.next

# 设置权限
chown -R $SUDO_USER:$SUDO_USER $APP_DIR
chown -R $SUDO_USER:$SUDO_USER /var/log/velolabs

echo -e "${GREEN}应用目录创建完成: $APP_DIR${NC}"

# 配置 Nginx
echo -e "\n${YELLOW}正在配置 Nginx...${NC}"
cat > /etc/nginx/sites-available/velolabs << 'EOF'
server {
    listen 80;
    server_name _;

    # 日志
    access_log /var/log/nginx/velolabs-access.log;
    error_log /var/log/nginx/velolabs-error.log;

    # 请求体大小限制
    client_max_body_size 10M;

    # Gzip 压缩
    gzip on;
    gzip_vary on;
    gzip_proxied any;
    gzip_comp_level 6;
    gzip_types text/plain text/css text/xml text/javascript 
               application/json application/javascript application/xml+rss 
               application/rss+xml font/truetype font/opentype 
               application/vnd.ms-fontobject image/svg+xml;

    # Next.js 应用代理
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

    # 静态资源缓存
    location /_next/static {
        proxy_pass http://localhost:3000;
        proxy_cache_valid 200 60m;
        add_header Cache-Control "public, immutable, max-age=31536000";
    }
    
    # 图片缓存
    location /_next/image {
        proxy_pass http://localhost:3000;
        proxy_cache_valid 200 30d;
        add_header Cache-Control "public, max-age=31536000, immutable";
    }
}
EOF

# 创建符号链接
ln -sf /etc/nginx/sites-available/velolabs /etc/nginx/sites-enabled/
rm -f /etc/nginx/sites-enabled/default

# 测试 Nginx 配置
nginx -t
if [ $? -eq 0 ]; then
    systemctl restart nginx
    systemctl enable nginx
    echo -e "${GREEN}Nginx 配置完成${NC}"
else
    echo -e "${RED}Nginx 配置错误，请检查配置文件${NC}"
    exit 1
fi

# 配置防火墙
echo -e "\n${YELLOW}正在配置防火墙...${NC}"
if command -v ufw &> /dev/null; then
    ufw allow 22/tcp
    ufw allow 80/tcp
    ufw allow 443/tcp
    ufw --force enable
    echo -e "${GREEN}UFW 防火墙配置完成${NC}"
elif command -v firewall-cmd &> /dev/null; then
    firewall-cmd --permanent --add-service=http
    firewall-cmd --permanent --add-service=https
    firewall-cmd --permanent --add-service=ssh
    firewall-cmd --reload
    echo -e "${GREEN}Firewalld 防火墙配置完成${NC}"
fi

# 创建 PM2 配置文件
echo -e "\n${YELLOW}正在创建 PM2 配置...${NC}"
cat > $APP_DIR/ecosystem.config.js << 'EOF'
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

echo -e "${GREEN}PM2 配置完成${NC}"

# 完成
echo -e "\n========================================="
echo -e "${GREEN}部署环境准备完成！${NC}"
echo -e "========================================="
echo ""
echo "接下来的步骤："
echo "1. 将项目代码上传到服务器"
echo "2. 在服务器上运行部署命令"
echo "3. 配置域名和SSL证书"
echo ""
echo "应用目录: $APP_DIR"
echo "日志目录: /var/log/velolabs"
echo ""
