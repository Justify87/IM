# IRON MERIDIAN
## Entwicklungsplan für Bewegung, Bildqualität und Bedienung

Stand 14.12.2026 · Grundlage Iron-Meridian-Godot-4.8.zip · Godot 4.8 Stable / Forward+ · Windows x64

**Erstes Abnahmeziel** ist eine zusammenhängende Spielsequenz. Der Commander setzt sich aus dem Stand in Bewegung, quert eine Rampe, dreht den Oberkörper auf ein Ziel, feuert im Gehen und stoppt auf unebenem Grund. Neben ihm federt der Scout sichtbar ein. Aus derselben Kameraposition lässt sich eine Fabrik auswählen, ein Auftrag erteilen und bis zum Ausfahren verfolgen. Anschließend herauszoomen, dieselbe Gruppe wiederfinden und einen Angriff befehlen. Diese Sequenz wird mit realen Eingaben und echtem Simulationszustand aufgenommen.

Der Plan ersetzt die bisherige Oberfläche vollständig. Für die Simulation und die Modelle entscheidet der jeweilige Befund, welche Teile erhalten bleiben. Alle Zahlen für künftige Abnahmen sind vorläufige Projektziele. Sie sind von den gemessenen Ausgangswerten zu unterscheiden.

## 1 · Befunde und Konsequenzen

| Befund im Projekt | Auswirkung | Konsequenz |
|---|---|---|
| match.gd, SPEED und move, sowie view.gd, update | Bei voller Fahrt entsprechen 8 m/s genau der einfachen Abspielrate von Walk_Heavy. Die reale Schrittlänge geht nicht ein. | Gang aus zurückgelegtem Weg, Kontaktphasen und erreichbaren Gelenkstellungen ableiten. |
| main.gd, _process, und view.gd, update | 50 ms Simulationsschritt, direkte Übernahme der Position pro Bild. Die Animation läuft in Bildzeit weiter. Bei 8 m/s sind bis zu 40 cm pro vollem Schritt der Simulation sichtbar. | Zwei Simulationszustände interpolieren und alle sichtbaren Teile auf dieselbe Zeit beziehen. |
| Commander.glb | Hüfte, Knie, Sprunggelenk, Fußkontakt und IK-Ziele sind als Knotenhierarchie vorhanden. Die aktuelle Wiedergabe löst keine geländebezogene Standphase. | Bestehende Achsen prüfen und explizite Kontaktsteuerung ergänzen. |
| Alle elf GLB-Dateien enthalten je null Bildressourcen. Commander 22.048, Scout 24.996, Fabrik 13.200 Dreiecke vor Import-LOD. | Materialwerte und Geometrie tragen fast alle Details. Bei Bewegung verschwinden feine Unterschiede. | Geometrie, Materialstruktur, Licht und zeitliche Stabilität getrennt verbessern. |
| Tools/models.py erzeugt Vanguard und Longbow mit derselben Fahrwerkslogik. | Rollen ähneln sich bereits in der Silhouette. | Getrennte Profile und Aufbauten vor der Texturarbeit. |
| main.gd, hud, btn und _input | Gezeichnete Rechtecke, eigene Trefferlisten, feste Abstände. Bei mehreren Fabriken zeigt die Queue nur die erste. Gruppierung blendet weitere Symbole ohne Anzahl aus. | Bedienoberfläche und Eingaberouting neu aufbauen. Zustandsdaten aus der Simulation übernehmen. |
| match.gd und view.gd | Direktschüsse fliegen zum alten Ort, treffen logisch aber die Ziel-ID. Die Explosion des Commanders folgt einer anderen Logik als gewöhnliche Treffer. | Einheitliches Ereignis für Flug, Treffer, Schaden, Ton und Anzeige. Gleichzeitige Folgen vor Spielende auflösen. |

### Messprotokoll zum Gleiten

Godot 4.8 Stable, importiertes Commander.glb, Skalierung 1,78, Walk_Heavy, 3,30 Sekunden. AnimationPlayer auf 199 Zeitpunkte einschließlich Anfang und Ende gesetzt. Beide FootContact-Knoten nach jeder Pose in Modellweltkoordinaten ausgelesen. Im Intervall von Bild 60 bis 96 bei 60 Hz steht L_FootContact praktisch auf Bodenhöhe. Z verschiebt sich von −1,4075 auf −0,7406 m. Bei Vorwärtsfahrt entlang −Z muss diese Bewegung die Vorwärtsbewegung des Körpers aufheben.

- Fußrücklauf im Intervall 0,6669 m oder 1,11 m/s.
- Sollfahrt bei konstantem Volltempo 4,80 m in 0,60 s. Rechnerischer Schlupf ca. 4,13 m.
- Diese Differenz stammt aus Clipmessung und Sollfahrt. Im Spiel schwankt das Tempo durch Wegpunkte, Ausweichen und Stopps. Eine aufgezeichnete Weltspur folgt in M01.
- Ein ungefähr 7,2-fach beschleunigter Clip wäre nur ein Diagnoseversuch. Er würde den schweren Gang zerstören. Zuerst klären, wie weit das Bein unter Last tatsächlich greifen kann.

## 2 · Arbeitsweise für jede Iteration

1. **Frage eingrenzen.** Einen sichtbaren Fehler mit Spielstand, Kamera, Eingabefolge, Referenz und Messwert erfassen. Bereits getroffene Entscheidungen prüfen.
2. **Gezielt recherchieren.** Eine passende Primärquelle und ein untersuchbares Beispiel auswählen. Godot-Verhalten gegen 4.8 Stable prüfen. Bei fremden Assets Herkunft, Autor, Lizenz, Bearbeitung und Weitergabe protokollieren. Unklare Rechte schließen eine Übernahme aus.
3. **Varianten vergleichen.** Höchstens zwei sinnvolle Ansätze bei gleichem Licht, gleicher Entfernung, identischer Simulation und gleicher Hardware gegen den Ausgangsstand testen. Vorab festlegen, welcher Befund eine Variante ausscheiden lässt.
4. **Ursache beheben.** Verantwortlichkeit genau einer Stelle zuordnen. Bestehende öffentliche Befehle und Daten nur bei fachlichem Bedarf ändern. Nach erfolgreicher Migration alte Pfade entfernen.
5. **Nachweis erzeugen.** Vorher/Nachher-Bilder, Echtzeitvideo, Zeitlupe, Messdaten und Regressionsergebnis ablegen. Ein Einzelbild kann eine Animation nicht abnehmen. Ein Headless-Test kann keine Bildqualität bestätigen.
6. **Entscheidung treffen.** Ergebnis, verworfene Variante, offenen Rest und nächste Frage dokumentieren. Bei verfehltem Ziel die konkrete Ursache erneut untersuchen. Nach zwei erfolglosen Durchläufen die zugrunde liegende Annahme neu prüfen. Keine Ausweitung auf die restlichen Assets vor erfolgreichem Leitmodell.

Empfohlene Ablage je Schritt unter QA/Mxx/ mit Befund.md, Quellen.md, Entscheidung.md, Messwerte.csv und den dazugehörigen Aufnahmen. Große Zwischenvideos außerhalb des Quellarchivs aufbewahren. Pro Meilenstein einen getrennt testbaren Änderungsstand erzeugen.

## 3 · Reihenfolge und Abnahme

| Schritt | Schwerpunkt | Voraussetzung | Freigabe |
|---|---|---|---|
| M00 | Reproduzierbare Ausgangslage | unverändertes Projekt | Referenzsequenz und funktionale Inventur liegen vor |
| M01 | Bewegungsdaten und Renderzeit | M00 | Kamera, Fahrgestell und Gelenke folgen demselben Zeitpunkt |
| M02 | Commander-Gang und Gewicht | M01 | Standfüße halten, Übergänge und Drehungen sind plausibel |
| M03 | Licht, Material und Commander | M00, finale Prüfung mit M02 | Erstes Leitmodell in Nah- und Spielansicht akzeptiert |
| M04 | Scout, Fahrzeuge und Gebäude | M02, M03 | acht Rollen unterscheidbar und mechanisch überprüft |
| M05 | Gelände, Bodenkontakt und Orientierung | M01, M03 | Gelände und Spielregeln stimmen überein |
| M06 | UI komplett ersetzen | Inventur ab M00, Integration ab M01 | Aufgabenmatrix bestanden, altes HUD entfernt |
| M07 | Gefecht, Sound und Spielregeln | M02, M04–M06 | vollständige Referenzsequenz bestanden |
| M08 | Windows, Last und Endabnahme | alle vorherigen Schritte | reproduzierbarer Build mit Prüfbericht |

Die UI-Arbeit beginnt während M00 mit Nutzeraufgaben und während M01 mit interaktiven Entwürfen. M06 bezeichnet den Abschluss der Migration. M05 liefert bereits vor M02 eine Teststrecke mit ebenem Abschnitt, Rampe, Kuppe und seitlicher Neigung.

## M00 · Referenzen und Vergleichbarkeit

- Die fünf Vorlagen als visuelle Vorgabe katalogisieren. Je Objekt Front, Profil, Rückseite und Dreiviertelansichten gegenüberstellen. Sichtbare Merkmale markieren, verdeckte Teile als Annahme dokumentieren.
- Kamera, Sonnenstand, Auflösung und Belichtung für Neutralstudio und Mars festhalten. Zusätzlich Kontrollbilder ohne Glow, Nebel, UI und mit neutraler Rauheit erzeugen. Dieselben Einstellungen für alle Vergleiche behalten.
- Die elf bisherigen Aufnahmen als Ausgangsmaterial sichern. Den vorhandenen capture-Modus um feste Kamerafahrten und reale Befehlsfolgen erweitern. Gestellte Treffer klar kennzeichnen.
- Alle Aktionen aus dem alten HUD, den Tastenkürzeln und der Simulation inventarisieren. Je Aktion Quelle, Bedingungen, Kosten, Erfolgsrückmeldung, Ablehnungsgrund und Abbruch festhalten.
- Bestehende verify-, sitecheck-, test-, duel-, smoke- und stress-Skripte erneut ausführen. Tests mit bloßer Konsolenausgabe um prüfbare Erwartungen und Fehlerstatus ergänzen.

**Abnahme** Zwei Wiederholungen derselben Befehle liefern vergleichbare Zustände und eindeutig bezeichnete Aufnahmen. Jede bisher erreichbare Aktion hat einen Zielort im neuen UI.

## M01 · Bewegungsgrundlage

**Recherchefrage** Wie lässt sich die Darstellung bei eigenem 20-Hz-Simulationstakt glätten, ohne die Spielzeit, Eingabeverarbeitung und Treffer zu verschieben? Quellen [1, 2].

- Vorherige und aktuelle Position, tatsächlichen Weg, Körperrichtung, Zielrichtung und Bewegungszustand je Einheit erfassen. Wegstrecke aus akzeptierten Positionsänderungen ableiten. Zeit vor einem blockierten Hindernis erzeugt keinen Schrittfortschritt.
- A/B-Vergleich zwischen eigener Zwischenbildberechnung des festen Spieltakts und Godots nativer Interpolation bei passend getakteter Physik. Nur eine Variante aktiv lassen. Bei eigenem Akkumulator zuerst die direkte Interpolation zweier Zustände erproben.
- Beim Erzeugen, Neustart und Versetzen beide Zustände initialisieren. Kamera, Auswahlmarkierung, animierte Mündung und sichtbare Projektilstarts zeitlich abstimmen. Befehle gehen an die aktuelle Simulation.
- Bewegung über kurze Wegpunkte hinweg mit verbleibender Wegstrecke pro Tick integrieren. Kurven, Bremsweg, Drehgrenzen und Ausweichen prüfen. Die Zielposition darf keine seitliche Bewegung eines starr nach vorn gehenden Körpers erzwingen.

**Abnahme** Testläufe bei 30, 60 und 120 Bildern/s, zusätzlich kurze Lastspitzen. Gleiche Befehle erzeugen bei gleicher Tickzahl dieselben Spielzustände. Geradlinige Fahrt zeigt keine wiederkehrenden Stillstandsbilder mit anschließendem Positionssprung. Zusatzlatenz messen.

## M02 · Commander mit tatsächlichen Schritten

**Recherchefrage** Welche Kontaktzeiten und Schrittweiten erlauben die bestehenden drei Beinsegmente? Welche Gelenke brauchen einen geführten Lösungsweg? Quelle [3]. Den Knotenaufbau vor der Wahl eines Skelettsystems prüfen.

### M02.1 Mechanische Grenzen festlegen

- Hüfte, Knie, Hock, Knöchel, Ferse und Zehe im Modell markieren. Segmentlängen, natürliche Beugerichtung, Drehachsen, erlaubte Winkel und Überschneidungen vermessen. Eine starre Fußsohle mit mehreren Prüfpunkten definieren.
- Gangvarianten auf derselben 20-m-Strecke vergleichen. Variante A nutzt einen überarbeiteten langen Schritt mit wegabhängiger Phase und Kontaktkorrektur. Variante B plant jeden Schritt aus Geschwindigkeit, Kurve und Reichweite und löst die Beinpose pro Bild.
- Für jede Variante aus Schrittweite und Frequenz die plausible Höchstgeschwindigkeit bestimmen. Sind 8 m/s mit dem vorhandenen Rig unglaubwürdig, einen neuen schnellen Gang und eine reduzierte Marschgeschwindigkeit mit identischem Gefecht vergleichen. Eine Balanceänderung separat begründen.

### M02.2 Belastung und Schrittfolge

1. Vor dem Anlaufen Gewicht über das tragende Bein verlagern. Am Standfuß Weltposition und Ausrichtung speichern.
2. Den nächsten Kontakt aus der vorhergesagten Hüftposition, Beinreichweite und Kurve bestimmen. Fläche unter Ferse und Zehe prüfen. Ungeeignete Positionen vor dem Abheben verwerfen.
3. Den Fuß anheben, über Hindernisse führen, vor dem Aufsetzen abbremsen. Die Höhe folgt der tatsächlichen Strecke über dem Gelände.
4. Die starre Sohle ausrichten, Last übernehmen und den anderen Fuß freigeben. Hüfte und Becken dürfen nachgeben. Starre Segmente behalten ihre Länge.
5. Bei Stillstand den begonnenen Schritt kontrolliert abschließen. Beim Drehen abwechselnd umsetzen. Keine Drehung beider belasteter Sohlen um die Körpermitte.
6. Für unerreichbare Ziele Schritt verkürzen, Standwechsel vorziehen oder Bewegung begrenzen. Keine dauerhafte Dehnung oder Korrektur durch sichtbares Schleifen.

### M02.3 Gleichzeitige Aktionen

- Beine folgen der Bewegung, der Oberkörper folgt dem Ziel. Pro Gelenk eine eindeutige Schreibzuständigkeit. Clip, Zielsteuerung und Rückstoß dürfen nicht im selben Bild gegeneinander arbeiten.
- Ladezustand, Teleskopsegmente, Licht, Schussereignis, Rücklauf und Erholung an dieselbe Zeitbasis binden. Rückstoß beeinflusst den Oberkörper und die Lastverteilung, ohne die Standfüße mitzuziehen.
- Staub und tiefer Aufsetzton folgen dem tatsächlichen Lastwechsel. Dieselbe Kontaktlogik bei reduzierter Animationsqualität erhalten.

**Abnahme** Je zehn Schrittzyklen auf Ebene, Rampe, Kuppe, in der Kurve und bei Beschuss. Zusätzlich Start, Stopp, Blockade, 90°-/180°-Wende und Zielwechsel im Stand. Drift je belastetem Fuß vom ersten Kontakt bis zur Entlastung in Weltkoordinaten messen. Startziel P95 höchstens 2 cm, Maximum 5 cm, Bodendurchdringung höchstens 2 cm. Bei gewolltem Abrollen den aktiven Auflagepunkt messen. Die Kontaktzeit separat ausweisen, damit künstlich kurze Standphasen die Messung nicht beschönigen. Seitenvideo mit Bodengitter und Kontaktdaten sowie normale Spielansicht ohne Hilfslinien abnehmen.

## M03 · Sichtbar schärfere Assets

**Recherchefrage** Welcher Anteil der Unschärfe entsteht durch Form, Normalen, Oberflächen, Überstrahlung, Kantenglättung oder zu frühen Detailwechsel? Quellen [4–6].

| Durchgang | Änderung | Kontrolle |
|---|---|---|
| A · Form | Referenzkamera annähern, Silhouette und Negativräume prüfen, Panzerungsstärke und Gelenkanschlüsse modellieren | Überlagerung mit Referenz bei gleicher Projektion |
| B · Kanten | Fasen in nachvollziehbaren Größen, saubere Flächennormalen, Trennfugen, eingelassene Leuchten und Halterungen | Streiflicht aus mehreren Richtungen, keine verzogenen Reflexe |
| C · Material | UVs mit einheitlicher Detaildichte, hochaufgelöste Normalen auf Spielmesh übertragen, AO/Rauheit/Metallanteil als ORM, eigene Emissionsmasken | Metall, Lack, Gummi, Keramik und Staub auch ohne Farbakzent unterscheidbar |
| D · Oberfläche | Feine Beschriftungen, Wartungsfelder und Beanspruchung an funktionalen Stellen. Größere Formen und ruhige Flächen bewahren | Echte Pixelansicht und mittlere Spielentfernung |
| E · Rendering | Native Auflösung, MSAA, TAA, Mipmaps, anisotrope Filterung und Glanzflimmern getrennt testen. Belichtung vor Glow festlegen | Kamerafahrt über feine Kanten, keine störenden Lichtblitze, Geisterbilder oder verschmierten Markierungen |
| F · Detailstufen | Import-LOD kontrollieren, problematische Stufen von Hand bauen. Kleine Elemente rechtzeitig über Normalen oder Masken darstellen | Kontinuierlicher Zoom mit erkennbaren Gelenken, Silhouetten und Teamfarben |

**Leitmodell Commander** Asymmetrischen Aufbau, dunkle Kernstruktur, helle kantige Schulterpanzerung, gelbe Lackfelder, segmentierte seitliche Baugruppe und schlanke dreigliedrige Beine priorisieren. Die gelben Flächen bleiben Lack. Leuchtende Flächen auf funktionale Anzeigen beschränken.

**Abnahme** Je eine neutrale und eine Mars-Serie aus vier Richtungen plus 100-Prozent-Ausschnitte. Im Spiel muss die Hauptform bei etwa 250, 80 und 32 Pixeln Objekthöhe lesbar bleiben. Im kleinsten Bereich zählt die Rolle. Texturauflösung nach sichtbarer Fläche, Speicherbedarf und laufender Kamera festlegen. Kein pauschales 4K- oder Nachschärfungsziel.

## M04 · Eigenständiger Fuhrpark und Industrie

| Objekt | Form und Material | Bewegungsnachweis |
|---|---|---|
| Scout | flache keilförmige Karosserie, freie Räume unter dem Rumpf, schlanke Lenker, Radnaben, segmentiertes Profil | Radwinkel aus Weg und Radius, individuelle Federwege, Lenkeinschlag in Kurven, kontrolliertes Bremsen |
| Vanguard | tiefe breite Front, geschützte Laufwerke und massiger Aufbau | linke und rechte Laufseite reagieren unterschiedlich auf Kurven, Oberbau bleibt unabhängig |
| Longbow | längerer Aufbau, klar sichtbare Höhenrichtung, eigene Hecksilhouette | Ausrichten, kurzer Rückstoß und Rückkehr in Fahrhaltung |
| Fabrik | tiefer Innenraum, gestaffelte Torrahmen, tragende Seitenkörper, befahrbare Rampe | Fertigstellung, Öffnen, Ausfahrt und Sammelpunkt stimmen räumlich überein |
| Extraktor | drei schlanke, geknickte Träger, klarer Ring, Spindel und separater Sockel | gleichmäßige Arbeitsbewegung und Licht nur bei tatsächlicher Förderung |
| Reaktor | geschützter Kern, Kühler, Wartungssegmente | Anzeige an Betriebszustand und Baufortschritt koppeln |
| Bastion | breite Sockelverankerung, abgesetzter Drehring und lesbare Zielrichtung | freie Rotation, korrekte Höhenlage und räumlich passender Effekt |

Für jedes Modell separate editierbare Quelldatei und austauschbare Spielszene liefern. Maße, Achsen, Bodenebene, Gelenke, Befestigungspunkte und erwartete Knoten beim Import prüfen. Animationen nur aus tatsächlich vorhandenen Funktionen ableiten.

**Abnahme** Rollen in Graustufen und ohne Beschriftung prüfen. Scout auf derselben Strecke wie Commander aufnehmen. Bei Geradeausfahrt Radumfang und Weg vergleichen. Produktionsausfahrt bei benachbarten Gebäuden und blockiertem Tor testen.

## M05 · Gelände und Atmosphäre

- Die Referenz in große Sedimentflächen, scharfe Abbruchkanten, Erosionsstufen und kleine Ablagerungen zerlegen. Die aktuelle Spiegelung aufbrechen, strategische Gleichwertigkeit mit Wegkosten statt identischer Formen erhalten.
- Zuerst Relief und Sonnenrichtung mit neutralem Material abstimmen. Dann Sedimentschichten, natürliche Farbverläufe, lokale Spalten und dezente Mikrostruktur einführen. Frei lizenzierte Scans nur nach Quellenprüfung und Vergleich mit der prozeduralen Variante übernehmen.
- Bodenflächen und steile Wände getrennt texturieren. Sichtbare Kanten und spielrelevante Hindernisse müssen aus der autoritativen Oberfläche folgen. Für steilere Bereiche lokal die Auflösung erhöhen. Rein optische Details dürfen keine befahrbaren Rampen verdecken.
- Baustellen, Fußsohlen, Räder, Mauspicking, Minimap, direkte Sichtlinien und Artilleriebögen an denselben Geländedaten prüfen. Im Übersichtsmodus die ganze Spielfläche einschließlich der Randressourcen trotz HUD erreichbar halten.

**Abnahme** Zwei unabhängige Routen zwischen den Basen mit vollständiger Formation in beide Richtungen. Alle freien Vorkommen bebaubar und erreichbar. Startwege zu gleichwertigen Expansionen zunächst mit höchstens 5 % Zeitdifferenz anstreben. Zusätzlich Vergleich realer KI-Partien mit getauschten Seiten.

## M06 · UI von Grund auf neu entwickeln

**Recherchefrage** Wie schnell erkennt ein Spieler die nächste sinnvolle Aktion und die Ursache einer Blockade? Quellen [7–9]. Interaktionsmuster aus etablierten RTS untersuchen, eine eigenständige visuelle Sprache verwenden.

### 6.1 Benutzeraufgaben vor Layout

Zuerst zwei interaktive Entwürfe mit denselben Aufgaben vergleichen. A kombiniert eine kompakte Auswahlkarte links unten mit einem angrenzenden Befehlsraster. B nutzt eine kleine Auswahlleiste unten mittig und einen einklappbaren Produktionsbereich rechts. Beide behalten feste Orte für Ressourcen, Alarmmeldungen und Minimap. Die wichtigsten Aktionen bleiben ohne aufklappende Untermenüs erreichbar.

Entscheidung über Zeit bis zur richtigen Aktion, Fehlklicks, verdeckte Spielfläche und Erkennbarkeit der Rückmeldung. Für die erste Umsetzung ist A der Ausgangspunkt. Die endgültige Auswahl folgt aus dem Aufgabenvergleich.

### 6.2 Aufbau

- Eigenständige Godot-Control-Szenen unter CanvasLayer, gemeinsame Theme-Ressource, Container, Anker, skalierbare Schrift, Vektoricons und definierte Fokusreihenfolge. Individuelles Zeichnen für Weltmarkierungen und Minimap beibehalten.
- Simulation liefert Zustand, zulässige Aktionen, Kosten und Ablehnungsgründe. Tastatur, Maus und UI senden denselben Befehl. Die UI berechnet keine zweite Wirtschafts- oder Kampfregel.
- GUI verarbeitet die Eingabe zuerst. Die Welt erhält nur nicht verbrauchte Ereignisse. Eigene Zustände für Auswahl, Bauvorschau, Zielwahl, Sammelpunkt, Kamerabewegung und modale Menüs. Escape beendet zuerst den aktiven Vorgang.
- Ressourcen links oben, wichtige Warnungen anklickbar, Minimap in einer festen Ecke. Ruhige dunkle Flächen, helle Schrift, Cyan für eigene Aktionen, Amber für Aufmerksamkeit, Rot für Gefahr. Bedeutungen zusätzlich über Symbol und Text ausgeben.
- Nur zur aktuellen Auswahl passende Befehle anzeigen. Globale Bau- und Produktionszugänge bleiben erreichbar. Tooltip mit Kosten, Dauer, Wirkung, Voraussetzung, Tastenkürzel und konkretem Sperrgrund.
- Neue Oberfläche in separater Testszene entwickeln. Nach bestandener Funktionsinventur hud(), btn(), alte Trefferlisten und doppelte Eingabepfade vollständig entfernen. Kein dauerhaftes Parallel-HUD.

### 6.3 Funktionsvertrag

| Bereich | Erwartetes Verhalten |
|---|---|
| Hauptmenü und Partie | Karte und Startseite erkennen, KI-Verhalten verständlich einstellen, Hilfe, Pause, Fortsetzen, Neustart mit Bestätigung und Beenden |
| Wirtschaft | Metall und Energie mit Bestand, Zufluss und tatsächlichen Ausgaben, nächste unbezahlbare Bestellung und fehlender Betrag |
| Auswahl | Einzel-, Rahmen-, Shift- und Typauswahl, Doppelklick, gemischte Gruppe nach Typ filtern, Kontrollgruppen speichern, abrufen und zentrieren |
| Einheiten | HP, Rang, XP bis zur Beförderung, Zustand, aktiver Auftrag, Reichweite auf Anforderung, Ziel und Bewegungsweg |
| Befehle | Bewegung, Angriff, Angriffsmarsch, Stopp und Halten eindeutig unterscheiden. Shift reiht Befehle ein. Wegpunkte anzeigen und entfernen. Fehlende Simulationsbefehle vor dem jeweiligen Button ergänzen. |
| Commander | direkt anspringen, Gesundheit und Gefahr, Automatik, manueller Puls, vorgemerkt oder ausgelöst, Energiebedarf, Restzeit und Abbruch |
| Bauen | Kategorie, Kosten, Bauzeit, echte Grundfläche, Geländeneigung, Reichweite, Snap, Zufahrt, Blockadegrund, Mehrfachbau und Abbruch mit ausgewiesener Erstattung |
| Fabriken | Gesamtlast und einzelne Fabrik, aktive und wartende Aufträge, Fortschritt, Mehrfachorder, verteilen, umsortieren, abbrechen, Wiederholung, Rallypunkt, Ausfahrt blockiert und Wiederanlauf |
| Strategie | Minimap mit korrektem Kamerapolygon, Klick, Ziehen und Kontextbefehl. Rollenicons mit HP, Rang, Auswahl und Anzahl. Gruppen nach Fraktion und Typ trennen und einzeln auflösen. |
| Rückmeldung | Bestätigung an der Aktion, ansteuerbare Alarme mit Ort, Priorität und begrenzter Wiederholung. Keine Erfolgsmeldung bei abgelehntem Befehl. |
| Einstellungen | Auflösung, Fenstermodus, Grafikqualität, UI-Skalierung, Kontrast, Kamera und Zoom, Lautstärkebusse, vollständige Tastenbelegung mit Konfliktprüfung, Übernehmen, Zurücksetzen und Speicherung |
| Abschluss | Sieg, Niederlage und Unentschieden mit nachvollziehbarer Ursache, Kennzahlen, erneuter Partie und Rückkehr zum Menü |

### 6.4 Bedienung abnehmen

1. Ohne Handbuch ersten freien Abbaupunkt finden, einnehmen und Einkommensänderung erkennen.
2. Zwei Fabriken auswählen, zehn Einheiten verteilen, eine Bestellung verschieben und die richtige abbrechen. Kosten nachprüfen.
3. Energiemangel und zugestellte Ausfahrt getrennt erkennen und beheben.
4. Scouts aus einem gemischten Verband isolieren, Kontrollgruppe anlegen und mehrere Wegpunkte erteilen.
5. Im strategischen Zoom eine angegriffene Einheit finden und zurückziehen. Bei gruppierten Icons bewusst eine einzelne Einheit ansprechen.
6. Commander über Warnung finden, Automatik ausstellen, Puls vormerken, abbrechen und anschließend gezielt auslösen.
7. Tasten ändern, Konflikt erkennen, UI vergrößern, neu starten und Einstellungen erneut prüfen.
8. Über HUD, modalen Dialogen und Minimap klicken, ziehen und loslassen. Kein unbeabsichtigter Weltbefehl.

Prüfraster bei 1280×720, 1920×1080, 2560×1440, 3440×1440 und 3840×2160. Mehrere UI-Skalierungen, lange deutsche Texte, Farbsehschwächen und große Warteschlangen einschließen. Ziel für einen ersten Nutzertest sind fünf Personen mit unterschiedlicher RTS-Erfahrung. Mindestens vier sollen jede Kernaufgabe ohne Hilfe abschließen. Fehlen echte Tester, bleibt die Nutzbarkeitsabnahme offen.

## M07 · Gefecht, Feedback und Spielfluss

- Für jede Kategorie klar festlegen, ob ein Schuss sofort trifft, physisch fliegt oder einem Ziel folgt. Kollisionspunkt, sichtbarer Einschlag und Schaden müssen übereinstimmen. Freie Flugbahn über Gelände mit bewegtem Ziel, Hügelkante und zerstörtem Ziel testen.
- Eigene Effekte pro Rolle entwickeln. Erst lesbare Flugform und Timing, dann kurze Beleuchtung, gerichtete Partikel, Bodenreaktion und Distanzstufen. Überladung und Commander-Verlust müssen auch im Getümmel klar lesbar bleiben.
- Bewegung, Fußkontakt, Maschinen und Schüsse mit räumlichen Tönen verbinden. Musikentscheidungen aus Ausbau, Armeestärke, lokalem Gefecht und Commander-Gefahr ableiten. Übergänge, Hysterese, Prioritäten und Stimmenbudget in einer echten Partie abhören.
- KI mit beiden Startseiten, wirtschaftlicher Störung, blockierten Wegen und bedrängtem Commander testen. Zusammensetzung und Routen nach beobachtetem Bedarf anpassen. Kosten, Rangvorteile und Gefechtsdauer erst anhand mehrerer Partien verändern.
- Szenarien für gegenseitige Zerstörung, Folgeschäden, abgebrochene Produktion, zerstörte Fabrik und gleichzeitige Treffer ergänzen. Ressourcenbuchungen und Matchausgang müssen unabhängig von der Bearbeitungsreihenfolge stimmen.

## M08 · Technische Abnahme

| Prüfung | Nachweis |
|---|---|
| Referenzhardware | Windows x64, RTX 4060 Ti 16 GB, i5-12600K, 64 GB RAM. Treiber und Einstellungen protokollieren. |
| Laststufen | 50, 150 und 300 gleichzeitig aktive Einheiten, je ruhige Basis, Marsch, dichtes Gefecht und durchgehende Zoomfahrt. Startzahl, tatsächlich lebende Einheiten und Dauer ausweisen. |
| Leistung | Drei Wiederholungen je Laststufe. CPU, GPU, P50/P95/P99-Bildzeit, Simulationstick, VRAM, Draw Calls und Spitzen bei erstmaligen Effekten messen. Vorläufiges Ziel bei 1440p und 150 Einheiten P95 höchstens 16,7 ms. Für 300 zunächst Belastungsgrenze bestimmen. |
| Optimierung | Profiling vor Änderungen. Unsichtbare Animationen, Schatten, LOD, Materialwechsel, Partikel und wiederholte Suchläufe einzeln bewerten. Auswahl, Treffer und Spielzeit dürfen sich durch Grafikstufen nicht ändern. |
| Langlauf | Wiederholte vollständige Partien, längere Sitzung, Neustarts, Pause, Einstellungswechsel und geordnetes Beenden. Speicher- und Audiowarnungen untersuchen. |
| Auslieferung | Frischer Projektimport, Export, ZIP auf sauberem Windows entpacken, EXE starten, spielen, neu starten und beenden. Quellen, Modelloriginale, Lizenzen, Anleitung und QA-Bericht beilegen. |

**Statusregeln** Ein Milestone gilt als umgesetzt, wenn sein Code integriert ist. Als geprüft gilt er nach reproduzierbarem Test. Die visuelle Freigabe verlangt die tatsächlichen Bilder und Bewegungssequenzen. Windows-, Hardware- und Nutzertests bleiben offen, solange sie nicht stattgefunden haben.

## 4 · Erste umsetzbare Arbeitspakete

1. M00-A · Bestehende Prüfungen und Bedienfunktionen inventarisieren. Eine reale Fahrt mit Fußspuren und Kameradaten aufnehmen.
2. M01-A · Einheitenpositionen interpolieren. A/B-Aufnahme mit unverändertem Clip erstellen, damit Ruckeln und Rutschen unterscheidbar bleiben.
3. M02-A · Kontaktkurven, Reichweite und Gangtempo bestimmen. Einen Fuß in Weltkoordinaten fixieren, dann Lastwechsel und zweiten Fuß ergänzen.
4. M03-A · Dasselbe Commander-Modell mit neutraler Beleuchtung, korrigierten Kanten und einem ersten Materialset aufnehmen. Erst nach der Bewertung auf weitere Modelle ausweiten.
5. M06-A · Auswahl, Fabrikverteilung und Blockade als erste vollständige Bedienfolge in zwei neuen Layouts testen. Altes UI nur als Funktionsinventar heranziehen.

Der erste gemeinsame Review beurteilt das Gangvideo, die Materialansichten und den Fabrikablauf. Erst anschließend die Varianten festlegen und den Fahrzeugpark sowie die übrigen Menüs ausarbeiten.

## 5 · Recherchegrundlage

Die folgenden Quellen liefern Verfahren und Vergleichsmuster. Vor Implementierung konkrete APIs und Importoptionen im verwendeten Godot-4.8-Build überprüfen. Die numerischen Zielwerte stammen aus diesem Projektplan.

1. [Godot – Physics interpolation](https://docs.godotengine.org/en/stable/tutorials/physics/interpolation/physics_interpolation_introduction.html)
2. [Godot – Node und Eingabeverarbeitung](https://docs.godotengine.org/en/stable/classes/class_node.html)
3. [Kovar, Schreiner und Gleicher – Footskate Cleanup for Motion Capture Editing](https://research.cs.wisc.edu/graphics/Gallery/kovar.vol/Cleanup/)
4. [Godot – Mesh level of detail](https://docs.godotengine.org/en/stable/tutorials/3d/mesh_lod.html)
5. [Godot – 3D antialiasing](https://docs.godotengine.org/en/stable/tutorials/3d/3d_antialiasing.html)
6. [Godot – ORMMaterial3D](https://docs.godotengine.org/en/stable/classes/class_ormmaterial3d.html)
7. [Godot – Using Containers](https://docs.godotengine.org/en/stable/tutorials/ui/gui_containers.html)
8. [Godot – InputEvent](https://docs.godotengine.org/en/stable/tutorials/inputs/inputevent.html)
9. [Beyond All Reason – Commands 2.0 Grid](https://www.beyondallreason.info/commands-2-0-grid)
