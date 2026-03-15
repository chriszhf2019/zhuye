# 腾讯云 CVM 部署指南

本文档提供将 VeloLabs 网站部署到腾讯云 CVM（云服务器）的完整指南。

## 目录

- [准备工作](#准备工作)
- [方案一：自动化部署（推荐）](#方案一自动化部署推荐)
- [方案二：手动部署](#方案二手动部署)
- [SSL证书配置](#ssl证书配置)
- [域名绑定](#域名绑定)
- [监控和维护](#监控和维护)
- [故障排除](#故障排除)

---

## 准备工作

### 1. 购买腾讯云 CVM

访问 https://cloud.tencent.com/product/cvm 购买 CVM 实例。

**推荐配置**：
- CPU: 2核
- 内存: 4GB
- 带宽: 3Mbps及以上
- 操作系统: Ubuntu 22.04 LTS 或 CentOS 7.9
- 系统盘: 40GB SSD云硬盘

### 2. 配置安全组

登录腾讯云控制台，配置安全组规则：

- 允许 TCP 22 (SSH): 0.0.0.0/0 或指定IP
- 允许 TCP 80 (HTTP): 0.0.0.0/0
- 允许 TCP 443 (HTTPS): 0.0.0.0/0

### 3. 连接到 CVM

使用 SSH 连接到您的 CVM：

```bash
ssh root@YOUR_CVM_PUBLIC_IP
```

---

## 方案一：自动化部署（推荐）

### 步骤 1: 在 CVM 上初始化环境

连接到 CVM 后，运行初始化脚本：

```bash
# 下载并运行初始化脚本
wget https://raw.githubusercontent.com/your-repo/velolabs-website/main/cvm-deploy-setup.sh
chmod +x cvm-deploy-setup.sh
sudo ./cvm-deploy-setup.sh
```

或者在本地执行：

```bash
scp cvm-deploy-setup.sh root@YOUR_CVM_IP:/root/
ssh root@YOUR_CVM_IP 'chmod +x /root/cvm-deploy-setup.sh && sudo /root/cvm-deploy-setup.sh'
```

### 步骤 2: 配置部署脚本

编辑 `cvm-deploy.sh` 文件，设置您的 CVM IP 地址：

```bash
# 编辑文件
vim cvm-deploy.sh

# 设置变量
SERVER_IP="YOUR_CVM_PUBLIC_IP"
```

### 步骤 3: 运行部署脚本

在本地执行部署脚本：

```bash
chmod +x cvm-deploy.sh
./cvm-deploy.sh
```

部署脚本会自动完成以下操作：
1. 本地构建 Next.js 项目
2. 打包上传到 CVM
3. 在 CVM 上安装依赖
4. 使用 PM2 启动应用
5. 验证部署状态

---

## 方案二：手动部署

### 步骤 1: 本地构建

```bash
# 安装依赖
npm install

# 构建生产版本
npm run build
```

### 步骤 2: 上传文件到 CVM

```bash
# 创建应用目录
ssh root@YOUR_CVM_IP "mkdir -p /var/www/velolabs-website"

# 上传文件
scp -r .next root@YOUR_CVM_IP:/var/www/velolabs-website/
scp -r public root@YOUR_CVM_IP:/var/www/velolabs-website/
scp package.json root@YOUR_CVM_IP:/var/www/velolabs-website/
scp package-lock.json root@YOUR_CVM_IP:/var/www/velolabs-website/
```

### 步骤 3: 在 CVM 上安装依赖

```bash
ssh root@YOUR_CVM_IP

# 切换到应用目录
cd /var/www/velolabs-website

# 安装生产依赖
npm ci --production

# 创建日志目录
mkdir -p /var/log/velolabs
```

### 步骤 4: 配置 PM2

创建 PM2 配置文件：

```bash
vim /var/www/velolabs-website/ecosystem.config.js
```

内容如下：

```javascript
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
```

### 步骤 5: 启动应用

```bash
# 启动 PM2
pm2 start ecosystem.config.js

# 保存 PM2 配置
pm2 save

# 设置开机自启
pm2 startup
```

### 步骤 6: 配置 Nginx

```bash
# 创建 Nginx 配置文件
vim /etc/nginx/sites-available/velolabs
```

配置内容：

```nginx
server {
    listen 80;
    server_name your-domain.com;  # 修改为您的域名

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
```

启用配置：

```bash
# 创建符号链接
ln -s /etc/nginx/sites-available/velolabs /etc/nginx/sites-enabled/

# 测试配置
nginx -t

# 重启 Nginx
systemctl restart nginx
systemctl enable nginx
```

---

## SSL证书配置

### 使用 Let's Encrypt 免费证书

```bash
# 安装 Certbot
apt install -y certbot python3-certbot-nginx

# 配置 SSL（替换为您的域名）
certbot --nginx -d your-domain.com -d www.your-domain.com

# 测试自动续期
certbot renew --dry-run
```

Certbot 会自动配置 Nginx 并设置自动续期。

### 验证 SSL 配置

访问 https://your-domain.com，查看是否显示安全锁。

---

## 域名绑定

### 在腾讯云 DNS 服务配置域名

1. 登录 https://console.cloud.tencent.com/cns
2. 添加域名或选择已有域名
3. 添加 A 记录：
   - 主机记录: `@` 或 `www`
   - 记录类型: `A`
   - 记录值: 您的 CVM 公网 IP
   - TTL: 600

### 等待 DNS 生效

DNS 生效通常需要 5-10 分钟，最长 48 小时。

---

## 监控和维护

### PM2 常用命令

```bash
# 查看应用状态
pm2 status

# 查看日志
pm2 logs velolabs-website

# 查看实时日志
pm2 logs velolabs-website --lines 100

# 重启应用
pm2 restart velolabs-website

# 停止应用
pm2 stop velolabs-website

# 查看详细信息
pm2 show velolabs-website
```

### 系统监控

```bash
# 查看 CPU 和内存使用
top
htop

# 查看磁盘使用
df -h

# 查看 Nginx 日志
tail -f /var/log/nginx/velolabs-access.log
tail -f /var/log/nginx/velolabs-error.log
```

### 定期更新

```bash
# 更新系统（Ubuntu）
apt update && apt upgrade -y

# 更新应用代码（需要重新部署）
# 1. 拉取最新代码
# 2. 运行部署脚本
```

---

## 故障排除

### 应用无法启动

```bash
# 检查 PM2 日志
pm2 logs velolabs-website --lines 100

# 检查端口占用
netstat -tulpn | grep :3000

# 手动启动测试
cd /var/www/velolabs-website
npm start
```

### Nginx 502 Bad Gateway

```bash
# 检查 Next.js 应用是否运行
pm2 status

# 检查 Nginx 配置
nginx -t

# 检查 Nginx 日志
tail -f /var/log/nginx/error.log
```

### 无法访问网站

```bash
# 检查防火墙
ufw status

# 检查安全组（在腾讯云控制台）
# 确保端口 80 和 443 已开放

# 检查服务状态
systemctl status nginx
pm2 status
```

### 内存不足

```bash
# 增加交换空间
dd if=/dev/zero of=/swapfile bs=1G count=2
chmod 600 /swapfile
mkswap /swapfile
swapon /swapfile
echo '/swapfile none swap sw 0 0' >> /etc/fstab
```

---

## 性能优化建议

### 1. 启用 Nginx 缓存

```nginx
proxy_cache_path /var/cache/nginx levels=1:2 keys_zone=velolabs_cache:10m inactive=60m use_temp_path=off;

server {
    # ... 其他配置

    # 应用缓存
    proxy_cache velolabs_cache;
    proxy_cache_use_stale error timeout updating http_500 http_502 http_503 http_504;
    proxy_cache_background_update on;
}
```

### 2. 配置 PM2 集群模式

```javascript
module.exports = {
  apps: [{
    name: 'velolabs-website',
    instances: 'max',  // 使用所有 CPU 核心
    exec_mode: 'cluster',
    // ... 其他配置
  }]
};
```

### 3. 启用 HTTP/2

```nginx
server {
    listen 443 ssl http2;
    server_name your-domain.com;
    # ... SSL 配置
}
```

---

## 备份策略

### 数据备份

```bash
# 创建备份脚本
vim /root/backup.sh

#!/bin/bash
BACKUP_DIR="/var/backups/velolabs"
DATE=$(date +%Y%m%d_%H%M%S)

mkdir -p $BACKUP_DIR

# 备份应用文件
tar -czf $BACKUP_DIR/velolabs_$DATE.tar.gz /var/www/velolabs-website

# 备份 PM2 配置
pm2 save
cp ~/.pm2/dump.pm2 $BACKUP_DIR/

# 删除30天前的备份
find $BACKUP_DIR -name "*.tar.gz" -mtime +30 -delete

echo "Backup completed: $BACKUP_DIR/velolabs_$DATE.tar.gz"
```

设置定时备份：

```bash
chmod +x /root/backup.sh

# 添加到 crontab（每天凌晨2点备份）
crontab -e
0 2 * * * /root/backup.sh >> /var/log/backup.log 2>&1
```

---

## 安全建议

1. **定期更新系统**
   ```bash
   apt update && apt upgrade -y
   ```

2. **配置防火墙**
   ```bash
   ufw allow 22/tcp
   ufw allow 80/tcp
   ufw allow 443/tcp
   ufw enable
   ```

3. **禁用 root 远程登录**
   ```bash
   vim /etc/ssh/sshd_config
   # 设置 PermitRootLogin no
   systemctl restart sshd
   ```

4. **配置 fail2ban 防止暴力破解**
   ```bash
   apt install -y fail2ban
   systemctl enable fail2ban
   systemctl start fail2ban
   ```

5. **定期检查日志**
   ```bash
   # 检查异常访问
   tail -f /var/log/nginx/access.log | grep -v 200
   ```

---

## 成本估算

以 2核4GB CVM 为例：

- **CVM 实例**: 约 ¥300-500/月
- **流量费**: 约 ¥0.8/GB（按量计费）
- **域名**: 约 ¥50-100/年
- **SSL证书**: 免费（Let's Encrypt）

**预估总成本**: 约 ¥400-600/月

---

## 技术支持

如有问题，请参考：

- [腾讯云 CVM 文档](https://cloud.tencent.com/document/product/213)
- [Next.js 部署文档](https://nextjs.org/docs/deployment)
- [PM2 文档](https://pm2.keymetrics.io/docs/usage/quick-start/)
- [Nginx 文档](https://nginx.org/en/docs/)

---

**文档版本**: 1.0
**更新日期**: 2026-03-15
**维护者**: VeloLabs Team
