
#!/bin/bash

set -e

echo "=================================="
echo " DevOps project - Backup & Shutdown"
echo "=================================="

# Ga naar de map waarin dit script staat
cd "$(dirname "$0")"

# Maak timestamp en back-upmap
TIMESTAMP=$(date +"%Y-%m-%d_%H-%M-%S")
BACKUP_DIR="backups/$TIMESTAMP"

mkdir -p "$BACKUP_DIR"

# Zet het back-uppad om naar Windows-formaat met forward slashes
BACKUP_PATH=$(cygpath -m "$(pwd)/$BACKUP_DIR")

# Functie voor fouten tijdens de back-up
backup_failed() {
    echo ""
    echo "FOUT: De back-up is mislukt."
    echo "Docker-project wordt opnieuw gestart..."
    docker compose up -d || true
    exit 1
}

# 1. Mealie database back-uppen
# 1. Mealie database back-uppen
echo ""
echo "[1/5] Mealie database back-uppen..."

if ! docker compose exec -T mealie-db \
    pg_dump -U mealie mealie \
    > "$BACKUP_DIR/mealie-database.sql"; then
    backup_failed
fi

if [ ! -s "$BACKUP_DIR/mealie-database.sql" ]; then
    backup_failed
fi

echo "Mealie databasebackup succesvol."

# 2. Authentik database back-uppen
echo ""
echo "[2/5] Authentik database back-uppen..."

if ! docker compose exec -T mealie-db \
    pg_dump -U authentik authentik \
    > "$BACKUP_DIR/authentik-database.sql"; then
    backup_failed
fi

if [ ! -s "$BACKUP_DIR/authentik-database.sql" ]; then
    backup_failed
fi

echo "Authentik databasebackup succesvol."

# 2. Applicatiecontainers stoppen
echo ""
echo "[2/4] Applicatiecontainers stoppen..."

if ! docker compose stop changedetection mealie uptime-kuma authentik-server authentik-worker; then
    backup_failed
fi

# 3. Docker-volumes back-uppen
echo ""
echo "[3/4] Docker-volumes back-uppen..."

backup_volume() {
    VOLUME_NAME="$1"
    BACKUP_NAME="$2"

    echo "Back-up maken van $VOLUME_NAME..."

    if ! MSYS_NO_PATHCONV=1 docker run --rm \
        --mount "type=volume,source=$VOLUME_NAME,target=/source,readonly" \
        --mount "type=bind,source=$BACKUP_PATH,target=/backup" \
        alpine \
        tar czf "/backup/$BACKUP_NAME.tar.gz" -C /source .; then
        backup_failed
    fi

    # Controleer of het bestand bestaat en niet leeg is
    if [ ! -s "$BACKUP_DIR/$BACKUP_NAME.tar.gz" ]; then
        backup_failed
    fi

    # Controleer of het archief leesbaar is
    if ! MSYS_NO_PATHCONV=1 docker run --rm \
        --mount "type=bind,source=$BACKUP_PATH,target=/backup,readonly" \
        alpine \
        tar -tzf "/backup/$BACKUP_NAME.tar.gz" > /dev/null; then
        backup_failed
    fi

    echo "Back-up succesvol."
}

backup_volume "devops-project_changedetection-data" "changedetection-data"
backup_volume "devops-project_mealie-data" "mealie-data"
backup_volume "devops-project_uptime-kuma-data" "uptime-kuma-data"
backup_volume "devops-project_authentik-media" "authentik-media"
backup_volume "devops-project_authentik-custom-templates" "authentik-custom-templates"

# 4. Controleren en afsluiten
echo ""
echo "[4/4] Back-ups controleren..."

ls -lh "$BACKUP_DIR"

echo ""
echo "Docker-project afsluiten..."

docker compose down

echo ""
echo "Back-up succesvol en Docker-project afgesloten."
