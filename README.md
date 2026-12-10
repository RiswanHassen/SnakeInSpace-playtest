# SnakeInSpace — Probespiel

Dieses Repo verteilt nur die **Probespiel-Fassung** von SnakeInSpace (Mechanik-Prototyp, Godot 4.4) samt Anleitung.
Der Quellcode des Spiels ist nicht enthalten. Aktuelle Fassung: **0.3.0-playtest** (2026-12-10).

## Schnellstart

**Windows, ohne Konsole:** [SnakeInSpace-0.3.0-playtest-Setup.exe](https://github.com/RiswanHassen/SnakeInSpace-playtest/releases/download/v0.3.0-playtest/SnakeInSpace-0.3.0-playtest-Setup.exe)
herunterladen und doppelklicken. Der Installer erklärt, was er tut, prüft die SHA-256-Prüfsumme der Spieldatei, prüft den
Vulkan-Treiber (und bietet an, die Treiberseite zu öffnen), legt Verknüpfungen an und startet das Spiel. Keine
Administratorrechte. Windows SmartScreen warnt bei unsignierten Programmen: „Weitere Informationen“ → „Trotzdem ausführen“.

**Mit Konsole:** ein Befehl lädt das Paket, prüft die Prüfsumme, prüft die Voraussetzungen und startet das Spiel.

**Linux** (Terminal):
```bash
curl -fsSL https://raw.githubusercontent.com/RiswanHassen/SnakeInSpace-playtest/main/install.sh | bash
```

**Windows** (PowerShell):
```powershell
irm https://raw.githubusercontent.com/RiswanHassen/SnakeInSpace-playtest/main/install.ps1 | iex
```

Lieber von Hand? Die Pakete liegen unter [Releases](https://github.com/RiswanHassen/SnakeInSpace-playtest/releases):
Zip für Windows, Tarball für Linux, dazu `SHA256SUMS.txt`. Entpacken, `start.ps1` bzw. `start.sh` ausführen oder
direkt `SnakeInSpace.exe` / `SnakeInSpace.x86_64` starten.

Was die Startskripte tun: unter Linux prüfen sie 64 Bit, Vulkan-Treiber und fehlende Bibliotheken und installieren
nur nach Rückfrage per `apt`/`dnf` nach; unter Windows prüfen sie 64 Bit und Vulkan und nennen bei Bedarf die
Treiberquelle. Nichts wird ohne Nachfrage installiert.

## Was ist neu in 0.3.0

- Das Ruckeln bei langen Spuren ist weg (Spur-Datenhaltung neu, Kosten je Tick unabhängig von der Länge).
- Spur wächst 100 m je Ring bis Ring 6, danach Verdopplung bis zum Deckel; Tempo höher und schneller steigend; Arena 450 m.
- Startbildschirm: `←`/`→` Arena-Radius, `1`–`3` Leistungsprofil, `P` Leistungstest, der den Rechner misst und das Profil wählt.
- Ringe spawnen um das Geschehen und werden mehr; Marker für alle Ringe; Nachbrenner auf `Tab`; Maus schneller.

## Lizenz

RH-NC-1.0 (`LICENSE`, englische Fassung `LICENSE.en` unverbindlich): nicht-kommerzielle Nutzung frei unter Namensnennung,
kommerzielle Nutzung lizenzpflichtig. Für ein Probespiel heißt das: spielen, weitergeben, Feedback geben — alles frei.

---

# Anleitung

Prototyp-Fassung **0.3.0-playtest** (Stand 2026-12-08). Kein Installer nötig: entpacken, starten.
Es handelt sich um einen Mechanik-Prototyp ohne Ton und ohne Optionsmenü.

## Starten

| System | Datei | Hinweis |
|---|---|---|
| Windows 10/11 (64 Bit) | `SnakeInSpace.exe` | Beim ersten Start fragt Windows ggf. nach („unbekannter Herausgeber“): „Weitere Informationen“ → „Trotzdem ausführen“. |
| Linux (64 Bit) | `SnakeInSpace.x86_64` | Einmal ausführbar machen: `chmod +x SnakeInSpace.x86_64`, dann starten. |

Voraussetzung: eine Grafikkarte mit **Vulkan** (alles ab etwa 2016, aktuelle Treiber). Startet das Spiel nicht,
bitte Grafiktreiber aktualisieren und die Fehlermeldung mitschicken.

Beenden: `ESC` auf dem Startbildschirm, sonst `Alt+F4`.

## Das Spiel in drei Sätzen

Du fliegst eine Schlange durch eine kugelförmige Arena um eine Sonne. Jeder eingesammelte Ring verdoppelt die Länge
deiner Plasmaspur. Die Spur tötet dich und den Bot, die Sonne tötet, alles Rote tötet. Gewonnen hast du, wenn der Bot
in eine Spur fliegt, bevor du es tust („Last Snake Standing“).

## Steuerung

| Taste | Wirkung |
|---|---|
| Maus | Steuern (Freelancer-Stil: Schiff dreht zum Mauszeiger) |
| `Q` / `E` | Rollen |
| `Shift` / `Strg` | Schub hoch / runter |
| `Tab` | **Nachbrenner** (Balken unten: lädt 6 s, brennt 2 s, dreifaches Tempo) |
| `C` | Kamera wechseln (Verfolger / Cockpit) |
| `O` + `1`–`5` | Bot mit Schwierigkeit 1–5 hinzufügen (max. 3) |
| `+` / `-` | Mausempfindlichkeit (wird gespeichert) |
| `I` | Y-Achse umkehren |
| `F1` | Tastenliste ein/aus |
| `ESC` | Maus freigeben / einfangen; auf dem Startbildschirm: Beenden |
| `ENTER` / `ESC` | Nach Rundenende: nächste Runde / Hauptmenü |

Der gelbe Marker im Bild zeigt den nächsten Ring (Raute = im Bild, Pfeil am Rand = außerhalb) mit Abstand in Metern.
Rot heißt: der Ring explodiert in unter 3 Sekunden.

## Worauf wir Feedback brauchen

1. **Maus:** zu träge, zu nervös, genau richtig? (Wert über `+`/`-` ändern, der aktuelle wird eingeblendet.)
2. **Killzone:** fühlt sich der Tod an einer Spur fair an, oder „ich habe sie gar nicht berührt“?
3. **Ring-Explosion:** ist der rote Blast lesbar, sind die Splitter-Spuren erkennbar?
4. **Nachbrenner:** Laden 6 s / Brennen 2 s / Faktor 3 — zu stark, zu schwach?
5. **Ringe:** spawnen sie zu nah, zu weit, zu viele?
6. **Bots:** zu leicht, zu schwer (Standard ist Stufe 3)?
7. Alles, was komisch aussieht oder abstürzt — bitte mit Bildschirmfoto und Betriebssystem.

Rückmeldung an: riswanhassen@proton.me

## Bekannte Grenzen dieser Fassung

- Kein Ton, kein Optionsmenü (Tasten nur über die Liste oben), keine Bestenliste.
- Keine Gamepad-Steuerung, kein Mehrspieler.
- `D` auf dem Startbildschirm öffnet eine Debug-Umgebung (unsterblich, Singularitäten mit `G`). Nicht Teil des Spiels.
- Einstellungen liegen unter Windows in `%APPDATA%\Godot\app_userdata\SnakeInSpace\`, unter Linux in
  `~/.local/share/godot/app_userdata/SnakeInSpace/`. Löschen setzt sie zurück.
