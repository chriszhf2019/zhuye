# 腾讯云 CVM 部署完整指南

**版本**: 1.0  
**更新日期**: 2026-03-15  
**服务器 IP**: 118.25.141.173

---

## 📋 目录

- [部署前准备](#部署前准备)
- [连接到服务器](#连接到服务器)
- [安装基础环境](#安装基础环境)
- [配置 MySQL 数据库](#配置-mysql-数据库)
- [克隆项目代码](#克隆项目代码)
- [安装项目依赖](#安装项目依赖)
- [构建项目](#构建项目)
- [配置环境变量](#配置环境变量)
- [启动应用](#启动应用)
- [配置 Nginx](#配置-nginx)
- [配置 SSL 证书](#配置-ssl-证书)
- [部署后验证](#部署后验证)

---

## 🎯 部署前准备

### **必需信息**

- ✅ **服务器 IP**: 118.25.141.173
- ✅ **服务器用户**: root
- ✅ **服务器密码**: （从腾讯云控制台获取）
- ✅ **Clerk 生产密钥**: pk_live_...
- ✅ **Supabase 生产密钥**: （如果继续使用）

### **推荐工具**

- SSH 客户端：Terminal、PuTTY
- 文件传输：SCP、FileZilla
- 代码编辑：VS Code Remote SSH

---

## 🔌 连接到服务器

### **使用 SSH 连接**

```bash
# 使用提供的 IP 地址连接
ssh root@118.25.141.173

# 首次连接时会提示确认
# 输入 'yes' 确认连接
```

### **使用腾讯云 Web 终端**

1. **访问腾讯云控制台**
   - 进入：https://console.cloud.tencent.com/cvm
   - 选择您的 CVM 实例
   - 点击 "登录" 按钮

2. **使用 Web Shell**
   - 自动打开浏览器终端
   - 无需安装 SSH 客户端

---

## 📦 安装基础环境

### **第一步：更新系统**

```bash
# 更新软件包
sudo apt update && sudo apt upgrade -y
```

### **第二步：安装 Node.js**

```bash
# 安装 Node.js 18.x
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
sudo apt install -y nodejs

# 验证安装
node -v
# 应该显示：v18.x.x 或更高版本
```

### **第三步：安装 npm**

```bash
# 安装 npm
sudo apt install -y npm

# 验证安装
npm -v
# 应该显示：9.x 或更高版本
```

### **第四步：安装 MySQL/MariaDB**

```bash
# 安装 MariaDB（推荐）
sudo apt install -y mariadb-server mariadb-client

# 启动数据库服务
sudo systemctl start mariadb
sudo systemctl enable mariadb

# 验证服务状态
sudo systemctl status mariadb
```

---

## 🗄️ 配置 MySQL 数据库

### **第一步：导入数据库 Schema**

```bash
# 将 database/schema.sql 文件上传到服务器
# 或使用 scp 命令
scp database/schema.sql root@118.25.141.173:/root/

# 登录 MySQL 并导入
mysql -u root -p < database/schema.sql
```

### **第二步：验证数据库**

```bash
# 登录 MySQL
mysql -u root -p

# 检查数据库
SHOW DATABASES;
# 应该看到 velolabs

# 检查表
USE velolabs;
SHOW TABLES;
# 应该看到 8 个表

# 检查用户
SELECT * FROM users;
# 应该看到默认管理员用户

# 退出
EXIT;
```

### **第三步：配置远程访问**

```bash
# 允许远程访问（如果需要）
sudo ufw allow 3306/tcp

# 重新加载防火墙
sudo ufw reload
```

---

## 📥 克隆项目代码

### **第一步：克隆仓库**

```bash
# 进入项目目录
cd /var/www

# 克隆 GitHub 仓库
git clone https://github.com/chriszhf2019/zhuye.git

# 进入项目目录
cd zhuye
```

### **第二步：验证克隆**

```bash
# 检查文件
ls -la

# 应该看到项目文件
# package.json, src/, public/ 等
```

---

## 📦 安装项目依赖

### **安装生产依赖**

```bash
# 进入项目目录
cd /var/www/zhuye

# 安装依赖（生产模式）
npm install --production

# 如果遇到问题，清除缓存后重试
rm -rf node_modules package-lock.json
npm install --production
```

### **验证安装**

```bash
# 检查 node_modules
ls -la node_modules | head -10

# 应该看到所有依赖包
```

---

## 🔨 构建项目

### **构建生产版本**

```bash
# 进入项目目录
cd /var/www/zhuye

# 构建项目
npm run build

# 验证构建成功
ls -la .next/
# 应该看到构建产物
```

### **构建时间**

- **首次构建**: 5-10 分钟
- **后续构建**: 2-5 分钟
- **构建产物大小**: 约 50-100 MB

---

## ⚙️ 配置环境变量

### **创建 .env.production 文件**

```bash
# 进入项目目录
cd /var/www/zhuye

# 创建环境变量文件
nano .env.production
```

添加以下内容：

```env
# MySQL 数据库配置
DATABASE_URL=mysql://localhost:3306/velolabs
DATABASE_USER=velolabs_admin
DATABASE_PASSWORD=velolabs_secure_password_2024

# Node 环境
NODE_ENV=production

# 应用配置
NEXT_PUBLIC_APP_URL=https://velolabs.top

# Clerk 认证系统（生产环境）
NEXT_PUBLIC_CLERK_PUBLISHABLE_KEY=pk_live_YOUR_REAL_PUBLISHABLE_KEY
CLERK_SECRET_KEY=sk_live_YOUR_REAL_SECRET_KEY
NEXT_PUBLIC_CLERK_SIGN_IN_URL=/sign-in
NEXT_PUBLIC_CLERK_SIGN_UP_URL=/sign-up
NEXT_PUBLIC_CLERK_AFTER_SIGN_IN_URL=/admin
NEXT_PUBLIC_CLERK_AFTER_SIGN_UP_URL=/admin

# Supabase 数据库（如果继续使用）
NEXT_PUBLIC_SUPABASE_URL=https://your-real-project.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9_YOUR_REAL_ANON_KEY
```

**保存并退出**：
- 按 `Ctrl + O` 保存
- 按 `Ctrl + X` 退出
- 输入 `yes` 确认保存

---

## 🚀 启动应用

### **安装 PM2**

```bash
# 安装 PM2 进程管理器
sudo npm install -g pm2

# 验证安装
pm2 -v
# 应该显示：5.x.x 或更高版本
```

### **启动应用**

```bash
# 进入项目目录
cd /var/www/zhuye

# 启动应用
pm2 start npm --name "velolabs" -- start

# 设置开机自启
pm2 startup
pm2 save

# 查看运行状态
pm2 status

# 查看日志
pm2 logs velolabs
```

### **PM2 常用命令**

```bash
# 重启应用
pm2 restart velolabs

# 停止应用
pm2 stop velolabs

# 查看日志
pm2 logs velolabs

# 监控应用
pm2 monit
```

---

## 🌐 配置 Nginx

### **创建 Nginx 配置文件**

```bash
# 创建配置文件
sudo nano /etc/nginx/sites-available/velolabs.top
```

添加以下配置：

```nginx
server {
    listen 80;
    server_name velolabs.top www.velolabs.top;
    
    access_log /var/log/nginx/velolabs.access.log;
    error_log /var/log/nginx/velolabs.error.log;
    
    location /_next/static {
        alias /var/www/zhuye/.next/static;
        expires 365d;
        add_header Cache-Control "public, immutable";
    }
    
    location /_next/image {
        alias /var/www/zhuye/.next/image;
        expires 365d;
        add_header Cache-Control "public, immutable";
    }
    
    location / {
        proxy_pass http://localhost:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_cache_bypass $http_upgrade;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

### **启用配置**

```bash
# 创建符号链接
sudo ln -sf /etc/nginx/sites-available/velolabs.top /etc/nginx/sites-enabled/

# 测试配置
sudo nginx -t

# 重启 Nginx
sudo systemctl restart nginx

# 验证 Nginx 状态
sudo systemctl status nginx
```

---

## 🔒 配置 SSL 证书

### **使用 Let's Encrypt 免费证书**

```bash
# 安装 Certbot
sudo apt install -y certbot python3-certbot-nginx

# 获取证书
sudo certbot --nginx -d velolabs.top -d www.velolabs.top

# 自动续期
sudo certbot renew --dry-run
```

### **更新 Nginx 配置为 HTTPS**

```nginx
# HTTP 重定向到 HTTPS
server {
    listen 80;
    server_name velolabs.top www.velolabs.top;
    return 301 https://$server_name$request_uri;
}

# HTTPS 配置
server {
    listen 443 ssl http2;
    server_name velolabs.top www.velolabs.top;
    
    ssl_certificate /etc/letsencrypt/live/velolabs.top/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/velolabs.top/privkey.pem;
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers HIGH:!aNULL:!MD5;
    ssl_prefer_server_ciphers on;
    
    # 其他配置保持不变...
}
```

### **重新加载 Nginx**

```bash
# 重新加载 Nginx
sudo systemctl reload nginx

# 或重启 Nginx
sudo systemctl restart nginx
```

---

## ✅ 部署后验证

### **功能检查清单**

- [ ] 访问 http://velolabs.top 正常（应该重定向到 HTTPS）
- [ ] 访问 https://velolabs.top 正常
- [ ] 登录页面可访问
- [ ] 管理后台可访问
- [ ] Clerk 认证正常工作
- [ ] MySQL 数据库连接正常
- [ ] 所有静态资源加载正常
- [ ] API 响应正常
- [ ] HTTPS 访问正常
- [ ] SSL 证书有效

### **性能检查**

```bash
# 使用 Lighthouse 测试
npx lighthouse https://velolabs.top --view

# 或使用在线工具
# https://pagespeed.web.dev/
# https://www.webpagetest.org/
```

### **安全检查**

```bash
# SSL 证书检查
curl -I https://velolabs.top

# 安全头检查
curl -I https://velolabs.top | grep -E "X-Frame-Options|X-Content-Type-Options|Strict-Transport-Security"
```

---

## 🛠️ 故障排除

### **常见问题**

#### **1. 应用无法启动**

**问题**: PM2 无法启动应用

**解决方案**:
```bash
# 查看错误日志
pm2 logs velolabs --lines 100

# 检查端口占用
netstat -tlnp | grep :3000

# 重启应用
pm2 restart velolabs
```

#### **2. Nginx 502 错误**

**问题**: 网关错误

**解决方案**:
```bash
# 检查应用是否运行
pm2 status

# 检查端口占用
netstat -tlnp | grep :3000

# 重启 Nginx
sudo systemctl restart nginx

# 检查 Nginx 错误日志
sudo tail -f /var/log/nginx/velolabs.error.log
```

#### **3. 数据库连接失败**

**问题**: 无法连接 MySQL

**解决方案**:
```bash
# 检查 MySQL 服务状态
sudo systemctl status mariadb

# 检查 MySQL 端口
netstat -tlnp | grep :3306

# 测试数据库连接
mysql -u velolabs_admin -p'velolabs_secure_password_2024' velolabs

# 重启 MySQL
sudo systemctl restart mariadb
```

#### **4. 环境变量未生效**

**问题**: 应用无法读取环境变量

**解决方案**:
```bash
# 检查文件权限
ls -la .env.production

# PM2 加载环境变量
pm2 restart velolabs --update-env

# 或在代码中直接读取
# process.env.VARIABLE_NAME
```

---

## 📊 监控和维护

### **设置监控**

```bash
# 安装监控工具
npm install -g pm2-logrotate

# 配置日志轮转
pm2 install pm2-logrotate

# 设置告警
# 使用腾讯云监控服务
# https://console.cloud.tencent.com/monitor
```

### **定期备份**

```bash
# 备份数据库
mysqldump -u velolabs_admin -p'velolabs_secure_password_2024' velolabs > backup_$(date +%Y%m%d).sql

# 备份配置文件
cp .env.production .env.production.backup.$(date +%Y%m%d)

# 备份代码
git push origin main
```

### **更新维护**

```bash
# 检查依赖更新
npm outdated

# 更新依赖
npm update

# 安全审计
npm audit
npm audit fix
```

---

## 💡 最佳实践

### **1. 安全性**

- 🔒 使用强密码（至少 12 位）
- 🔒 定期更新系统和依赖
- 🔒 配置防火墙规则
- 🔒 启用 SSL/TLS
- 🔒 定期备份数据

### **2. 性能优化**

- ✅ 使用 PM2 管理进程
- ✅ 配置 Nginx 缓存
- ✅ 优化数据库查询
- ✅ 使用 CDN 加速静态资源
- ✅ 启用 Gzip 压缩

### **3. 可维护性**

- ✅ 使用环境变量管理配置
- ✅ 编写清晰的日志
- ✅ 设置监控和告警
- ✅ 定期备份重要数据
- ✅ 文档化部署流程

---

## 🎯 快速开始

### **使用自动部署脚本**

```bash
# 上传部署脚本到服务器
scp deploy-cvm.sh root@118.25.141.173:/root/

# 连接到服务器
ssh root@118.25.141.173

# 执行部署脚本
chmod +x deploy-cvm.sh
./deploy-cvm.sh
```

### **手动部署**

按照上述步骤手动执行每个步骤。

---

## 📞 支持资源

### **腾讯云文档**

- [CVM 文档](https://cloud.tencent.com/document/product/213)
- [MySQL 文档](https://cloud.tencent.com/document/product/236)
- [Nginx 文档](https://cloud.tencent.com/document/product/214)

### **技术支持**

- [腾讯云工单系统](https://console.cloud.tencent.com/workorder)
- [腾讯云技术论坛](https://cloud.tencent.com/developer)
- [腾讯云客服](https://cloud.tencent.com/about/contact)

---

## 📝 部署检查清单

### **部署前**

- [ ] 腾讯云 CVM 已购买
- [ ] 服务器 IP 已获取
- [ ] SSH 连接已测试
- [ ] Clerk 生产密钥已获取
- [ ] MySQL 数据库 Schema 已准备

### **部署中**

- [ ] Node.js 环境已安装
- [ ] MySQL 数据库已配置
- [ ] 项目代码已克隆
- [ ] 项目依赖已安装
- [ ] 项目已构建
- [ ] 环境变量已配置
- [ ] 应用已启动
- [ ] Nginx 已配置
- [ ] SSL 证书已安装

### **部署后**

- [ ] 网站可访问
- [ ] HTTPS 正常工作
- [ ] 认证功能正常
- [ ] 数据库连接正常
- [ ] 性能测试通过
- [ ] 安全检查通过
- [ ] 监控已设置
- [ ] 备份已配置

---

**文档版本**: 1.0  
**最后更新**: 2026-03-15  
**维护者**: VeloLabs Team
