# 部署状态报告

## 📊 当前状态

- ✅ 部署包已创建
- ✅ 文件已上传到服务器 `/tmp/`
- ⏳ 部署脚本已上传到服务器 `/tmp/`
- ❓ 需要在服务器上执行部署脚本

## 🔧 下一步操作

### 方法1：SSH手动执行（推荐）

由于密码认证问题，建议手动SSH登录并执行部署：

```bash
# 1. 连接到服务器
ssh root@118.25.141.173
# 输入密码（请在腾讯云控制台确认或重置密码）

# 2. 执行部署脚本
bash /tmp/deploy_server.sh
```

### 方法2：重置密码后自动部署

1. 登录腾讯云控制台
2. 进入"云服务器CVM"
3. 选择实例 `118.25.141.173`
4. 点击"更多" → "密码/密钥" → "重置密码"
5. 设置新密码
6. 重启实例

然后更新 `deploy_now.sh` 中的密码并重新执行。

## 📋 部署脚本说明

部署脚本会自动完成以下操作：

1. **更新系统**
   ```bash
   apt-get update -y
   ```

2. **安装必要工具**
   - curl
   - git
   - nginx

3. **安装Node.js 20.x**
   ```bash
   curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
   apt-get install -y nodejs
   ```

4. **安装PM2**
   ```bash
   npm install -g pm2
   ```

5. **部署应用**
   - 解压部署包到 `/var/www/velolabs-website`
   - 安装生产依赖
   - 配置Nginx反向代理
   - 使用PM2启动应用

6. **配置开机自启**
   ```bash
   pm2 save
   pm2 startup
   ```

## 🌐 部署完成后访问

```
http://118.25.141.173
```

## 🔍 故障排查

### 如果网站无法访问

1. **检查Nginx状态**
   ```bash
   systemctl status nginx
   ```

2. **检查PM2状态**
   ```bash
   pm2 status
   ```

3. **查看应用日志**
   ```bash
   pm2 logs velolabs-website
   ```

4. **查看Nginx日志**
   ```bash
   tail -f /var/log/nginx/velolabs-error.log
   ```

5. **检查防火墙**
   ```bash
   ufw status
   # 如果未开放80端口：
   ufw allow 80
   ufw allow 443
   ufw reload
   ```

### 如果应用启动失败

1. **检查Node.js版本**
   ```bash
   node -v
   # 应该是 v20.x
   ```

2. **手动启动测试**
   ```bash
   cd /var/www/velolabs-website
   npm start
   ```

3. **查看错误详情**
   ```bash
   pm2 logs --lines 50
   ```

## 📝 常用管理命令

```bash
# SSH连接到服务器
ssh root@118.25.141.173

# 查看应用状态
pm2 status

# 查看实时日志
pm2 logs velolabs-website

# 重启应用
pm2 restart velolabs-website

# 重启Nginx
systemctl restart nginx

# 更新部署（上传新文件后）
cd /var/www/velolabs-website
npm install
pm2 restart velolabs-website
```

## 🛡️ 安全建议

1. **配置防火墙**
   ```bash
   ufw enable
   ufw allow 22
   ufw allow 80
   ufw allow 443
   ```

2. **配置SSL证书**
   ```bash
   apt-get install -y certbot python3-certbot-nginx
   certbot --nginx -d your-domain.com
   ```

3. **定期更新系统**
   ```bash
   apt-get update && apt-get upgrade -y
   ```

## 📞 需要帮助？

如果遇到问题，请提供以下信息：
- PM2状态输出: `pm2 status`
- 应用日志: `pm2 logs velolabs-website --lines 50`
- Nginx日志: `tail -50 /var/log/nginx/velolabs-error.log`
