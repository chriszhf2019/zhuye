#!/usr/bin/env python3
"""
VeloLabs Website 最终部署方案
使用home目录安装Node.js，直接运行应用（不使用Nginx）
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
NODE_DIR = "/home/nodejs"

def create_ssh_client():
    client = paramiko.SSHClient()
    client.set_missing_host_key_policy(paramiko.AutoAddPolicy())
    client.connect(CVM_IP, username=SSH_USER, password=SSH_PASSWORD, timeout=30)
    return client

def execute_command(client, command):
    stdin, stdout, stderr = client.exec_command(command, get_pty=True)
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
    print("VeloLabs Website 最终部署方案")
    print("=" * 50)
    print(f"目标服务器: {SSH_USER}@{CVM_IP}")
    print(f"项目目录: {PROJECT_DIR}")
    print(f"远程目录: {REMOTE_DIR}")
    print()

    try:
        client = create_ssh_client()
        print("✓ 连接成功")

        # 步骤1: 下载并安装Node.js到home目录
        print("\n步骤1: 安装Node.js到home目录...")
        execute_command(client, f"mkdir -p {NODE_DIR}")
        execute_command(client, f"cd {NODE_DIR} && curl -fsSL https://nodejs.org/dist/v20.11.0/node-v20.11.0-linux-x64.tar.gz | tar -xz --strip-components=1")
        print("✓ Node.js安装完成")

        # 步骤2: 创建启动脚本
        print("\n步骤2: 创建启动脚本...")
        start_script = f'''#!/bin/bash
export PATH="{NODE_DIR}/bin:$PATH"
export NODE_ENV=production
export PORT=3000

cd {REMOTE_DIR}
{NODE_DIR}/bin/node {NODE_DIR}/bin/npm start
'''
        execute_command(client, f"cat > {REMOTE_DIR}/start.sh << 'EOF'\n{start_script}\nEOF")
        execute_command(client, f"chmod +x {REMOTE_DIR}/start.sh")
        print("✓ 启动脚本创建完成")

        # 步骤3: 创建PM2配置（使用home目录的Node.js）
        print("\n步骤3: 创建PM2配置...")
        pm2_config = f'''module.exports = {{
  apps: [{{
    name: 'velolabs-website',
    script: '{NODE_DIR}/bin/node',
    args: '{NODE_DIR}/bin/npm start',
    cwd: '{REMOTE_DIR}',
    instances: 1,
    autorestart: true,
    watch: false,
    max_memory_restart: '1G',
    env: {{
      NODE_ENV: 'production',
      PORT: 3000,
      PATH: '{NODE_DIR}/bin:$PATH'
    }},
    error_file: '/var/log/velolabs/err.log',
    out_file: '/var/log/velolabs/out.log',
    log_date_format: 'YYYY-MM-DD HH:mm:ss Z'
  }}]
}};'''
        execute_command(client, f"cat > {REMOTE_DIR}/ecosystem.config.js << 'EOF'\n{pm2_config}\nEOF")
        print("✓ PM2配置创建完成")

        # 步骤4: 准备并上传文件
        print("\n步骤4: 准备并上传文件...")
        temp_dir = tempfile.mkdtemp()

        # 复制文件
        for item in os.listdir(PROJECT_DIR):
            item_path = os.path.join(PROJECT_DIR, item)
            if os.path.isdir(item_path) and item == ".next":
                shutil.copytree(item_path, os.path.join(temp_dir, item))
                # 清理缓存
                cache_dir = os.path.join(temp_dir, ".next", "cache")
                if os.path.exists(cache_dir):
                    shutil.rmtree(cache_dir)
            elif os.path.isdir(item_path) and item == "public":
                shutil.copytree(item_path, os.path.join(temp_dir, item))
            elif os.path.isfile(item_path) and item in ["package.json", "package-lock.json"]:
                shutil.copy2(item_path, os.path.join(temp_dir, item))

        tar_path = "/tmp/velolabs-final.tar.gz"
        with tarfile.open(tar_path, "w:gz") as tar:
            tar.add(temp_dir, arcname=".")

        print(f"✓ 文件准备完成: {tar_path}")

        # 上传
        execute_command(client, f"rm -rf {REMOTE_DIR}")
        execute_command(client, f"mkdir -p {REMOTE_DIR}")
        execute_command(client, "mkdir -p /var/log/velolabs")
        upload_file(client, tar_path, f"{REMOTE_DIR}/deploy.tar.gz")
        print("✓ 文件上传完成")

        # 清理本地
        shutil.rmtree(temp_dir)
        os.remove(tar_path)

        # 步骤5: 解压并安装依赖
        print("\n步骤5: 解压并安装依赖...")
        execute_command(client, f"cd {REMOTE_DIR} && tar -xzf deploy.tar.gz")
        execute_command(client, f"rm {REMOTE_DIR}/deploy.tar.gz")
        execute_command(client, f"cd {REMOTE_DIR} && {NODE_DIR}/bin/npm install --production")
        print("✓ 解压和依赖安装完成")

        # 步骤6: 直接启动应用（不使用PM2，因为可能未安装）
        print("\n步骤6: 启动应用...")
        execute_command(client, "pkill -f 'velolabs-website' 2>/dev/null || true")
        execute_command(client, "nohup bash /home/velolabs-website/start.sh > /var/log/velolabs/app.log 2>&1 &")
        print("✓ 应用启动完成")

        # 步骤7: 验证部署
        print("\n步骤7: 验证部署...")
        import time
        time.sleep(5)
        output = execute_command(client, "curl -I http://localhost:3000/ 2>/dev/null || echo 'failed'")
        if "200" in output or "302" in output:
            print("✓ 部署验证成功")
            print(f"\n应用运行在: http://localhost:3000")
            print(f"外部访问: http://{CVM_IP}:3000")
        else:
            print("⚠ 部署可能有问题，请检查日志")
            print("日志命令: ssh root@118.25.141.173 'cat /var/log/velolabs/app.log'")

        client.close()

        print("\n" + "=" * 50)
        print("部署完成！")
        print("=" * 50)
        print(f"\n访问地址: http://{CVM_IP}:3000")
        print("\n注意: 应用运行在3000端口，需要确保安全组已开放3000端口")
        print("\n管理命令:")
        print(f"  ssh {SSH_USER}@{CVM_IP} 'cat /var/log/velolabs/app.log'")
        print(f"  ssh {SSH_USER}@{CVM_IP} 'ps aux | grep node'")

    except Exception as e:
        print(f"\n错误: {e}")
        import traceback
        traceback.print_exc()
        sys.exit(1)

if __name__ == "__main__":
    main()
