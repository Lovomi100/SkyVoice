# SkyVoice für macOS

Mit **F13** startest du den Sprachmodus von ChatGPT Skydive aus jeder App. Ein zweiter Druck beendet die Sitzung und kann laufende Aufgaben abbrechen. SkyVoice ist ein unabhängiges Hilfsprogramm.

**[SkyVoice 1.2 als DMG herunterladen](https://raw.githubusercontent.com/Lovomi100/SkyVoice/main/SkyVoice-1.2-macOS-arm64.dmg)** · [ZIP als Alternative](https://raw.githubusercontent.com/Lovomi100/SkyVoice/main/SkyVoice-1.2-macOS-arm64.zip) · [Alle Versionen](https://github.com/Lovomi100/SkyVoice/releases)

## Voraussetzungen

Du brauchst einen Mac mit Apple Silicon, macOS 26 oder neuer und die ChatGPT-App unter `/Applications/ChatGPT.app`. [Skydive](https://help.openai.com/de-de/articles/20001745-using-skydive-on-your-mac) muss für dein Konto verfügbar und bereits eingerichtet sein. SkyVoice verwendet die englischen Menübefehle „Session“, „Start Voice“ und „Stop Voice“. Änderungen an diesem Menü können die Steuerung beeinträchtigen.

## Einrichtung

1. Öffne die DMG und ziehe SkyVoice.app auf „Programme“. Wirf das Volume anschließend aus. Bei der ZIP-Datei entpackst du das Archiv und verschiebst die App nach Programme.
2. Öffne SkyVoice. Die App ist lokal signiert und nicht von Apple notarisiert. macOS kann den Start blockieren. Alternativ kannst du den Quellcode prüfen und die App selbst bauen.
3. Erlaube SkyVoice unter **Systemeinstellungen → Datenschutz & Sicherheit → Bedienungshilfen** den Zugriff. Diese Berechtigung ermöglicht die Steuerung von Mac-Oberflächen. SkyVoice verwendet sie für das Skydive-Menü.
4. Drücke F13 und warte, bis Skydive zuhört. Drücke nochmals F13 zum Beenden. Hat deine Tastatur kein F13, wähle im Menüleistensymbol unter **Taste auswählen** eine freie Funktionstaste.

## Einstellungen und Datenschutz

Das orange Symbol zeigt den von Skydive gemeldeten Sprachmodus. Bei einer Warnung kontrolliere das Mikrofon direkt in Skydive. Allein das Beenden von SkyVoice beendet keine laufende Skydive-Sitzung.

### Mikrofon-Timer in Version 1.2

SkyVoice beendet das Zuhören standardmäßig **fünf Minuten nach dem Start des Sprachmodus**. Auch wenn du noch sprichst, läuft diese Frist ab. SkyVoice sendet dabei nur „Stop Voice“. Eine laufende Aufgabe kann weiterarbeiten und weiterhin Kontingent verbrauchen.

Wenn du das Zuhören vorher beendest, verwirft SkyVoice den Countdown. Beim nächsten erkannten Sprachstart beginnt die Zeit von vorn. Im Menü **Mikrofon-Timer** kannst du 5, 10, 15 oder 30 Minuten wählen oder den Timer ausschalten. Beim Update bleiben gespeicherte Einstellungen einschließlich „Aus“ erhalten. Prüfe deshalb nach dem Update die Auswahl.

Der Timer setzt voraus, dass SkyVoice läuft, der Mac wach ist und das Skydive-Menü erreichbar bleibt. Über die Menüleiste kannst du den automatischen Start bei der Anmeldung aktivieren. Wenn macOS die neue lokale Signatur nicht erkennt, erneuere den Bedienungshilfen-Zugriff für SkyVoice.

SkyVoice registriert die ausgewählte Funktionstaste, zeichnet selbst keinen Ton auf und baut keine eigenen Netzwerkverbindungen auf. Für Skydive gelten die Einstellungen und Nutzungslimits deines ChatGPT-Kontos.

## Selbst bauen

Öffne das Projektverzeichnis auf einem Apple-Silicon-Mac mit Xcode oder den Command Line Tools und einem passenden macOS-SDK. Führe `bash build.sh` aus. Das Skript erzeugt die lokal signierte App als ZIP im Projektverzeichnis.
