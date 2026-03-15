# Ubuntu CVM 部署指南

## 📋 部署前准备

您的CVM已更换为Ubuntu系统，需要先配置SSH认证。

## 🔐 方法1: 配置SSH密钥认证（推荐）

### 步骤1: 检查本地SSH密钥
```bash
ls ~/.ssh/
```

如果没有密钥文件，生成一个：
```bash
ssh-keygen -t ed25519 -C "your_email@example.com"
```

### 步骤2: 上传公钥到CVM
```bash
ssh-copy-id root@118.25.141.173
```
输入密码：`Chris@1989`

如果`ssh-copy-id`不可用，手动复制：
```bash
cat ~/.ssh/id_ed25519.pub | ssh root@118.25.141.173 "mkdir -p ~/.ssh && cat >> ~/.ssh/authorized_keys"
```

### 步骤3: 测试SSH连接
```bash
ssh root@118.25.141.173
```

### 步骤4: 执行自动部署
```bash
cd /Users/haifangzhao/Documents/2025-app/zhuye0315
python3 ubuntu_deploy_key.py
```

---

## 🔑 方法2: 重置CVM密码

如果您想使用密码认证，需要在腾讯云控制台重置密码：

1. 登录腾讯云控制台
2. 进入"云服务器CVM"
3. 选择实例 `118.25.141.173`
4. 点击"更多" → "密码/密钥" → "重置密码"
5. 设置新密码（例如：`YourNewPassword@2025`）
6. 重启实例

然后更新部署脚本中的密码并执行：
```bash
# 修改 ubuntu_deploy.py 中的 SSH_PASSWORD
vim ubuntu_deploy.py

# 执行部署
python3 ubuntu_deploy.py
```

---

## 🚀 方法3: 手动部署（最简单）

如果您不想配置SSH密钥，可以手动执行以下步骤：

### 步骤1: 连接到服务器
```bash
ssh root@118.25.141.173
# 输入密码: Chris@1989
```

### 步骤2: 初始化服务器环境
```bash
# 更新系统
apt-get update -y

# 安装必要工具
DEBIAN_FRONTEND=noninteractive apt-get install -y curl git nginx

# 安装Node.js 20.x
curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
DEBIAN_FRONTEND=noninteractive apt-get install -y nodejs

# 安装PM2
npm install -g pm2 --silent

# 创建目录
mkdir -p /var/www/velolabs-website
mkdir -p /var/log/velolabs
```

### 步骤3: 上传项目文件

在本地终端执行（新开一个终端）：
```bash
cd /Users/haifangzhao/Documents/2025-app/zhuye0315

# 创建部署包
tar -czf velolabs-deploy.tar.gz \
  .next \
  public \
  package.json \
  package-lock.json \
  next.config.ts \
  next.config.mjs

# 上传到服务器
scp velolabs-deploy.tar.gz root@118.25.141.173:/tmp/
```

### 步骤4: 在服务器上部署

回到服务器SSH会话：
```bash
# 解压部署包
cd /var/www/velolabs-website
rm -rf *
tar -xzf /tmp/velolabs-deploy.tar.gz
rm /tmp/velolabs-deploy.tar.gz

# 安装依赖
npm install --production

# 创建Nginx配置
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

# 启用配置
ln -sf /etc/nginx/sites-available/velolabs /etc/nginx/sites-enabled/
rm -f /etc/nginx/sites-enabled/default
nginx -t
systemctl restart nginx

# 创建PM2配置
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

# 启动应用
pm2 delete velolabs-website 2>/dev/null || true
pm2 start ecosystem.config.js
pm2 save
pm2 startup
```

### 步骤5: 验证部署
```bash
# 查看应用状态
pm2 status

# 查看日志
pm2 logs velolabs-website

# 测试网站
curl http://localhost:3000
```

## ✅ 部署完成后

### 访问网站
```
http://118.25.141.173
```

### 常用管理命令

```bash
# SSH连接到服务器
ssh root@118.25.141.173

# 查看应用状态
pm2 status

# 查看实时日志
pm2 logs velolabs-website

# 重启应用
pm2 restart velolabs-website

# 查看Nginx日志
tail -f /var/log/nginx/velolabs-error.log

# 更新部署（上传新版本后）
cd /var/www/velolabs-website
npm install
pm2 restart velolabs-website
```

## 🔧 配置SSL证书（可选）

如果需要HTTPS，使用Let's Encrypt免费证书：

```bash
# 安装certbot
apt-get install -y certbot python3-certbot-nginx

# 申请证书（需要先配置域名）
certbot --nginx -d your-domain.com
```

## 📞 遇到问题？

1. **SSH连接失败**: 检查密码是否正确，或在腾讯云控制台重置密码
2. **端口无法访问**: 检查腾讯云安全组是否开放80、443、22端口
3. **应用启动失败**: 查看 `pm2 logs velolabs-website` 查看错误信息
4. **Nginx配置错误**: 查看 `/var/log/nginx/velolabs-error.log`
