#!/usr/bin/env python3
"""
VeloLabs Website Docker化部署 - 适配 CoreOS
使用Docker容器运行Next.js应用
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
REMOTE_DIR = "/home/velolabs-website"

def create_ssh_client():
    client = paramiko.SSHClient()
    client.set_missing_host_key_policy(paramiko.AutoAddPolicy())
    client.connect(CVM_IP, username=SSH_USER, password=SSH_PASSWORD, timeout=30)
    return client

def execute_command(client, command):
    stdin, stdout, stderr = client.exec_command(command)
    output = stdout.read().decode()
    error = stderr.read().decode()
    if error and "warning" not in error.lower():
        print(f"错误: {error}")
    return output

def upload_file(client, local_path, remote_path):
    sftp = client.open_sftp()
    sftp.put(local_path, remote_path)
    sftp.close()

def main():
    print("=" * 50)
    print("VeloLabs Website Docker 部署")
    print("=" * 50)
    print(f"目标服务器: {SSH_USER}@{CVM_IP}")
    print(f"项目目录: {PROJECT_DIR}")
    print()

    try:
        client = create_ssh_client()
        print("✓ 连接成功")

        # 检查Docker是否可用
        print("\n检查Docker...")
        docker_check = execute_command(client, "which docker")
        if not docker_check.strip():
            print("错误: Docker未安装")
            return

        # 步骤1: 准备文件
        print("\n步骤1: 准备部署文件...")
        temp_dir = tempfile.mkdtemp()

        # 复制项目文件
        for item in os.listdir(PROJECT_DIR):
            item_path = os.path.join(PROJECT_DIR, item)
            if os.path.isdir(item_path) and not item.startswith('.') and item not in ['node_modules', '.next']:
                shutil.copytree(item_path, os.path.join(temp_dir, item))
            elif os.path.isfile(item_path) and not item.startswith('.'):
                shutil.copy2(item_path, os.path.join(temp_dir, item))

        # 创建tar包
        tar_path = "/tmp/velolabs-docker-deploy.tar.gz"
        with tarfile.open(tar_path, "w:gz") as tar:
            tar.add(temp_dir, arcname=".")

        print(f"✓ 文件准备完成")

        # 步骤2: 上传文件
        print("\n步骤2: 上传文件到服务器...")
        execute_command(client, f"rm -rf {REMOTE_DIR}")
        execute_command(client, f"mkdir -p {REMOTE_DIR}")
        upload_file(client, tar_path, f"{REMOTE_DIR}/deploy.tar.gz")
        print("✓ 文件上传完成")

        # 清理本地
        shutil.rmtree(temp_dir)
        os.remove(tar_path)

        # 步骤3: 解压文件
        print("\n步骤3: 解压文件...")
        execute_command(client, f"cd {REMOTE_DIR} && tar -xzf deploy.tar.gz")
        execute_command(client, f"rm {REMOTE_DIR}/deploy.tar.gz")
        print("✓ 文件解压完成")

        # 步骤4: 构建Docker镜像
        print("\n步骤4: 构建Docker镜像...")
        execute_command(client, f"cd {REMOTE_DIR} && docker build -t velolabs-website:latest .")
        print("✓ Docker镜像构建完成")

        # 步骤5: 停止并删除旧容器
        print("\n步骤5: 停止旧容器...")
        execute_command(client, "docker stop velolabs-website 2>/dev/null || true")
        execute_command(client, "docker rm velolabs-website 2>/dev/null || true")
        print("✓ 旧容器已清理")

        # 步骤6: 启动新容器
        print("\n步骤6: 启动新容器...")
        execute_command(client, f"docker run -d --name velolabs-website --restart unless-stopped -p 3000:3000 velolabs-website:latest")
        print("✓ 新容器已启动")

        # 步骤7: 配置Nginx反向代理
        print("\n步骤7: 配置Nginx反向代理...")
        nginx_config = f'''server {{
    listen 80;
    server_name _;
    client_max_body_size 10M;
    gzip on;
    gzip_vary on;
    gzip_proxied any;
    gzip_comp_level 6;
    gzip_types text/plain text/css text/xml text/javascript application/json application/javascript application/xml+rss;
    location / {{
        proxy_pass http://localhost:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_cache_bypass $http_upgrade;
    }}
    location /_next/static {{
        proxy_pass http://localhost:3000;
        add_header Cache-Control "public, immutable, max-age=31536000";
    }}
    location /_next/image {{
        proxy_pass http://localhost:3000;
        add_header Cache-Control "public, max-age=31536000, immutable";
    }}
}}'''

        execute_command(client, f"mkdir -p {REMOTE_DIR}/nginx-conf")
        execute_command(client, f"cat > {REMOTE_DIR}/nginx-conf/default.conf << 'EOF'\n{nginx_config}\nEOF")

        # 停止旧的nginx容器
        execute_command(client, "docker stop nginx-proxy 2>/dev/null || true")
        execute_command(client, "docker rm nginx-proxy 2>/dev/null || true")

        # 启动nginx容器
        execute_command(client, f"docker run -d --name nginx-proxy --restart unless-stopped -p 80:80 -v {REMOTE_DIR}/nginx-conf/default.conf:/etc/nginx/conf.d/default.conf --network host nginx:alpine")
        print("✓ Nginx反向代理已启动")

        # 步骤8: 验证部署
        print("\n步骤8: 验证部署...")
        import time
        time.sleep(5)
        output = execute_command(client, "curl -I http://localhost/ 2>/dev/null || echo 'failed'")
        if "200" in output or "302" in output:
            print("✓ 部署验证成功")
        else:
            print("⚠ 部署可能有问题，请检查日志")

        # 步骤9: 显示容器状态
        print("\n步骤9: 容器状态...")
        execute_command(client, "docker ps --filter name=velolabs-website")
        execute_command(client, "docker ps --filter name=nginx-proxy")

        client.close()

        print("\n" + "=" * 50)
        print("部署完成！")
        print("=" * 50)
        print(f"\n访问地址: http://{CVM_IP}")
        print("\n常用命令:")
        print(f"  ssh {SSH_USER}@{CVM_IP} 'docker logs velolabs-website'")
        print(f"  ssh {SSH_USER}@{CVM_IP} 'docker logs nginx-proxy'")
        print(f"  ssh {SSH_USER}@{CVM_IP} 'docker ps'")

    except Exception as e:
        print(f"\n错误: {e}")
        import traceback
        traceback.print_exc()
        sys.exit(1)

if __name__ == "__main__":
    main()
