# Einkaufsplaner

Web-App zum Planen von Mahlzeiten, Kalorien und Einkäufen. Läuft im Browser und lässt sich auf dem iPhone zum Home-Bildschirm hinzufügen. Alle Daten bleiben auf dem eigenen Gerät, es gibt keinen Server.

## Aufbau

- `index.html`: die ganze App
- `sw.js`, `manifest.json`: Offline-Start und Installation
- `bls.json`: Nährwerte aus dem Bundeslebensmittelschlüssel (`bls.js` ist derselbe Inhalt für den Start per Doppelklick)
- `icons/icon.svg`: Vorlage für alle Icons, danach `ruby werkzeug/icons.rb`
- `werkzeug/veroeffentlichen.rb`: lädt eine neue Version hoch

## Quellen

- Bundeslebensmittelschlüssel 4.0, Max Rubner-Institut, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/deed.de), DOI [10.25826/Data20251217-134202-0](https://doi.org/10.25826/Data20251217-134202-0). Werte gerundet, Auswahl der Nährstoffe gekürzt.
- Markenprodukte: [Open Food Facts](https://de.openfoodfacts.org), Open Database License
- Barcode-Scanner: [ZXing](https://github.com/zxing-js/library) 0.21.3, Apache License 2.0 (`lib/zxing-LICENSE.txt`)
