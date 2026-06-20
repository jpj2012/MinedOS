# MinedOS – Eigenes Betriebssystem für OpenComputers

Ein eigenes Betriebssystem für die Minecraft-Mod OpenComputers, komplett
ohne OpenOS – nur die rohe `component`/`computer`-API wird genutzt. Hat
eine grafische, anklickbare Oberfläche (zeichenbasiert) mit Apps,
inklusive einem **Bot Manager** zum Konfigurieren, Bespielen und
Fernsteuern von Robotern und Drohnen.

## Architektur / Dateien

- `eeprom_boot.lua` – Bootloader, wird auf die EEPROM geflasht
- `init.lua` – Kernel: Bildschirm, Tastatur, Dateisystem, Internet,
  startet danach `launcher.lua`
- `launcher.lua` – Startbildschirm mit anklickbaren App-Icons
- `lib/gui.lua` – Widget-Bibliothek (Button, Liste, Tableiste)
- `apps/botmanager.lua` – die Bot-Manager-App
- `data/bots.lua` – Katalog der Bot-/Drohnen-Vorlagen (erweiterbar)
- `data/paired.txt` – wird automatisch angelegt, speichert bespielte
  fernsteuerbare Bots samt Frequenz
- `bin/shell.lua` – klassisches Text-Terminal als zusätzliche App
- `installer.lua` – lädt alle Dateien per Internetkarte von GitHub und
  flasht die EEPROM automatisch

## Installation per wget (von GitHub)

1. Lade dir alle Dateien aus diesem Ordner in ein **eigenes GitHub-Repo**
   hoch, mit genau dieser Ordnerstruktur (`lib/`, `apps/`, `data/` als
   Unterordner).
2. Baue einen Computer (Tier 2 empfohlen wegen GUI), mit GPU, Bildschirm,
   Tastatur, **Internetkarte**, Diskette/Festplatte als Datenträger.
3. Boote ihn einmalig mit der normalen OpenOS-Diskette (liegt dem
   Computer standardmäßig bei).
4. Lade und starte den Installer in OpenOS:
   ```
   wget -f https://raw.githubusercontent.com/DeinUser/DeinRepo/main/installer.lua /tmp/installer.lua
   /tmp/installer.lua https://raw.githubusercontent.com/DeinUser/DeinRepo/main
   ```
5. Der Installer lädt alle Dateien herunter, speichert sie an der
   richtigen Stelle und flasht automatisch die EEPROM (markiert sie mit
   dem Label "MinedOS").
6. `reboot` eingeben – MinedOS startet mit grafischer Oberfläche.

Tipp: Wenn du den Code in den Dateien änderst, einfach erneut pushen und
den Installer noch einmal ausführen – er überschreibt die alten Dateien.

## Bot Manager – Bedienung

Die App hat drei Tabs oben:

**Katalog** – Liste aller Bot-/Drohnen-Vorlagen anklicken, rechts werden
Mindest-Tier, benötigte Komponenten, Beschreibung und ob der Bot
fernsteuerbar ist angezeigt.

**Konfiguration** – zeigt die zur Vorlage gehörenden Koordinaten/Werte
(z. B. Basis-Position, Abbaubereich) mit Button zum Bearbeiten, sowie den
Button "Auf EEPROM bespielen".

**Bespielen einer EEPROM (ohne Adapter-Block):**
1. Computer-Case öffnen, die eigene Boot-EEPROM herausnehmen (der
   Computer läuft währenddessen normal weiter, der Code ist schon
   geladen).
2. Eine leere EEPROM einlegen.
3. Im Konfiguration-Tab auf "Auf EEPROM bespielen" klicken, Namen
   vergeben – fertig.
4. Bespielte EEPROM entnehmen und in den Roboter/die Drohne einbauen,
   danach die eigene Boot-EEPROM wieder in den MinedOS-Computer einlegen.

Zur Sicherheit erkennt der Bot Manager an dem EEPROM-Label "MinedOS",
falls aus Versehen noch die eigene Boot-EEPROM eingelegt ist, und
verweigert dann das Bespielen.

**Steuerung** – listet alle bisher bespielten fernsteuerbaren Bots samt
automatisch vergebener Frequenz (Port der Wireless Network Card). Bot
anklicken, danach per Richtungstasten (Vor/Zurück/Links/Rechts/Hoch/
Runter/Stopp) steuern. Voraussetzung: Der MinedOS-Computer braucht dafür
selbst eine Wireless Network Card.

## Hardware-Voraussetzungen je nach Anwendungsfall

- MinedOS-Computer: GPU + Bildschirm + Tastatur (für die GUI),
  Internetkarte (für `get`/`getrun`/Installer), Wireless Network Card
  (nur für den Steuerung-Tab nötig)
- Roboter/Drohne je nach Vorlage: siehe Komponentenliste im Katalog-Tab,
  bei Fernsteuerung zusätzlich eine Wireless Network Card

## Bekannte Einschränkungen

- Nur ASCII-Zeichen werden in der Tastatureingabe unterstützt (keine
  Umlaute).
- Kein echtes Multitasking – immer eine App gleichzeitig im Vordergrund,
  mit "Beenden"-Button zurück zum Launcher.
- Die Mining-/Farm-Logik in den Bot-Vorlagen ist ein funktionierendes
  Grundgerüst mit TODO-Markierungen – die eigentliche Abbau-/
  Erntelogik musst du je nach Bedarf noch ergänzen.
- Texte werden nicht automatisch umgebrochen, längere Beschreibungen
  werden auf eine Zeile gekürzt.

## Erweiterungsideen

- Eigene Bot-Vorlagen in `data/bots.lua` ergänzen (gleiche Struktur wie
  die vorhandenen Einträge kopieren)
- Weitere Apps im Launcher ergänzen (`apps/` einfach um weitere Dateien
  nach dem `return { run = function() ... end }`-Schema erweitern)
- Patrouillenlogik für die Wächter-Drohne ergänzen, die automatisch
  läuft, solange keine Fernsteuerung aktiv ist
- Redstone-Komponente einbauen für Redstone-gesteuerte Bots
