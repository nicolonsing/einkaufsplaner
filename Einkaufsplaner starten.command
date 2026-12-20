#!/bin/bash
# Startet den Einkaufsplaner unter http://localhost:8000 (nur auf diesem Mac erreichbar).
# Dieses Fenster offen lassen; zum Beenden schließen oder Ctrl+C drücken.
cd "$(dirname "$0")" || exit 1
if curl -s -m 2 http://localhost:8000/ | grep -q "<title>Einkaufsplaner</title>"; then open http://localhost:8000/; exit 0; fi
(sleep 1.5; open http://localhost:8000/) &
exec /usr/bin/ruby -run -e httpd . -p 8000 -b localhost
