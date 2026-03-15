# 腾讯云 CVM 快速部署指南

本指南帮助您快速将 VeloLabs 网站部署到腾讯云 CVM。

## 📋 部署前检查清单

- [ ] 已购买腾讯云 CVM 实例
- [ ] 已配置安全组（开放 80、443 端口）
- [ ] 已获取 CVM 公网 IP
- [ ] 已准备好 SSH 连接（密钥或密码）
- [ ] 已在本地完成项目构建测试

---

## 🚀 三种部署方式

### 方式一：一键快速部署（推荐新手）

**优点**：最简单，全自动，5分钟完成
**适用**：首次部署，快速验证

```bash
# 使用快速部署脚本
./cvm-deploy-fast.sh <您的CVM_IP地址>

# 示例
./cvm-deploy-fast.sh 123.45.67.89
```

---

### 方式二：自动化部署脚本（推荐生产环境）

**优点**：环境初始化 + 应用部署，分离式管理
**适用**：生产环境，多次部署

**步骤1：首次在服务器上初始化环境**

```bash
# 下载初始化脚本
wget https://raw.githubusercontent.com/your-repo/velolabs-website/main/cvm-deploy-setup.sh

# 或者从本地上传
scp cvm-deploy-setup.sh root@YOUR_CVM_IP:/root/

# 在服务器上执行
ssh root@YOUR_CVM_IP
chmod +x /root/cvm-deploy-setup.sh
sudo /root/cvm-deploy-setup.sh
```

**步骤2：配置部署脚本**

编辑 `cvm-deploy.sh`，设置您的 CVM IP：

```bash
vim cvm-deploy.sh

# 修改以下行
SERVER_IP="YOUR_CVM_PUBLIC_IP"  # 改为您的CVM IP
```

**步骤3：执行部署**

```bash
./cvm-deploy.sh
```

---

### 方式三：手动部署（高级用户）

**优点**：完全控制，可自定义配置
**适用**：需要自定义配置，熟悉 Linux 操作

详细步骤请参考 [CVM_DEPLOYMENT_GUIDE.md](CVM_DEPLOYMENT_GUIDE.md)

---

## 📝 部署后配置

### 1. 验证部署

```bash
# 访问测试
curl -I http://YOUR_CVM_IP/

# 或在浏览器访问
http://YOUR_CVM_IP
```

### 2. 配置域名（可选）

在腾讯云 DNS 控制台添加解析：

```
主机记录: @ 或 www
记录类型: A
记录值: YOUR_CVM_IP
TTL: 600
```

### 3. 配置 SSL 证书（推荐）

```bash
# SSH 连接到服务器
ssh root@YOUR_CVM_IP

# 安装并配置 SSL（替换为您的域名）
sudo certbot --nginx -d your-domain.com -d www.your-domain.com

# 测试自动续期
sudo certbot renew --dry-run
```

---

## 🛠️ 常用管理命令

### 应用管理

```bash
# 查看应用状态
ssh root@YOUR_CVM_IP 'pm2 status'

# 查看日志
ssh root@YOUR_CVM_IP 'pm2 logs velolabs-website'

# 重启应用
ssh root@YOUR_CVM_IP 'pm2 restart velolabs-website'
```

### 系统监控

```bash
# 查看 Nginx 日志
ssh root@YOUR_CVM_IP 'tail -f /var/log/nginx/velolabs-error.log'

# 查看系统资源
ssh root@YOUR_CVM_IP 'htop'
```

### 更新部署

```bash
# 方式1：使用快速部署脚本（重新执行即可）
./cvm-deploy-fast.sh YOUR_CVM_IP

# 方式2：使用自动化脚本
./cvm-deploy.sh
```

---

## ⚠️ 常见问题

### 问题1：SSH 连接失败

**解决方案：**
1. 检查 CVM IP 是否正确
2. 检查安全组是否开放 22 端口
3. 确认使用正确的用户名（通常是 root）
4. 检查 SSH 密钥或密码

### 问题2：部署后无法访问网站

**解决方案：**
```bash
# 检查应用是否运行
ssh root@YOUR_CVM_IP 'pm2 status'

# 检查 Nginx 状态
ssh root@YOUR_CVM_IP 'systemctl status nginx'

# 检查防火墙
ssh root@YOUR_CVM_IP 'ufw status'
```

### 问题3：内存不足

**解决方案：**
1. 升级 CVM 配置（推荐 2核4GB 或以上）
2. 添加交换空间
```bash
ssh root@YOUR_CVM_IP 'dd if=/dev/zero of=/swapfile bs=1G count=2'
ssh root@YOUR_CVM_IP 'chmod 600 /swapfile && mkswap /swapfile && swapon /swapfile'
```

### 问题4：构建失败

**解决方案：**
```bash
# 清理本地缓存
rm -rf .next node_modules
npm install
npm run build
```

---

## 📊 性能优化建议

### 1. 启用 PM2 集群模式

```bash
# 编辑 ecosystem.config.js
vim /var/www/velolabs-website/ecosystem.config.js

# 修改为
instances: 'max',
exec_mode: 'cluster',
```

### 2. 配置 Nginx 缓存

参考 [CVM_DEPLOYMENT_GUIDE.md](CVM_DEPLOYMENT_GUIDE.md#性能优化建议)

### 3. 启用 HTTP/2

在 Nginx SSL 配置中添加 `http2`：
```nginx
listen 443 ssl http2;
```

---

## 🔒 安全建议

1. **定期更新系统**
   ```bash
   ssh root@YOUR_CVM_IP 'apt update && apt upgrade -y'
   ```

2. **配置防火墙**
   ```bash
   ssh root@YOUR_CVM_IP 'ufw allow 22/tcp && ufw allow 80/tcp && ufw allow 443/tcp && ufw enable'
   ```

3. **定期备份数据**
   参考 [CVM_DEPLOYMENT_GUIDE.md](CVM_DEPLOYMENT_GUIDE.md#备份策略)

---

## 💰 成本估算

- **CVM 实例** (2核4GB): ¥300-500/月
- **流量费**: ¥0.8/GB
- **域名**: ¥50-100/年
- **SSL证书**: 免费

**总计**: 约 ¥400-600/月

---

## 📞 技术支持

- 腾讯云 CVM 文档: https://cloud.tencent.com/document/product/213
- Next.js 部署文档: https://nextjs.org/docs/deployment
- PM2 文档: https://pm2.keymetrics.io/docs/

---

## 📌 部署文件说明

| 文件 | 用途 |
|------|------|
| `cvm-deploy-fast.sh` | 一键快速部署脚本（推荐新手） |
| `cvm-deploy-setup.sh` | 服务器环境初始化脚本 |
| `cvm-deploy.sh` | 自动化部署脚本（生产环境） |
| `Dockerfile` | Docker 容器化配置（可选） |
| `CVM_DEPLOYMENT_GUIDE.md` | 完整部署指南文档 |

---

**祝您部署顺利！** 🎉

如有问题，请参考 [CVM_DEPLOYMENT_GUIDE.md](CVM_DEPLOYMENT_GUIDE.md) 查看详细说明。
