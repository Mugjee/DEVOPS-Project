# DEVOPS-Project

## Live versie:


- Infopagina: https://laptop.tail6f743b.ts.net
- Vikunja: https://taken.tail6f743b.ts.net
- Uptime Kuma: https://status.tail6f743b.ts.net/status/devops
- Kladblok: https://kladblok.tail6f743b.ts.net
- draw.io: https://drawio.tail6f743b.ts.net

## Diensten
De diensten met een website zijn:

- Infopagina: laptop.<tailnet>.ts.net
- Vikunja: taken.<tailnet>.ts.net
- Uptime Kuma: status.<tailnet>.ts.net
- Kladblok: kladblok.<tailnet>.ts.net
- draw.io: drawio.<tailnet>.ts.net

Er draaien ook nog andere diensten op de achtergrond: Traefik, Authelia, Tailscale (de ts-containers), vikunja-db, vikunja-init en backup.

## Vereisten
- Docker Desktop (met Docker Compose)
- Git
- Tailscale, geïnstalleerd op je computer, en een Tailscale-account
- Een Backblaze B2-account met een bucket

## 1. VOORBEREIDING

Eerst haal je de repo naar je eigen computer:

```bash
git clone https://github.com/Mugjee/DEVOPS-Project.git
```
Tijdens het maken van een Tailscale account moet je een tailnet maken mijn tailnet is tail6f743b overal waar je dat ziet staan moet je veranderen met jou eigen tailnet.

## 2. TAILSCALE VOORBEREIDEN
a: Zet in de DNS-instellingen MagicDNS en HTTPS Certificates aan https://console.tailscale.com/admin/dns .

b: maak voor taken, status, kladblok en drawio hun eigen auth key hou deze TIJDELIJK bij voor volgende stap https://console.tailscale.com/admin/settings/keys .

## 3. JE .env MAKEN
Maak een kopie van het voorbeeldbestand:

```bash
cp .env.example .env
```

Vul daarna in .env alles in:

Bij alles dat begint met AUTHELIA_, VIKUNJA_ en BACKUP_ maak je een wachtwoord. schrijf je wachtwoord van BACKUP_GPG_PASSPHRASE op een papiertje. als je dit kwijt bent kan je een backup niet terugzetten

Je kan dat commando gebruiken:

```bash
docker run --rm authelia/authelia:4.39.28 authelia crypto rand --length 64 --charset alphanumeric
```

Bij alles dat begint met TS_AUTHKEY_ zet je de auth keys uit stap 2.

Bij alles dat begint met B2_ zet je de key van Backblaze.

LOCAL_BACKUP_DIR is een map buiten je repository. Daar komen de lokale back-ups.

zorg ervoor dat je .env in je .gitignore zit zodat je wachtwoorden nooit op github komen.

Verander ook in docker-compose.yml jou backblaze-bucket

```yaml
      AWS_ENDPOINT: s3.eu-central-003.backblazeb2.com
      AWS_S3_BUCKET_NAME: devops-project-backups
```

- AWS_S3_BUCKET_NAME: de naam van jouw bucket. Die zie je op https://secure.backblaze.com/b2_buckets.htm bovenaan bij je bucket.
- AWS_ENDPOINT: staat op dezelfde pagina bij je bucket onder "Endpoint". Neem het over zonder https://.

## 4. Authelia gebruiker maken
maak een hash van het wachtwoord dat je wilt met:

```bash 
docker run --rm -it authelia/authelia:4.39.28 authelia crypto hash generate argon2
```

Daarna maak je een bestand voor de users namelijk services/authelia/users_database.yml die moet ook staan in je .gitignore

verander wel de naam, displaynaam, en email

```yaml
users:
  naam:
    displayname: "Jouw naam"
    password: "de hash die je net gemaakt hebt"
    email: hallo@example.com
```

## 5. STARTEN
```bash
docker compose up -d --build

docker compose ps
```

Ga naar deze link https://console.tailscale.com/admin/machines en zet disable key expiry aan zo moet je de key niet vervangen als de expiry date voorbij is

## 6. FUNNEL VAN LAPTOP AANZETTEN
De homepagina loopt via tailscale deze funnel zet je aan met

```bash
tailscale funnel --bg 80
```

Controleer met:
```bash
tailscale funnel status
```

## 7. APPS INSTELLEN
De eerste keer dat je naar de apps gaat via hun link moet je dit doen:

- Uptime Kuma: maak een beheerder aan, voeg je monitors toe en maak een statuspagina met de naam devops.
- Vikunja: Maak een account aan via powershell zorg dat je in de project map bent als je dat uitvoert.
```bash
docker compose exec vikunja /app/vikunja/vikunja user create -u naam -e naam@example.com
```

daarna kan je gewoon inloggen en ze gebruiken.

## 8. AUTOMATISCHE DEPLOYMENT

Elke push wordt gechecked door github 

om daarvoor te zorgen ga je naar powershell
en maak je daar een taak die elke 5 minuten scripts/deploy.ps1 uitvoert

```powershell
schtasks /Create /TN "DevOps deploy" /SC MINUTE /MO 5 /TR "powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File C:\pad\naar\DEVOPS-Project\scripts\deploy.ps1"
```
Om te kijken wat er gebeurd is doe je:

```powershell
Get-Content deploy.log -Tail 5
```



