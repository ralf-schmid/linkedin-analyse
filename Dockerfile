FROM python:3.12-slim

# Arbeitsverzeichnis
WORKDIR /srv

# Debian-Sicherheitsupdates einspielen, damit das Image nicht nur so aktuell
# ist wie das zuletzt gezogene Basis-Image.
RUN apt-get update && apt-get upgrade -y && rm -rf /var/lib/apt/lists/*

# pip bringt ein eigenes certifi mit (pip/_vendor/certifi); Versionen bis
# 2026.10.18 enthalten kompromittierte emSign-Roots (CVE-2026-144304).
RUN pip install --no-cache-dir --upgrade "pip>=26.3" "certifi>=2026.10.19"

# Dependencies installieren (Layer-Caching: requirements zuerst)
COPY requirements.txt .
# pip danach entfernen: zur Laufzeit unnoetig, vendort ein altes setuptools (CVE-2025-47273)
RUN pip install --no-cache-dir -r requirements.txt \
    && pip uninstall -y pip

# Anwendungscode kopieren
COPY app/ ./app/

# Output-Verzeichnis für CLI-Modus
RUN mkdir -p /output

# Port freigeben
EXPOSE 8080

# Standard: Web-Server starten
# Für CLI-Modus: docker run --rm ... python -m app.main analyze --keywords "..." --output /output/report.html
CMD ["python", "-m", "app.main", "serve"]
