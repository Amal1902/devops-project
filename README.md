## Back-upstrategie

### Overzicht

Dit project gebruikt een geautomatiseerd back-upscript (`shutdown.sh`) om gegevens veilig te stellen voordat de Docker-omgeving wordt afgesloten.

Het back-upproces wordt handmatig gestart bij het afsluiten van het project.

Voer vanuit de projectmap het volgende commando uit:

```bash
bash shutdown.sh
```

### Welke gegevens worden geback-upt?

Het script maakt een map met een tijdstempel aan in de map `backups/`.

Elke back-up bevat de volgende bestanden:

| Gegevens | Back-upformaat | Beschrijving |
|---|---|---|
| Mealie-database | `.sql` | Export van de PostgreSQL-database |
| Mealie-gegevens | `.tar.gz` | Recepten, afbeeldingen, gebruikersbestanden en applicatiegegevens |
| Changedetection-gegevens | `.tar.gz` | Configuratie en geschiedenis van website-monitoring |
| Uptime Kuma-gegevens | `.tar.gz` | Monitoringdatabase, screenshots en geüploade bestanden |

De PostgreSQL-database wordt geback-upt met behulp van `pg_dump`.

De Docker-volumes worden gecomprimeerd met behulp van een tijdelijke Alpine Linux-container.

Het PostgreSQL-volume wordt niet rechtstreeks gekopieerd, omdat de databasegegevens via een SQL-export worden veiliggesteld.

### Verloop van het back-upproces

Het script voert de volgende stappen uit:

1. Maakt een nieuwe back-upmap met een tijdstempel aan.
2. Exporteert de Mealie PostgreSQL-database.
3. Stopt de applicatiecontainers om wijzigingen tijdens de bestandsback-ups te voorkomen.
4. Maakt gecomprimeerde archieven van de drie applicatievolumes.
5. Controleert of de back-upbestanden bestaan en leesbaar zijn.
6. Sluit de volledige Docker-omgeving af met `docker compose down`.

Wanneer een back-up mislukt, probeert het script de Docker-omgeving opnieuw op te starten.

### Opslag van back-ups

Alle back-ups worden lokaal opgeslagen in de map `backups/`.

Deze map is opgenomen in `.gitignore`, zodat back-upbestanden niet naar Git worden doorgestuurd. Back-ups kunnen namelijk gevoelige applicatiegegevens bevatten.

Het back-upscript zelf wordt wel bijgehouden in Git.

### Herstel en verificatie

De back-upstrategie werd getest door de Mealie SQL-back-up te herstellen in een afzonderlijke tijdelijke PostgreSQL-database.

De herstelde database bevatte 70 tabellen. Hiermee werd aangetoond dat de SQL-back-up succesvol kon worden geïmporteerd.

Daarnaast werden de drie gecomprimeerde Docker-volume-archieven gecontroleerd om te bevestigen dat hun inhoud leesbaar was.

Een volledige hersteltest van de applicatievolumes werd nog niet uitgevoerd.

### Beperkingen

Het back-upscript wordt uitgevoerd wanneer het project handmatig wordt afgesloten.

Er wordt niet automatisch een back-up gemaakt wanneer de computer onverwacht uitvalt, crasht of stroom verliest.

De back-ups worden opgeslagen op dezelfde machine als de Docker-omgeving. Voor bescherming tegen hardwareproblemen of verlies van de machine is daarom een extra externe back-uplocatie aanbevolen.