#!/usr/bin/env bash
set -e

# ==============================================================================
# 🌿 তামাকমুক্ত জীবন (Tobacco Awareness) - Azure Ubuntu VM Auto-Deploy Script
# ==============================================================================

echo "=========================================="
echo "🚀 Starting Automated Deployment for Azure"
echo "=========================================="

# 1. Update system & install dependencies
sudo apt-get update -y
sudo apt-get upgrade -y
sudo apt-get install -y curl wget git ufw build-essential debian-keyring debian-archive-keyring apt-transport-https

# 2. Setup 2GB Swapfile (Crucial for 1GB B1s Azure VM stability)
if [ ! -f /swapfile ]; then
    echo "⚡ Setting up 2GB swap memory..."
    sudo fallocate -l 2G /swapfile
    sudo chmod 600 /swapfile
    sudo mkswap /swapfile
    sudo swapon /swapfile
    echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
fi

# 3. Install Node.js 20.x LTS & PM2
echo "📦 Installing Node.js 20..."
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt-get install -y nodejs
sudo npm install -g pm2

# 4. Install PostgreSQL 15/16
echo "🐘 Installing PostgreSQL..."
sudo apt-get install -y postgresql postgresql-contrib

# Start & enable PostgreSQL
sudo systemctl enable postgresql
sudo systemctl start postgresql

# 5. Configure Database & User
DB_NAME="tamak"
DB_USER="tamak_user"
DB_PASS="tamak_secure_password_123"

echo "🔐 Configuring Database and User..."
sudo -u postgres psql -tc "SELECT 1 FROM pg_database WHERE datname = '$DB_NAME'" | grep -q 1 || \
sudo -u postgres psql -c "CREATE DATABASE $DB_NAME;"

sudo -u postgres psql -tc "SELECT 1 FROM pg_roles WHERE rolname = '$DB_USER'" | grep -q 1 || \
sudo -u postgres psql -c "CREATE USER $DB_USER WITH ENCRYPTED PASSWORD '$DB_PASS';"

sudo -u postgres psql -c "GRANT ALL PRIVILEGES ON DATABASE $DB_NAME TO $DB_USER;"
sudo -u postgres psql -d $DB_NAME -c "GRANT ALL ON SCHEMA public TO $DB_USER;"
sudo -u postgres psql -d $DB_NAME -c "ALTER SCHEMA public OWNER TO $DB_USER;"

# 6. Install Caddy for Zero-Config HTTPS / SSL Reverse Proxy
echo "🌐 Installing Caddy Web Server..."
sudo apt install -y debian-keyring debian-archive-keyring apt-transport-https curl
curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/gpg.key' | sudo gpg --dearmor -o /usr/share/keyrings/caddy-stable-archive-keyring.gpg --yes
curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/debian.deb.txt' | sudo tee /etc/apt/sources.list.d/caddy-stable.list
sudo apt-get update -y
sudo apt-get install -y caddy

# 7. Setup Project Directory
PROJECT_DIR="/var/www/tobacco_awareness"
sudo mkdir -p $PROJECT_DIR
sudo chown -R $USER:$USER $PROJECT_DIR

echo "📂 Application directory created at $PROJECT_DIR"
echo "✅ Base server setup complete! Ready to load code and start services."

