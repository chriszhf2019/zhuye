# 🚀 VeloLabs 网站部署到腾讯云CVM

## 目标服务器
- IP地址: 118.25.141.173
- 用户名: root
- SSH密码: Chris@1989

---

## 方法一：手动SSH部署（推荐）

### 步骤1：连接到服务器

```bash
ssh root@118.25.141.173
# 输入密码: Chris@1989
```

### 步骤2：初始化服务器环境

复制以下命令并粘贴到服务器终端执行：

```bash
# 更新系统
apt-get update -y

# 安装必要软件
apt-get install -y nodejs npm nginx curl

# 安装 PM2
npm install -g pm2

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

# 启用 Nginx 配置
ln -sf /etc/nginx/sites-available/velolabs /etc/nginx/sites-enabled/
rm -f /etc/nginx/sites-enabled/default

# 测试并重启 Nginx
nginx -t && systemctl restart nginx

echo "✓ 服务器环境初始化完成"
```

### 步骤3：上传应用文件

**方式A：使用SCP上传（在本地终端执行）**

```bash
# 打包应用文件
cd /Users/haifangzhao/Documents/2025-app/zhuye0315
tar -czf velolabs-deploy.tar.gz \
  .next \
  public \
  package.json \
  package-lock.json \
  ecosystem.config.js

# 上传到服务器
scp velolabs-deploy.tar.gz root@118.25.141.173:/tmp/
# 输入密码: Chris@1989

# 清理本地文件
rm velolabs-deploy.tar.gz
```

**方式B：使用SFTP工具（如 FileZilla）**
- 主机: 118.25.141.173
- 用户: root
- 密码: Chris@1989
- 端口: 22
- 上传 `.next`、`public`、`package.json`、`package-lock.json` 到 `/var/www/velolabs-website/`

### 步骤4：在服务器上部署应用

复制以下命令到服务器终端执行：

```bash
# 进入应用目录
cd /var/www/velolabs-website

# 如果使用 tar.gz 上传，先解压
tar -xzf /tmp/velolabs-deploy.tar.gz
rm /tmp/velolabs-deploy.tar.gz

# 安装生产依赖
npm ci --production

# 启动应用
pm2 stop velolabs-website 2>/dev/null || true
pm2 delete velolabs-website 2>/dev/null || true
pm2 start ecosystem.config.js

# 保存 PM2 配置
pm2 save

# 设置开机自启
pm2 startup

# 查看应用状态
pm2 status

# 查看日志
pm2 logs velolabs-website --lines 20
```

### 步骤5：验证部署

```bash
# 在本地浏览器访问
http://118.25.141.173
```

或在服务器上测试：

```bash
curl -I http://localhost/
```

---

## 方法二：使用一键部署脚本（需先解决SSH认证问题）

如果您想使用自动化脚本，需要先配置SSH密钥认证：

### 配置SSH密钥（本地执行）

```bash
# 生成SSH密钥（如果已有则跳过）
ssh-keygen -t rsa -b 4096

# 将公钥复制到服务器
ssh-copy-id root@118.25.141.173
# 输入密码: Chris@1989

# 测试连接（应该不需要密码）
ssh root@118.25.141.173
```

配置成功后，执行一键部署：

```bash
cd /Users/haifangzhao/Documents/2025-app/zhuye0315
./cvm-deploy-fast.sh 118.25.141.173
```

---

## 部署后的管理命令

### 查看应用状态
```bash
ssh root@118.25.141.173 'pm2 status'
```

### 查看应用日志
```bash
ssh root@118.25.141.173 'pm2 logs velolabs-website'
```

### 重启应用
```bash
ssh root@118.25.141.173 'pm2 restart velolabs-website'
```

### 查看 Nginx 日志
```bash
ssh root@118.25.141.173 'tail -f /var/log/nginx/velolabs-error.log'
```

### 更新部署
1. 在本地重新构建：`npm run build`
2. 重新上传文件
3. 在服务器上重启应用：`pm2 restart velolabs-website`

---

## 配置域名和SSL（可选）

### 配置域名解析
在腾讯云DNS控制台添加：
- 记录类型: A
- 主机记录: @ 或 www
- 记录值: 118.25.141.173

### 配置SSL证书
```bash
# 在服务器上执行
ssh root@118.25.141.173

# 安装 certbot
apt-get install -y certbot python3-certbot-nginx

# 配置SSL（替换为您的域名）
certbot --nginx -d your-domain.com -d www.your-domain.com

# 测试自动续期
certbot renew --dry-run
```

---

## 故障排除

### 应用无法启动
```bash
# 查看PM2日志
ssh root@118.25.141.173 'pm2 logs velolabs-website --lines 50'

# 检查端口占用
ssh root@118.25.141.173 'netstat -tulpn | grep :3000'
```

### Nginx 502错误
```bash
# 检查应用状态
ssh root@118.25.141.173 'pm2 status'

# 检查Nginx配置
ssh root@118.25.141.173 'nginx -t'

# 查看Nginx日志
ssh root@118.25.141.173 'tail -f /var/log/nginx/velolabs-error.log'
```

### 无法访问网站
1. 检查安全组配置（腾讯云控制台）
2. 检查防火墙：`ssh root@118.25.141.173 'ufw status'`
3. 检查服务状态：`ssh root@118.25.141.173 'systemctl status nginx'`

---

## 快速复制命令合集

### 服务器初始化（一次性）
```bash
ssh root@118.25.141.173
# 粘贴步骤2的命令块
```

### 上传文件（每次更新）
```bash
cd /Users/haifangzhao/Documents/2025-app/zhuye0315
npm run build
tar -czf velolabs-deploy.tar.gz .next public package.json package-lock.json
scp velolabs-deploy.tar.gz root@118.25.141.173:/tmp/
rm velolabs-deploy.tar.gz
```

### 部署应用（每次更新）
```bash
ssh root@118.25.141.173
cd /var/www/velolabs-website
tar -xzf /tmp/velolabs-deploy.tar.gz && rm /tmp/velolabs-deploy.tar.gz
npm ci --production
pm2 restart velolabs-website
```

---

**祝您部署顺利！** 🎉

部署成功后访问: http://118.25.141.173
