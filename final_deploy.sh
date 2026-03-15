#!/bin/bash

expect << 'EXPECT_EOF'
set timeout 600
spawn ssh ubuntu@118.25.141.173
expect {
    password: { send "Chris@1989\r" }
    yes/no: { send "yes\r"; exp_continue }
}
expect {
    "*~*" {
        send "cd /var/www/velolabs-website\r"
        expect "*~*"
        send "sudo rm -rf *\r"
        expect "*~*"
        send "sudo tar -xzf /tmp/velolabs-deploy.tar.gz\r"
        expect "*~*"
        send "sudo rm /tmp/velolabs-deploy.tar.gz\r"
        expect "*~*"
        send "sudo chown -R ubuntu:ubuntu /var/www/velolabs-website\r"
        expect "*~*"
        send "ls -la | head -20\r"
        expect "*~*"
        send "npm install --production\r"
        expect "*~*"
        send "cat > ecosystem.config.js << 'EOF_PM2'\r"
        send "module.exports = { apps: [{ name: \"velolabs-website\", script: \"node_modules/.bin/next\", args: \"start -p 3000\", cwd: \"/var/www/velolabs-website\", instances: 1, exec_mode: \"fork\", env: { NODE_ENV: \"production\", PORT: 3000 }, error_file: \"/var/log/velolabs/err.log\", out_file: \"/var/log/velolabs/out.log\", log_date_format: \"YYYY-MM-DD HH:mm:ss Z\", merge_logs: true, autorestart: true, max_memory_restart: \"1G\" }]}\r"
        send "EOF_PM2\r"
        expect "*~*"
        send "pm2 delete velolabs-website 2>/dev/null || true\r"
        expect "*~*"
        send "pm2 start ecosystem.config.js\r"
        expect "*~*"
        send "pm2 save\r"
        expect "*~*"
        send "pm2 startup\r"
        expect "*~*"
        send "sleep 5\r"
        expect "*~*"
        send "pm2 status\r"
        expect "*~*"
        send "curl -s http://localhost:3000 | head -10\r"
        expect "*~*"
        send "exit\r"
    }
    eof
}
EXPECT_EOF
