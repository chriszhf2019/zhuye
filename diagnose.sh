#!/bin/bash

CVM_IP="118.25.141.173"
CVM_USER="ubuntu"
CVM_PASSWORD="Chris@1989"

expect << 'EXPECT_EOF'
set timeout 30
spawn ssh ubuntu@118.25.141.173
expect {
    password: { send "Chris@1989\r" }
    yes/no { send "yes\r"; exp_continue }
}
expect {
    "*~*" {
        send "echo '=== PM2状态 ==='\r"
        expect "*~*"
        send "pm2 list\r"
        expect "*~*"
        send "echo ''\r"
        expect "*~*"
        send "echo '=== PM2日志 ==='\r"
        expect "*~*"
        send "pm2 logs --lines 30 --nostream\r"
        expect "*~*"
        send "echo ''\r"
        expect "*~*"
        send "echo '=== 测试本地应用 ==='\r"
        expect "*~*"
        send "curl -s http://localhost:3000 | head -20\r"
        expect "*~*"
        send "echo ''\r"
        expect "*~*"
        send "echo '=== 检查部署目录 ==='\r"
        expect "*~*"
        send "ls -la /var/www/velolabs-website/\r"
        expect "*~*"
        send "echo ''\r"
        expect "*~*"
        send "echo '=== 检查package.json ==='\r"
        expect "*~*"
        send "cat /var/www/velolabs-website/package.json\r"
        expect "*~*"
        send "exit\r"
    }
    eof
}
EXPECT_EOF
