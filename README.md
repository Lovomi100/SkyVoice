# SkyVoice für macOS

Mit **F13** startest du den Sprachmodus von ChatGPT Skydive aus jeder App. Ein zweiter Druck beendet die Sitzung und kann laufende Aufgaben abbrechen. SkyVoice ist ein unabhängiges Hilfsprogramm.

**[SkyVoice 1.1 für Apple Silicon herunterladen](https://github.com/Lovomi100/SkyVoice/releases/download/v1.1/SkyVoice-1.1-macOS-arm64.zip)** · [Alle Versionen](https://github.com/Lovomi100/SkyVoice/releases)

## Voraussetzungen

Du brauchst einen Mac mit Apple Silicon, macOS 26 oder neuer und die ChatGPT-App unter `/Applications/ChatGPT.app`. [Skydive](https://help.openai.com/de-de/articles/20001745-using-skydive-on-your-mac) muss für dein Konto verfügbar und bereits eingerichtet sein. SkyVoice verwendet die englischen Menübefehle „Session“, „Start Voice“ und „Stop Voice“. Änderungen an diesem Menü können die Steuerung beeinträchtigen.

## Einrichtung

1. Entpacke die ZIP-Datei und verschiebe SkyVoice.app nach Programme.
2. Öffne SkyVoice. Die App ist lokal signiert und nicht von Apple notarisiert. macOS kann den Start blockieren. Alternativ kannst du den Quellcode prüfen und die App selbst bauen.
3. Erlaube SkyVoice unter **Systemeinstellungen → Datenschutz & Sicherheit → Bedienungshilfen** den Zugriff. Diese Berechtigung ermöglicht die Steuerung von Mac-Oberflächen. SkyVoice verwendet sie für das Skydive-Menü.
4. Drücke F13 und warte, bis Skydive zuhört. Drücke nochmals F13 zum Beenden. Hat deine Tastatur kein F13, wähle im Menüleistensymbol unter **Taste auswählen** eine freie Funktionstaste.

## Einstellungen und Datenschutz

Das orange Symbol zeigt den von Skydive gemeldeten Sprachmodus. Bei einer Warnung kontrolliere das Mikrofon direkt in Skydive. Allein das Beenden von SkyVoice beendet keine laufende Skydive-Sitzung.

Über die Menüleiste kannst du den Anmeldestart und einen Timer für 5, 10, 15 oder 30 Minuten aktivieren. Der Timer ist standardmäßig aus. Er gilt für über SkyVoice gestartete Sitzungen und setzt voraus, dass die App läuft und der Mac wach ist.

SkyVoice registriert die ausgewählte Funktionstaste, zeichnet selbst keinen Ton auf und baut keine eigenen Netzwerkverbindungen auf. Für Skydive gelten die Einstellungen und Nutzungslimits deines ChatGPT-Kontos.

## Selbst bauen

Öffne das Projektverzeichnis auf einem Apple-Silicon-Mac mit Xcode oder den Command Line Tools und einem passenden macOS-SDK. Führe `bash build.sh` aus. Das Skript erzeugt die lokal signierte App als ZIP im Projektverzeichnis.
