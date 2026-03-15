# VeloLabs 部署成功

## 🎉 部署完成

网站已成功部署到 Ubuntu 服务器并正常运行！

## 📊 部署信息

- **服务器IP**: 118.25.141.173
- **网站地址**: http://118.25.141.173
- **系统**: Ubuntu 24.04 LTS
- **用户**: ubuntu
- **状态**: ✅ 正常运行

## 🛠️ 技术栈

- **Web服务器**: Nginx 1.24.0
- **应用服务器**: Next.js 15.1.4 (Standalone模式)
- **Node.js**: v20.20.1
- **端口**: 3000 (应用) → 80 (Nginx)
- **内存使用**: ~50MB

## 📁 重要路径

- **应用目录**: `/var/www/velolabs-website/.next/standalone`
- **日志目录**: `/var/log/velolabs/`
- **Nginx配置**: `/etc/nginx/sites-available/velolabs`
- **应用日志**: `/tmp/app.log`

## 🚀 管理命令

### SSH 登录
```bash
ssh ubuntu@118.25.141.173
# 密码: Chris@1989
```

### 应用管理（使用管理脚本）
```bash
# 查看状态
~/velolabs status

# 启动应用
~/velolabs start

# 停止应用
~/velolabs stop

# 重启应用
~/velolabs restart

# 查看日志
~/velolabs logs
```

### 手动管理
```bash
# 查看进程
ps aux | grep node

# 查看端口占用
ss -tlnp | grep 3000

# 手动启动应用
cd /var/www/velolabs-website/.next/standalone
PORT=3000 nohup node server.js > /tmp/app.log 2>&1 &

# 停止应用
kill <PID>

# 强制停止
kill -9 <PID>
```

### Nginx 管理
```bash
# 重启Nginx
sudo systemctl restart nginx

# 查看Nginx状态
sudo systemctl status nginx

# 测试配置
sudo nginx -t

# 查看Nginx日志
sudo tail -f /var/log/nginx/velolabs-access.log
sudo tail -f /var/log/nginx/velolabs-error.log
```

## 🔄 部署更新

当需要更新网站时，执行以下步骤：

### 1. 本地构建
```bash
cd /Users/haifangzhao/Documents/2025-app/zhuye0315
npm run build
```

### 2. 创建部署包
```bash
tar -czf velolabs-deploy.tar.gz .next public package.json package-lock.json next.config.ts next.config.optimized.ts
```

### 3. 上传到服务器
```bash
scp velolabs-deploy.tar.gz ubuntu@118.25.141.173:/tmp/
```

### 4. 在服务器上部署
```bash
ssh ubuntu@118.25.141.173
cd /var/www/velolabs-website
sudo rm -rf *
sudo tar -xzf /tmp/velolabs-deploy.tar.gz
sudo chown -R ubuntu:ubuntu /var/www/velolabs-website
```

### 5. 重启应用
```bash
~/velolabs restart
```

## 📝 注意事项

### 端口占用问题
如果遇到端口3000被占用的问题：
```bash
# 查看占用端口的进程
ss -tlnp | grep 3000

# 强制关闭进程
kill -9 <PID>

# 或者清理所有node进程
pkill -9 -f 'node'
```

### 应用崩溃
如果应用频繁崩溃，查看日志：
```bash
# 查看应用日志
cat /tmp/app.log

# 查看PM2日志（如果使用PM2）
pm2 logs velolabs-website

# 查看Nginx错误日志
sudo tail -f /var/log/nginx/velolabs-error.log
```

### 服务器重启后
服务器重启后需要手动启动应用：
```bash
ssh ubuntu@118.25.141.173
~/velolabs start
```

或者配置开机自启（可选）：
```bash
# 创建systemd服务文件
sudo nano /etc/systemd/system/velolabs.service

# 添加以下内容：
[Unit]
Description=VeloLabs Website
After=network.target

[Service]
Type=simple
User=ubuntu
WorkingDirectory=/var/www/velolabs-website/.next/standalone
Environment=PORT=3000
ExecStart=/usr/bin/node server.js
Restart=on-failure

[Install]
WantedBy=multi-user.target

# 启用服务
sudo systemctl enable velolabs
sudo systemctl start velolabs
```

## 🌐 访问测试

- **主页**: http://118.25.141.173
- **健康检查**: curl -I http://118.25.141.173
- **本地测试**: curl http://localhost:3000

## 📞 支持与故障排查

### 常见问题

1. **502 Bad Gateway**
   - 原因：Next.js应用未运行
   - 解决：执行 `~/velolabs start`

2. **连接超时**
   - 原因：防火墙阻止
   - 解决：检查安全组设置，确保80端口开放

3. **500 Internal Server Error**
   - 原因：应用错误
   - 解决：查看应用日志 `cat /tmp/app.log`

4. **端口占用**
   - 原因：旧进程未清理
   - 解决：执行 `pkill -9 -f 'node'` 然后重新启动

### 获取帮助
查看部署日志和错误信息：
```bash
# 应用日志
tail -f /tmp/app.log

# Nginx访问日志
sudo tail -f /var/log/nginx/velolabs-access.log

# Nginx错误日志
sudo tail -f /var/log/nginx/velolabs-error.log
```

## ✅ 部署验证清单

- [x] 系统环境配置完成
- [x] Node.js 和 npm 安装
- [x] Nginx 安装和配置
- [x] 应用构建成功
- [x] 应用部署到服务器
- [x] 应用启动成功
- [x] Nginx反向代理配置
- [x] 外部访问测试通过（HTTP 200 OK）
- [x] 管理脚本创建完成

## 🎯 下一步

1. **配置域名**：将域名解析到 118.25.141.173
2. **配置HTTPS**：使用 Let's Encrypt 申请 SSL 证书
3. **配置监控**：设置应用监控和告警
4. **配置备份**：定期备份数据库和配置文件

---

**部署日期**: 2026年3月15日
**部署人员**: CodeBuddy
**状态**: ✅ 成功
