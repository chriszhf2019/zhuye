#!/bin/bash

# VeloLabs Website 部署到 CVM 脚本
# 用于将本地构建的项目部署到腾讯云 CVM

set -e

# 颜色定义
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo "========================================="
echo "VeloLabs Website 部署脚本"
echo "========================================="

# 配置变量
SERVER_USER="root"
SERVER_IP=""  # 请填写您的CVM公网IP
SERVER_PORT=22
REMOTE_DIR="/var/www/velolabs-website"

# 检查必要参数
if [ -z "$SERVER_IP" ]; then
    echo -e "${RED}错误: 请先设置 SERVER_IP 变量${NC}"
    echo "编辑此文件，设置 SERVER_IP='您的CVM公网IP'"
    exit 1
fi

echo -e "${YELLOW}目标服务器: $SERVER_USER@$SERVER_IP:$SERVER_PORT${NC}"
echo -e "${YELLOW}部署目录: $REMOTE_DIR${NC}"
echo ""

# 步骤1: 本地构建
echo -e "${YELLOW}步骤1: 本地构建项目...${NC}"
npm run build
echo -e "${GREEN}构建完成${NC}"

# 步骤2: 打包上传文件
echo -e "\n${YELLOW}步骤2: 准备上传文件...${NC}"

# 创建临时打包目录
TEMP_DIR=$(mktemp -d)
echo "临时目录: $TEMP_DIR"

# 复制必要文件
cp -r .next $TEMP_DIR/
cp -r public $TEMP_DIR/
cp package.json $TEMP_DIR/
cp package-lock.json $TEMP_DIR/

# 排除不必要的文件
rm -rf $TEMP_DIR/.next/cache
rm -f $TEMP_DIR/.next/*.nft.json
rm -f $TEMP_DIR/.next/server/pages/_document.js.nft.json

echo -e "${GREEN}文件准备完成${NC}"

# 步骤3: 上传到服务器
echo -e "\n${YELLOW}步骤3: 上传文件到服务器...${NC}"
scp -P $SERVER_PORT -r $TEMP_DIR/* $SERVER_USER@$SERVER_IP:$REMOTE_DIR/

# 清理临时目录
rm -rf $TEMP_DIR
echo -e "${GREEN}文件上传完成${NC}"

# 步骤4: 在服务器上安装依赖并启动
echo -e "\n${YELLOW}步骤4: 在服务器上安装依赖并启动应用...${NC}"
ssh -p $SERVER_PORT $SERVER_USER@$SERVER_IP << 'ENDSSH'
cd /var/www/velolabs-website

# 安装生产依赖
npm ci --production

# 停止旧的PM2进程（如果存在）
pm2 stop velolabs-website 2>/dev/null || true
pm2 delete velolabs-website 2>/dev/null || true

# 启动新的PM2进程
pm2 start ecosystem.config.js

# 保存PM2配置
pm2 save

# 显示状态
pm2 status
pm2 logs velolabs-website --lines 20 --nostream
ENDSSH

echo -e "${GREEN}应用启动完成${NC}"

# 步骤5: 验证部署
echo -e "\n${YELLOW}步骤5: 验证部署...${NC}"
sleep 3
curl -I http://$SERVER_IP/

echo ""
echo "========================================="
echo -e "${GREEN}部署完成！${NC}"
echo "========================================="
echo ""
echo "访问地址: http://$SERVER_IP"
echo "PM2 状态: ssh $SERVER_USER@$SERVER_IP 'pm2 status'"
echo "PM2 日志: ssh $SERVER_USER@$SERVER_IP 'pm2 logs velolabs-website'"
echo ""
echo "下一步："
echo "1. 配置域名解析到 $SERVER_IP"
echo "2. 使用 certbot 配置 SSL 证书:"
echo "   sudo certbot --nginx -d your-domain.com"
echo ""
