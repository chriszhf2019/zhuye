#!/usr/bin/env python3
"""
VeloLabs Website 简化部署方案
直接运行Next.js应用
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

def main():
    print("=" * 50)
    print("VeloLabs Website 简化部署")
    print("=" * 50)

    try:
        client = create_ssh_client()
        print("✓ 连接成功")

        # 步骤1: 安装Node.js
        print("\n步骤1: 安装Node.js...")
        execute_command(client, f"mkdir -p {NODE_DIR}")
        execute_command(client, f"cd {NODE_DIR} && curl -fsSL https://nodejs.org/dist/v20.11.0/node-v20.11.0-linux-x64.tar.gz | tar -xz --strip-components=1")
        print("✓ Node.js安装完成")

        # 步骤2: 准备文件
        print("\n步骤2: 准备部署文件...")
        temp_dir = tempfile.mkdtemp()

        # 复制必要文件
        if os.path.exists(os.path.join(PROJECT_DIR, ".next")):
            shutil.copytree(os.path.join(PROJECT_DIR, ".next"), os.path.join(temp_dir, ".next"))

        if os.path.exists(os.path.join(PROJECT_DIR, "public")):
            shutil.copytree(os.path.join(PROJECT_DIR, "public"), os.path.join(temp_dir, "public"))

        if os.path.exists(os.path.join(PROJECT_DIR, "package.json")):
            shutil.copy2(os.path.join(PROJECT_DIR, "package.json"), os.path.join(temp_dir, "package.json"))

        if os.path.exists(os.path.join(PROJECT_DIR, "package-lock.json")):
            shutil.copy2(os.path.join(PROJECT_DIR, "package-lock.json"), os.path.join(temp_dir, "package-lock.json"))

        # 清理.next缓存
        cache_path = os.path.join(temp_dir, ".next", "cache")
        if os.path.exists(cache_path):
            shutil.rmtree(cache_path)

        # 打包
        tar_path = "/tmp/velolabs-simple.tar.gz"
        with tarfile.open(tar_path, "w:gz") as tar:
            tar.add(temp_dir, arcname=".")

        print(f"✓ 文件准备完成")

        # 步骤3: 上传文件
        print("\n步骤3: 上传文件...")
        sftp = client.open_sftp()
        execute_command(client, f"rm -rf {REMOTE_DIR}")
        execute_command(client, f"mkdir -p {REMOTE_DIR}")
        sftp.put(tar_path, f"{REMOTE_DIR}/deploy.tar.gz")
        sftp.close()
        print("✓ 文件上传完成")

        # 清理本地
        shutil.rmtree(temp_dir)
        os.remove(tar_path)

        # 步骤4: 解压并安装依赖
        print("\n步骤4: 解压并安装依赖...")
        execute_command(client, f"cd {REMOTE_DIR} && tar -xzf deploy.tar.gz")
        execute_command(client, f"rm {REMOTE_DIR}/deploy.tar.gz")
        execute_command(client, f"cd {REMOTE_DIR} && {NODE_DIR}/bin/npm install --production")
        print("✓ 依赖安装完成")

        # 步骤5: 停止旧进程
        print("\n步骤5: 停止旧进程...")
        execute_command(client, "pkill -f 'node.*3000' 2>/dev/null || true")
        print("✓ 旧进程已停止")

        # 步骤6: 启动应用
        print("\n步骤6: 启动应用...")
        start_cmd = f"cd {REMOTE_DIR} && {NODE_DIR}/bin/node {NODE_DIR}/bin/npm start > /var/log/velolabs/app.log 2>&1 &"
        execute_command(client, start_cmd)
        print("✓ 应用启动完成")

        # 步骤7: 等待并验证
        print("\n步骤7: 验证部署...")
        import time
        time.sleep(8)
        output = execute_command(client, "curl -I http://localhost:3000/ 2>/dev/null")
        if "200" in output or "302" in output:
            print("✓ 部署验证成功")
            print(f"\n应用运行在: http://localhost:3000")
            print(f"外部访问: http://{CVM_IP}:3000")
        else:
            print("⚠ 检查日志...")
            log_output = execute_command(client, "tail -50 /var/log/velolabs/app.log")
            print(f"日志:\n{log_output}")

        # 步骤8: 显示进程状态
        print("\n步骤8: 应用状态...")
        execute_command(client, "ps aux | grep -E 'node.*3000|npm' | grep -v grep")

        client.close()

        print("\n" + "=" * 50)
        print("部署完成！")
        print("=" * 50)
        print(f"\n访问地址: http://{CVM_IP}:3000")
        print("\n管理命令:")
        print(f"  ssh {SSH_USER}@{CVM_IP} 'cat /var/log/velolabs/app.log'")
        print(f"  ssh {SSH_USER}@{CVM_IP} 'ps aux | grep node'")
        print(f"  重启应用: ssh {SSH_USER}@{CVM_IP} 'pkill -f node.*3000 && cd {REMOTE_DIR} && {NODE_DIR}/bin/node {NODE_DIR}/bin/npm start &'")

    except Exception as e:
        print(f"\n错误: {e}")
        import traceback
        traceback.print_exc()
        sys.exit(1)

if __name__ == "__main__":
    main()
