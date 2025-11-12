#!/bin/bash
#set -eux

# Crée les répertoires nécessaires pour le socket et les logs s'il n'existe pas
mkdir -p /var/run/mysqld
chown -R mysql:mysql /var/run/mysqld
mkdir -p /var/log/mysql
chown -R mysql:mysql /var/log/mysql

# Démarrer MariaDB en arrière-plan
mysqld --user=mysql --datadir=/var/lib/mysql &
pid="$!"

# on s'assure que MariaDB soit vraiment prêt
echo "Waiting for MariaDB to start..."
for i in {30..0}; do
    if mysqladmin ping --silent 2>/dev/null; then
        echo "MariaDB is ready!"
        break
    fi
    echo "MariaDB init process in progress..."
    sleep 1
done

if [ "$i" = 0 ]; then
    echo "MariaDB init process failed."
    exit 1
fi

# Maintenant on peut créer la database et l'utilisateur
mysql -u root << EOF
CREATE DATABASE IF NOT EXISTS \`${SQL_DATABASE}\`;
CREATE USER IF NOT EXISTS \`${SQL_USER}\`@'%' IDENTIFIED BY '${SQL_PASSWORD}';
GRANT ALL PRIVILEGES ON \`${SQL_DATABASE}\`.* TO \`${SQL_USER}\`@'%';
ALTER USER 'root'@'localhost' IDENTIFIED BY '${SQL_ROOT_PASSWORD}';
FLUSH PRIVILEGES;
EOF

echo "MariaDB database and user were created successfully!"

# Arrêter l'instance temporaire
mysqladmin -u root -p${SQL_ROOT_PASSWORD} shutdown

# Démarrer MariaDB en mode normal (foreground)
exec mysqld --user=mysql --datadir=/var/lib/mysql