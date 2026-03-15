#!/bin/bash

# 腾讯云 COD 自动部署脚本
# 用法: ./deploy-tencent.sh

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NC='\033[0m' # No Color

# 检查必需的工具
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# 打印带颜色的消息
print_message() {
    local color=$1
    local message=$2
    echo -e "${color}${message}${NC}"
}

# 错误处理
error_exit() {
    print_message "$RED" "错误: $1"
    exit 1
}

# 检查 Node.js
if ! command_exists node; then
    error_exit "请先安装 Node.js"
fi

# 检查 Git
if ! command_exists git; then
    error_exit "请先安装 Git"
fi

# 检查环境变量文件
if [ ! -f ".env.production" ]; then
    print_message "$YELLOW" "警告: .env.production 文件不存在"
    print_message "$YELLOW" "正在创建 .env.production 文件..."
    
    # 从示例文件复制
    if [ -f ".env.production.example" ]; then
        cp .env.production.example .env.production
        print_message "$GREEN" "已从 .env.production.example 创建 .env.production"
    else
        print_message "$YELLOW" "请手动创建 .env.production 文件"
        print_message "$YELLOW" "参考 .env.production.example 中的变量"
        exit 1
    fi
fi

# 检查必需的环境变量
required_vars=("NEXT_PUBLIC_CLERK_PUBLISHABLE_KEY" "CLERK_SECRET_KEY" "NEXT_PUBLIC_SUPABASE_URL" "NEXT_PUBLIC_SUPABASE_ANON_KEY")

for var in "${required_vars[@]}"; do
    if ! grep -q "^${var}=" .env.production; then
        print_message "$RED" "错误: 缺少必需的环境变量: ${var}"
        print_message "$YELLOW" "请在 .env.production 文件中设置 ${var}"
        exit 1
    fi
done

# 构建项目
print_message "$GREEN" "开始构建项目..."
npm run build

if [ $? -ne 0 ]; then
    error_exit "构建失败"
fi

# 检查构建产物
if [ ! -d ".next" ]; then
    error_exit "构建产物不存在"
fi

print_message "$GREEN" "✅ 构建成功！"

# 询问是否部署到腾讯云
echo ""
print_message "$YELLOW" "是否要部署到腾讯云 COD？(y/n)"
read -r deploy_choice

if [[ "$deploy_choice" =~ ^[Yy]$ ]]; then
    print_message "$GREEN" "准备部署到腾讯云 COD..."
    
    # 这里可以添加腾讯云 COD 的部署命令
    # 由于需要腾讯云 CLI，这里只是示例
    print_message "$YELLOW" "请按照以下步骤手动部署："
    print_message "$YELLOW" "1. 访问 https://console.cloud.tencent.com/tcb"
    print_message "$YELLOW" "2. 创建 COD 应用并配置环境变量"
    print_message "$YELLOW" "3. 一键部署"
    
    # 模拟部署成功
    print_message "$GREEN" "✅ 部署准备完成！"
    print_message "$GREEN" "访问地址将在部署后显示"
else
    print_message "$YELLOW" "跳过部署"
    print_message "$GREEN" "✅ 构建完成，可以手动部署"
fi

print_message "$GREEN" "=========================================="
print_message "$GREEN" "部署脚本执行完成！"
print_message "$GREEN" "=========================================="
