#!/usr/bin/env python3
"""
VeloLabs Website 自动部署脚本
使用 paramiko 库进行SSH密码认证
"""

import paramiko
import os
import sys
import tarfile
import tempfile
import shutil

# 配置
CVM_IP = "118.25.141.173"
SSH_USER = "root"
SSH_PASSWORD = "Chris@1989"
PROJECT_DIR = "/Users/haifangzhao/Documents/2025-app/zhuye0315"
REMOTE_DIR = "/var/www/velolabs-website"

def create_ssh_client():
    """创建SSH客户端"""
    client = paramiko.SSHClient()
    client.set_missing_host_key_policy(paramiko.AutoAddPolicy())
    client.connect(CVM_IP, username=SSH_USER, password=SSH_PASSWORD, timeout=10)
    return client

def execute_command(client, command):
    """执行SSH命令"""
    stdin, stdout, stderr = client.exec_command(command)
    output = stdout.read().decode()
    error = stderr.read().decode()
    if error and "warning" not in error.lower():
        print(f"错误: {error}")
    return output

def upload_file(client, local_path, remote_path):
    """上传文件到服务器"""
    sftp = client.open_sftp()
    sftp.put(local_path, remote_path)
    sftp.close()

def main():
    print("=" * 50)
    print("VeloLabs Website 自动部署")
    print("=" * 50)
    print(f"目标服务器: {SSH_USER}@{CVM_IP}")
    print(f"项目目录: {PROJECT_DIR}")
    print(f"远程目录: {REMOTE_DIR}")
    print()

    try:
        # 步骤1: 连接到服务器
        print("步骤1: 连接到服务器...")
        client = create_ssh_client()
        print("✓ 连接成功")

        # 步骤2: 初始化服务器环境
        print("\n步骤2: 初始化服务器环境...")
        # 检测系统类型
        os_info = execute_command(client, "cat /etc/os-release | grep ID")
        if "centos" in os_info.lower() or "rhel" in os_info.lower():
            print("检测到 CentOS/RHEL 系统")
            execute_command(client, "yum install -y epel-release")
            execute_command(client, "yum install -y nodejs npm nginx")
        else:
            print("检测到 Debian/Ubuntu 系统")
            execute_command(client, "apt-get update -y")
            execute_command(client, "DEBIAN_FRONTEND=noninteractive apt-get install -y nodejs npm nginx")
        execute_command(client, "npm install -g pm2 --silent")
        execute_command(client, f"mkdir -p {REMOTE_DIR}")
        execute_command(client, "mkdir -p /var/log/velolabs")
        print("✓ 服务器环境初始化完成")

        # 步骤3: 创建PM2配置
        print("\n步骤3: 创建PM2配置...")
        pm2_config = '''module.exports = {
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
};'''
        execute_command(client, f"cat > {REMOTE_DIR}/ecosystem.config.js << 'EOF'\n{pm2_config}\nEOF")
        print("✓ PM2配置创建完成")

        # 步骤4: 创建Nginx配置
        print("\n步骤4: 创建Nginx配置...")
        nginx_config = '''server {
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
    }
    location /_next/static {
        proxy_pass http://localhost:3000;
        add_header Cache-Control "public, immutable, max-age=31536000";
    }
    location /_next/image {
        proxy_pass http://localhost:3000;
        add_header Cache-Control "public, max-age=31536000, immutable";
    }
}'''

        # 创建nginx配置目录（CentOS可能没有sites-available）
        execute_command(client, "mkdir -p /etc/nginx/conf.d")
        execute_command(client, "cat > /etc/nginx/conf.d/velolabs.conf << 'EOF'\n" + nginx_config + "\nEOF")

        # 移除默认配置
        execute_command(client, "rm -f /etc/nginx/conf.d/default.conf")

        # 测试并重启nginx
        execute_command(client, "nginx -t && systemctl restart nginx")
        print("✓ Nginx配置创建完成")

        # 步骤5: 准备本地文件
        print("\n步骤5: 准备本地文件...")
        temp_dir = tempfile.mkdtemp()
        print(f"临时目录: {temp_dir}")

        # 复制文件
        next_dir = os.path.join(PROJECT_DIR, ".next")
        public_dir = os.path.join(PROJECT_DIR, "public")
        package_json = os.path.join(PROJECT_DIR, "package.json")
        package_lock_json = os.path.join(PROJECT_DIR, "package-lock.json")

        if os.path.exists(next_dir):
            shutil.copytree(next_dir, os.path.join(temp_dir, ".next"))
            # 清理缓存
            cache_dir = os.path.join(temp_dir, ".next", "cache")
            if os.path.exists(cache_dir):
                shutil.rmtree(cache_dir)

        if os.path.exists(public_dir):
            shutil.copytree(public_dir, os.path.join(temp_dir, "public"))

        if os.path.exists(package_json):
            shutil.copy2(package_json, os.path.join(temp_dir, "package.json"))

        if os.path.exists(package_lock_json):
            shutil.copy2(package_lock_json, os.path.join(temp_dir, "package-lock.json"))

        # 创建tar包
        tar_path = "/tmp/velolabs-deploy.tar.gz"
        with tarfile.open(tar_path, "w:gz") as tar:
            tar.add(temp_dir, arcname=".")

        print(f"✓ 文件准备完成: {tar_path}")

        # 步骤6: 上传文件到服务器
        print("\n步骤6: 上传文件到服务器...")
        upload_file(client, tar_path, "/tmp/velolabs-deploy.tar.gz")
        print("✓ 文件上传完成")

        # 清理临时文件
        shutil.rmtree(temp_dir)
        os.remove(tar_path)

        # 步骤7: 解压并安装依赖
        print("\n步骤7: 解压并安装依赖...")
        execute_command(client, f"cd {REMOTE_DIR} && tar -xzf /tmp/velolabs-deploy.tar.gz")
        execute_command(client, "rm /tmp/velolabs-deploy.tar.gz")
        execute_command(client, f"cd {REMOTE_DIR} && npm ci --production --silent")
        print("✓ 解压和依赖安装完成")

        # 步骤8: 启动应用
        print("\n步骤8: 启动应用...")
        execute_command(client, "pm2 stop velolabs-website 2>/dev/null || true")
        execute_command(client, "pm2 delete velolabs-website 2>/dev/null || true")
        execute_command(client, f"pm2 start {REMOTE_DIR}/ecosystem.config.js")
        execute_command(client, "pm2 save")
        print("✓ 应用启动完成")

        # 步骤9: 验证部署
        print("\n步骤9: 验证部署...")
        import time
        time.sleep(3)
        output = execute_command(client, "curl -I http://localhost/")
        if "200" in output or "302" in output:
            print("✓ 部署验证成功")
        else:
            print("⚠ 部署可能有问题，请检查日志")

        # 关闭SSH连接
        client.close()

        # 完成
        print("\n" + "=" * 50)
        print("部署完成！")
        print("=" * 50)
        print(f"\n访问地址: http://{CVM_IP}")
        print("\n常用命令:")
        print(f"  ssh {SSH_USER}@{CVM_IP} 'pm2 status'")
        print(f"  ssh {SSH_USER}@{CVM_IP} 'pm2 logs velolabs-website'")
        print(f"  ssh {SSH_USER}@{CVM_IP} 'tail -f /var/log/nginx/velolabs-error.log'")

    except Exception as e:
        print(f"\n错误: {e}")
        sys.exit(1)

if __name__ == "__main__":
    main()
