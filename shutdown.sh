
#!/bin/bash

set -e

echo "=================================="
echo " DevOps project - Backup & Shutdown"
echo "=================================="

# Ga naar de map waarin dit script staat
cd "$(dirname "$0")"

# Maak de backupmap aan indien nodig
mkdir -p backups

# Maak een timestamp
TIMESTAMP=$(date +"%Y-%m-%d_%H-%M-%S")

echo ""
echo "[1/3] Mealie database back-uppen..."

docker compose exec -T mealie-db \
  pg_dump -U mealie mealie \
  > "backups/mealie-database-$TIMESTAMP.sql"

# Controleer of de databasebackup bestaat en niet leeg is
if [ ! -s "backups/mealie-database-$TIMESTAMP.sql" ]; then
    echo "FOUT: Mealie databasebackup is mislukt!"
    exit 1
fi

echo "Mealie databasebackup succesvol aangemaakt."

echo ""
echo "[2/3] Backupbestand controleren..."

ls -lh "backups/mealie-database-$TIMESTAMP.sql"

echo ""
echo "[3/3] Docker containers stoppen..."

docker compose down

echo ""
echo "Backup succesvol en Docker project afgesloten."
