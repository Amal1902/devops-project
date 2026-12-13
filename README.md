# DevOps Self-Hosted Project

## 1. Projectoverzicht

Dit project bestaat uit een self-hosted omgeving die met Docker Compose wordt beheerd. De omgeving draait op eigen hardware en bevat verschillende applicaties voor dagelijks gebruik, monitoring, websitebeheer en IT-hulpmiddelen.

De infrastructuur maakt gebruik van Traefik als reverse proxy. Publieke diensten zijn bereikbaar via HTTPS met behulp van Tailscale Funnel. Authentik wordt gebruikt voor centrale authenticatie.

Het project bevat ook een eigen ontwikkelde website, Safezone, en een statische informatiepagina over de infrastructuur.

### Doelstellingen

- Een self-hosted omgeving opzetten met Docker.
- Verschillende applicaties beheren via Docker Compose.
- Publieke diensten bereikbaar maken via HTTPS.
- Publieke toegang beveiligen met centrale authenticatie.
- Een eigen applicatie ontwikkelen en hosten.
- Een database gebruiken voor applicatiegegevens.
- Monitoring voorzien.
- Een back-upstrategie implementeren.
- De infrastructuur documenteren en beheren met Git.
- Deployment automatiseren via GitHub Actions.

## 2. Gebruikte technologieën

| Technologie | Functie |
|---|---|
| Docker | Containerisatie |
| Docker Compose | Beheer van containers en diensten |
| Traefik | Reverse proxy en routering |
| Tailscale Funnel | Publieke HTTPS-toegang |
| Authentik | Centrale authenticatie |
| PostgreSQL | Relationele database |
| Nginx | Webserver voor statische websites |
| Uptime Kuma | Monitoring |
| Git | Versiebeheer |
| GitHub Actions | CI/CD en automatisering |
| PowerShell | Automatisering van deployments |

## 3. Architectuur en containers

De omgeving bestaat uit 12 containers.

| Container | Functie |
|---|---|
| traefik | Reverse proxy en routering |
| socket-proxy | Beperkte toegang tot de Docker API |
| safezone | Eigen ontwikkelde website |
| mealie | Receptenbeheer |
| mealie-db | PostgreSQL-database voor Mealie en Authentik |
| uptime-kuma | Monitoring |
| it-tools | Online IT-hulpmiddelen |
| homepage | Centraal dashboard |
| setup-info | Statische informatiepagina over het project |
| changedetection | Monitoring van wijzigingen op websites |
| authentik-server | Authenticatieserver |
| authentik-worker | Achtergrondtaken van Authentik |

De containers worden beheerd via `compose.yaml`.

## 4. Netwerkstructuur

Het project gebruikt drie afzonderlijke Docker-netwerken.

### Proxy-netwerk

Het netwerk `proxy` verbindt Traefik met de applicaties die via de reverse proxy bereikbaar moeten zijn.

### Backend-netwerk

Het netwerk `backend` wordt gebruikt voor interne communicatie tussen Mealie, PostgreSQL en Authentik.

De PostgreSQL-container heeft geen gepubliceerde hostpoort en is uitsluitend via het interne Docker-netwerk bereikbaar.

### Docker API-netwerk

Het netwerk `docker-api` verbindt Traefik met de Socket Proxy.

De Socket Proxy beperkt de toegang tot de Docker API. Hierdoor hoeft Traefik niet rechtstreeks over de volledige Docker Socket te beschikken.

## 5. Publieke toegang en HTTPS

Publieke toegang wordt geregeld via Tailscale Funnel.

De externe HTTPS-verbinding wordt doorgestuurd naar Traefik op de lokale computer.

Publieke basis-URL:

https://devops-server.tail5af06f.ts.net

### Publieke diensten

| Dienst | Publieke URL |
|---|---|
| Mealie | `/` |
| Safezone | `/safezone/` |
| IT-Tools | `/it-tools/` |
| Changedetection | `/changedetection/` |
| Setup-info | `/setup/` |
| Authentik | `/auth/` |

Traefik gebruikt host- en padgebaseerde routering om aanvragen naar de juiste containers door te sturen.

## 6. Authenticatie en beveiliging

Authentik wordt gebruikt als centrale authenticatieoplossing.

De publieke applicaties zijn beveiligd via Forward Authentication. Traefik controleert bij een aanvraag eerst of de gebruiker aangemeld is bij Authentik.

Wanneer een gebruiker niet aangemeld is, wordt die doorgestuurd naar de Authentik-loginpagina. Na een succesvolle aanmelding krijgt de gebruiker toegang tot de gevraagde dienst.

De volgende publieke diensten zijn beveiligd:

- Mealie
- Safezone
- IT-Tools
- Changedetection
- Setup-info

Homepage en Uptime Kuma zijn uitsluitend lokaal bereikbaar en worden niet publiek gepubliceerd.

### Aanvullende beveiligingsmaatregelen

- Geheimen en wachtwoorden worden opgeslagen in `.env`.
- `.env` is opgenomen in `.gitignore`.
- Back-upbestanden worden niet naar Git doorgestuurd.
- PostgreSQL heeft geen publiek toegankelijke poort.
- Docker API-toegang wordt beperkt via Socket Proxy.
- De Docker-netwerken zijn opgesplitst volgens hun functie.
- Traefik is de centrale toegangspoort voor de applicaties.

## 7. Eigen applicatie

Safezone is de eigen ontwikkelde website binnen dit project.

De website wordt gebouwd via een Dockerfile op basis van `nginx:alpine`.

De statische bestanden uit de map `Safezone/` worden tijdens het bouwen gekopieerd naar de Nginx-webserver.

Traefik zorgt ervoor dat Safezone via de publieke URL `/safezone/` bereikbaar is.

## 8. Database

Mealie gebruikt PostgreSQL als database voor het opslaan van applicatiegegevens.

De database draait in een afzonderlijke container (`mealie-db`) en is niet rechtstreeks bereikbaar vanaf het publieke internet.

Authentik gebruikt eveneens PostgreSQL, maar beschikt over een afzonderlijke database binnen dezelfde PostgreSQL-container.

Hierdoor blijven de gegevens van beide applicaties logisch gescheiden. De databasegebruiker en database van Authentik zijn afzonderlijk aangemaakt.

## 9. Monitoring

Uptime Kuma wordt gebruikt om de beschikbaarheid van verschillende applicaties te controleren.

De monitoring gebeurt via interne Docker-adressen. Hierdoor hoeven de applicaties niet via hun publieke URL gecontroleerd te worden.

Uptime Kuma is alleen lokaal bereikbaar via:

`http://uptime.localhost:8081`

De monitoringgegevens worden persistent opgeslagen in een Docker-volume.

## 10. Installatie en configuratie

### Vereisten

Voor het opzetten van dit project zijn de volgende onderdelen nodig:

- Een Windows-computer die als host kan blijven draaien.
- Docker Desktop met Docker Compose.
- Git.
- Een GitHub-account en toegang tot de projectrepository.
- Tailscale voor publieke HTTPS-toegang.
- Een actieve internetverbinding.

### Projectbestanden ophalen

Clone de GitHub-repository en open de projectmap:

```bash
git clone <GITHUB_REPOSITORY_URL>
cd devops-project
```

### Omgevingsvariabelen configureren

Maak een lokaal `.env`-bestand op basis van het voorbeeldbestand:

```bash
cp .env.example .env
```

Open `.env` en vul de vereiste waarden in.

De volgende gegevens moeten worden geconfigureerd:

- `POSTGRES_PASSWORD`: wachtwoord voor de PostgreSQL-gebruiker van Mealie.
- `AUTHENTIK_POSTGRESQL__PASSWORD`: wachtwoord voor de afzonderlijke Authentik-databasegebruiker.
- `AUTHENTIK_SECRET_KEY`: geheime sleutel voor Authentik.
- De overige database- en URL-instellingen moeten overeenkomen met de configuratie van het project.

Gebruik sterke, unieke wachtwoorden. Het wachtwoord van de Authentik-databasegebruiker moet overeenkomen met het wachtwoord dat voor die PostgreSQL-gebruiker is ingesteld.

Genereer voor een nieuwe installatie een willekeurige Authentik-secret key. Gebruik nooit de voorbeeldwaarden uit `.env.example` als echte geheimen.

**Belangrijk:** `.env` bevat gevoelige gegevens en mag niet naar Git of GitHub worden doorgestuurd.

### Eerste databaseconfiguratie

Bij een volledig nieuwe installatie moet ook de afzonderlijke database en gebruiker voor Authentik in PostgreSQL worden aangemaakt.

Start eerst de PostgreSQL-container:

```bash
docker compose up -d mealie-db
```

Open daarna een PostgreSQL-sessie:

```bash
docker compose exec mealie-db psql -U mealie -d mealie
```

Maak de Authentik-gebruiker en database aan. Vervang de voorbeeldwaarde door hetzelfde wachtwoord dat in `.env` bij `AUTHENTIK_POSTGRESQL__PASSWORD` staat:

```sql
CREATE ROLE authentik LOGIN PASSWORD 'VUL_HIER_HET_AUTHENTIK_DATABASEWACHTWOORD_IN';
CREATE DATABASE authentik OWNER authentik;
```

Verlaat PostgreSQL:

```sql
\q
```

Deze eenmalige databaseaanmaak is alleen nodig bij een nieuwe PostgreSQL-installatie. Bij een bestaande database met de Authentik-database en gebruiker moet dit niet opnieuw worden uitgevoerd.

### Project starten

Start alle containers vanuit de projectmap:

```bash
docker compose up -d --build
```

Controleer de status:

```bash
docker compose ps
```

De containers moeten actief zijn voordat de applicaties kunnen worden gebruikt.

### Tailscale Funnel activeren

Tailscale moet geïnstalleerd zijn en aangemeld zijn op de hostcomputer.

Activeer Funnel zodat de lokale Traefik-poort publiek via HTTPS bereikbaar wordt:

```powershell
tailscale funnel --bg 8081
```

De computer moet aanstaan en verbonden blijven met Tailscale om de publieke diensten beschikbaar te houden.

### Lokale toegang

De lokale diensten zijn bereikbaar via:

| Dienst | Lokale URL |
|---|---|
| Homepage | `http://homepage.localhost:8081` |
| Uptime Kuma | `http://uptime.localhost:8081` |
| Mealie | `http://mealie.localhost:8081` |
| IT-Tools | `http://it-tools.localhost:8081` |
| Safezone | `http://safezone.localhost:8081` |
| Changedetection | `http://changedetection.localhost:8081` |
| Setup-info | `http://setup.localhost:8081` |

## 11. Opstarten en afsluiten

### Project opstarten

Ga naar de projectmap en voer het volgende commando uit:

```bash
docker compose up -d
```

Controleer de status met:

```bash
docker compose ps
```

### Project afsluiten

Gebruik het back-upscript om eerst de gegevens veilig te stellen en daarna het project af te sluiten:

```bash
bash shutdown.sh
```

Dit script maakt eerst een back-up en sluit vervolgens de Docker-omgeving af.

## 12. Back-upstrategie

### Overzicht

Dit project gebruikt een back-upscript (`shutdown.sh`) om gegevens veilig te stellen voordat de Docker-omgeving wordt afgesloten.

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
| Authentik-database | `.sql` | Export van de PostgreSQL-database |
| Mealie-gegevens | `.tar.gz` | Recepten, afbeeldingen en applicatiegegevens |
| Changedetection-gegevens | `.tar.gz` | Configuratie en monitoringgeschiedenis |
| Uptime Kuma-gegevens | `.tar.gz` | Monitoringdatabase en applicatiegegevens |
| Authentik-media | `.tar.gz` | Media en bestanden van Authentik |
| Authentik-custom-templates | `.tar.gz` | Aangepaste templates van Authentik |

De PostgreSQL-databases worden afzonderlijk geback-upt met behulp van `pg_dump`.

De Docker-volumes worden gecomprimeerd met behulp van een tijdelijke Alpine Linux-container.

Het PostgreSQL-volume wordt niet rechtstreeks gekopieerd, omdat de databasegegevens via SQL-exporten worden veiliggesteld.

### Verloop van het back-upproces

Het script voert de volgende stappen uit:

1. Maakt een nieuwe back-upmap met een tijdstempel aan.
2. Exporteert de Mealie PostgreSQL-database.
3. Exporteert de Authentik PostgreSQL-database.
4. Stopt de applicatiecontainers, waaronder Mealie, Changedetection, Uptime Kuma en Authentik.
5. Maakt gecomprimeerde archieven van de vijf Docker-volumes.
6. Controleert of de back-upbestanden bestaan, niet leeg zijn en leesbaar zijn.
7. Sluit de volledige Docker-omgeving af met `docker compose down`.

Wanneer een back-up mislukt, probeert het script de Docker-omgeving opnieuw op te starten.

### Opslag van back-ups

Alle back-ups worden lokaal opgeslagen in de map `backups/`.

Deze map is opgenomen in `.gitignore`, zodat back-upbestanden niet naar Git worden doorgestuurd. Back-ups kunnen namelijk gevoelige applicatiegegevens bevatten.

Het back-upscript zelf wordt wel bijgehouden in Git.

### Herstel en verificatie

De back-upstrategie werd getest door de Mealie SQL-back-up te herstellen in een afzonderlijke tijdelijke PostgreSQL-database.

De herstelde database bevatte 70 tabellen. Hiermee werd aangetoond dat de SQL-back-up succesvol kon worden geïmporteerd.

Daarnaast werden de gecomprimeerde Docker-volume-archieven gecontroleerd om te bevestigen dat hun inhoud leesbaar was.

Ook de Authentik-database en de twee Authentik-volumes zijn toegevoegd aan het back-upproces. De volledige herstelprocedure van Authentik en de applicatievolumes werd nog niet getest.

### Beperkingen

Het back-upscript wordt uitgevoerd wanneer het project handmatig wordt afgesloten.

Er wordt niet automatisch een back-up gemaakt wanneer de computer onverwacht uitvalt, crasht of stroom verliest.

De back-ups worden opgeslagen op dezelfde machine als de Docker-omgeving. Voor bescherming tegen hardwareproblemen of verlies van de machine is daarom een extra externe back-uplocatie aanbevolen.

## 13. Git en versiebeheer

Git wordt gebruikt om de configuratie en scripts van het project bij te houden.

Wijzigingen worden stapsgewijs opgeslagen met commits. Hierdoor kan de evolutie van de infrastructuur worden opgevolgd.

Gevoelige gegevens en back-ups worden uitgesloten via `.gitignore`.

Belangrijke projectbestanden zijn:

- `compose.yaml`: configuratie van de Docker-containers.
- `Dockerfile`: bouwconfiguratie voor Safezone.
- `shutdown.sh`: back-up- en afsluitscript.
- `deploy.ps1`: PowerShell-script voor automatische deployment.
- `.env`: lokale omgevingsvariabelen en geheimen; niet opgenomen in Git.
- `.env.example`: voorbeeldbestand met de vereiste omgevingsvariabelen.
- `.gitignore`: bestanden die niet naar Git mogen worden doorgestuurd.
- `Safezone/`: bestanden van de eigen website.
- `setup-info/`: statische informatiepagina.
- `homepage/`: configuratie van het dashboard.
- `backups/`: lokaal opgeslagen back-ups.
- `.github/workflows/`: configuratie van de GitHub Actions-workflows.

## 14. CI/CD en automatische deployment

Voor de automatisering van het project wordt GitHub Actions gebruikt.

De CI/CD-configuratie bestaat uit twee workflows en een PowerShell-deploymentscript.

### GitHub Actions-workflows

Er zijn twee workflows aanwezig in `.github/workflows/`.

**docker-check.yml**

Deze workflow controleert automatisch de Docker Compose-configuratie.

De workflow wordt uitgevoerd bij:
- Een push naar de branch `main`.
- Een pull request naar de branch `main`.

De controle gebeurt op een GitHub-hosted runner met Ubuntu.

Met het commando `docker compose config -q` wordt gecontroleerd of de Compose-configuratie geldig is.

**deploy.yml**

Deze workflow verzorgt de automatische deployment.

De workflow wordt gestart wanneer nieuwe code naar de branch `main` wordt gepusht.

De deployment wordt uitgevoerd op een self-hosted Windows-runner op dezelfde computer waarop Docker Desktop en het project draaien.

### Self-hosted runner

De self-hosted runner verbindt GitHub Actions met de eigen Windows-computer.

Hierdoor kunnen deploymentopdrachten rechtstreeks op de machine worden uitgevoerd waarop de Docker-containers draaien.

De runner moet actief zijn en de computer moet beschikbaar zijn om automatische deployments uit te voeren.

### Deploymentproces

Het PowerShell-script `deploy.ps1` voert de deployment uit.

Het script voert de volgende stappen uit:

1. Gaat naar de projectmap.
2. Haalt de nieuwste code op met `git pull origin main`.
3. Controleert de Docker Compose-configuratie met `docker compose config -q`.
4. Bouwt en start de containers met `docker compose up -d --build`.

De bestaande Docker-volumes en het lokale `.env`-bestand blijven behouden.

### Voordelen van de automatisering

- Minder handmatige deploymentstappen.
- Automatische validatie van de Docker Compose-configuratie.
- Herhaalbare deployments via GitHub Actions.
- Deployment op de eigen hardware.
- Duidelijke feedback via de uitvoeringsstatus van GitHub Actions.
- Betere onderhoudbaarheid van de infrastructuur.

## 15. Evaluatie en toegang

De publieke omgeving is bereikbaar via:

**Project-URL:**  
https://devops-server.tail5af06f.ts.net


