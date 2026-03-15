# 腾讯云 CVM 部署总结

## 📦 已创建的部署文件

### 1. 部署脚本
- ✅ `cvm-deploy-fast.sh` - 一键快速部署脚本（推荐新手）
- ✅ `cvm-deploy-setup.sh` - 服务器环境初始化脚本
- ✅ `cvm-deploy.sh` - 自动化部署脚本（生产环境推荐）

### 2. 容器化配置
- ✅ `Dockerfile` - Docker 容器化配置
- ✅ `.dockerignore` - Docker 忽略文件配置

### 3. 文档
- ✅ `CVM_DEPLOYMENT_GUIDE.md` - 完整部署指南
- ✅ `CVM_QUICK_START.md` - 快速开始指南

---

## 🚀 推荐部署流程

### 场景1：首次部署（最快）

```bash
# 使用一键快速部署脚本
chmod +x cvm-deploy-fast.sh
./cvm-deploy-fast.sh <您的CVM_IP地址>
```

### 场景2：生产环境部署（推荐）

```bash
# 步骤1：首次在服务器上初始化环境
scp cvm-deploy-setup.sh root@YOUR_CVM_IP:/root/
ssh root@YOUR_CVM_IP 'chmod +x /root/cvm-deploy-setup.sh && sudo /root/cvm-deploy-setup.sh'

# 步骤2：配置并执行部署脚本
vim cvm-deploy.sh  # 设置 SERVER_IP
chmod +x cvm-deploy.sh
./cvm-deploy.sh
```

### 场景3：容器化部署（高级）

```bash
# 构建镜像
docker build -t velolabs-website:latest .

# 运行容器
docker run -d \
  --name velolabs-website \
  -p 3000:3000 \
  --restart unless-stopped \
  velolabs-website:latest
```

---

## 📋 项目当前状态

### 已完成
- ✅ Next.js 15 项目构建配置
- ✅ Supabase 数据库集成
- ✅ Clerk 认证系统
- ✅ 管理后台功能
- ✅ 响应式 UI 设计
- ✅ 部署脚本准备完成

### 待配置
- ⏳ 配置 CVM IP 地址到部署脚本
- ⏳ 执行部署脚本
- ⏳ 配置域名解析
- ⏳ 配置 SSL 证书

---

## 🔑 关键信息

### Supabase 配置
- URL: https://qsryjfngfgluzfsccggo.supabase.co
- Anon Key: `eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InFzcnlqZm5nZmdsdXpmc2NjZ2dvIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzMxODAyNTYsImV4cCI6MjA4ODc1NjI1Nn0.BXXG_ddmdqNQj1mvSSfNnGeT32iX9O_YDELZFQpKGMg`

### 环境变量
```bash
NODE_ENV=production
NEXT_PUBLIC_SUPABASE_URL=https://qsryjfngfgluzfsccggo.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InFzcnlqZm5nZmdsdXpmc2NjZ2dvIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzMxODAyNTYsImV4cCI6MjA4ODc1NjI1Nn0.BXXG_ddmdqNQj1mvSSfNnGeT32iX9O_YDELZFQpKGMg
```

---

## 📊 架构说明

### 当前架构
```
用户浏览器
    ↓
Nginx (80/443)
    ↓
Next.js 应用 (3000端口)
    ↓
Supabase 数据库
```

### 技术栈
- 前端: Next.js 15 + React 19 + Tailwind CSS
- 后端: Next.js API Routes + Node.js
- 数据库: Supabase (PostgreSQL)
- 认证: Clerk
- 部署: PM2 + Nginx
- 容器化: Docker (可选)

---

## 💡 快速命令参考

### 本地命令
```bash
# 构建
npm run build

# 启动
npm start

# 开发
npm run dev
```

### 服务器命令
```bash
# 查看应用状态
pm2 status

# 查看日志
pm2 logs velolabs-website

# 重启应用
pm2 restart velolabs-website

# 查看 Nginx 状态
systemctl status nginx

# 重启 Nginx
systemctl restart nginx
```

---

## 🎯 下一步行动

1. **准备 CVM**
   - 购买腾讯云 CVM（推荐 2核4GB）
   - 配置安全组（开放 80、443、22 端口）
   - 获取 CVM 公网 IP

2. **执行部署**
   - 选择部署方式（推荐使用快速部署脚本）
   - 执行部署命令
   - 验证部署结果

3. **配置域名**
   - 在腾讯云 DNS 控制台添加解析
   - 将域名 A 记录指向 CVM IP

4. **配置 SSL**
   - 使用 certbot 安装免费 SSL 证书
   - 配置自动续期

5. **监控和维护**
   - 设置 PM2 监控
   - 配置日志监控
   - 定期备份数据

---

## 📚 文档索引

| 文档 | 用途 |
|------|------|
| [CVM_QUICK_START.md](CVM_QUICK_START.md) | 快速开始指南（新手必读）|
| [CVM_DEPLOYMENT_GUIDE.md](CVM_DEPLOYMENT_GUIDE.md) | 完整部署指南（详细参考）|
| [DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md) | 原部署指南（包含其他平台）|
| [README.md](README.md) | 项目说明文档 |

---

## ⚡ 快速开始（3步部署）

```bash
# 1. 构建项目
npm run build

# 2. 执行快速部署（替换为您的CVM IP）
./cvm-deploy-fast.sh YOUR_CVM_IP

# 3. 访问网站
http://YOUR_CVM_IP
```

---

**准备就绪！** 选择合适的部署方式开始吧 🚀
