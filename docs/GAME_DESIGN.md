# PROJECT SURVIVOR — Shadows of the Forgotten Realm

Ein Fantasy-Survivor-Roguelite mit automatischen Waffen, taktischer Bewegung und dauerhaftem Fortschritt.

> Diese Datei ist die im Repo gespeicherte Fassung des Game Design Documents.
> Die im Original-Chat eingebetteten Referenzbilder waren externe Hotlinks und wurden hier weggelassen.
> Der abgeleitete, priorisierte Backlog steht in [`ROADMAP.md`](ROADMAP.md).

**Welt:** Fantasy mit Magie, Monstern, Skeletten, Dämonen und verschiedenen Biomen.
**Perspektive:** Top-Down in einer stylisierten 3D-Welt.
**Gameplay:** Survivor-like, inspiriert von Vampire Survivors und Brotato.
**Progression:** Kombination aus Run-basierten Upgrades und dauerhaftem Fortschritt.
**Plattform:** Zunächst Android, später optional iOS.
**Entwicklung:** Eine Person, mit bewusst überschaubarem ersten Release.

**Wichtigstes Designprinzip:** *Einfach zu spielen, schwer aufzuhören.*

Der Spieler soll innerhalb der ersten 30 Sekunden Spaß haben, nach fünf Minuten bereits einen
interessanten Build besitzen und nach zehn Minuten das Gefühl haben, etwas erreicht zu haben.

---

## 1. Spielwelt und Hintergrundgeschichte

### Die Geschichte

Vor langer Zeit existierte ein Königreich namens **Eldoria**. Es wurde von mächtigen Magiern beschützt,
bis ein uraltes magisches Siegel zerbrach. Dadurch wurden die sogenannten **Schattenportale** geöffnet.
Monster, Dämonen und untote Kreaturen strömten in die Welt.

Der Spieler übernimmt die Rolle eines Helden, der versucht, die Portale zu schließen und das Königreich
zu retten. Die Geschichte steht zunächst im Hintergrund — das Spiel lebt vom Gameplay, nicht von langen
Dialogen.

### Die Spielgebiete

| Gebiet | Gegner | Besonderheit |
| --- | --- | --- |
| Verfluchter Wald | Skelette, Goblins | Ausgewogene Startmap |
| Vergessene Mine | Golems, Fledermäuse | Enge Wege und Kristalle |
| Eislande | Eisgeister, Wölfe | Verlangsamung |
| Vulkanregion | Dämonen, Feuerwesen | Flächengefahren |
| Schattenreich | Elite-Monster, Dämonenfürsten | Endgame |

Für Version 0.1 wird ausschließlich der **Verfluchte Wald** verwendet.

---

## 2. Zentrale Spielmechanik

### Steuerung

| Eingabe | Funktion |
| --- | --- |
| Linker Joystick / WASD / Pfeiltasten | Charakter bewegen |
| Waffen | Automatischer Angriff |
| Dash-Button / Leertaste | Kurzer Ausweichschritt |
| Pause-Button / Esc | Spiel pausieren |

Die Kamera bleibt von oben auf den Spieler ausgerichtet und folgt ihm durch die Map. Die Waffen suchen
automatisch geeignete Ziele. Der Spieler konzentriert sich auf Bewegung und Positionierung.

### Gameplay-Loop

1. Charakter auswählen.
2. Map betreten.
3. Gegnerwellen überleben.
4. Gegner töten und XP sammeln.
5. Level aufsteigen.
6. Neue Waffen und Fähigkeiten auswählen.
7. Elite-Gegner und Bosse besiegen.
8. Run beenden und Belohnungen erhalten.
9. Dauerhafte Upgrades kaufen.
10. Mit einem neuen Build erneut starten.

### Run-System

Feste Run-Dauer von **zehn Minuten** als erste Designvorgabe (später über Spieltests optimieren):

| Zeit | Ereignis |
| --- | --- |
| 00:00 | Start mit schwachen Gegnern |
| 02:00 | Erste stärkere Gegner |
| 04:00 | Erste Elite-Gegner |
| 06:00 | Gegnerwellen werden dichter |
| 08:00 | Mini-Boss erscheint |
| 10:00 | Endboss erscheint |

---

## 3. Charaktere und Klassen

Vier Klassen sind geplant, zunächst wird nur der Mage umgesetzt.

| Charakter | Spezialität | Schwierigkeit |
| --- | --- | --- |
| Mage | Magischer Fernkampfschaden | Einfach |
| Knight | Nahkampf und Verteidigung | Einfach |
| Rogue | Kritische Treffer und Geschwindigkeit | Mittel |
| Druid | Gift, Heilung und Naturmagie | Mittel |

### Charakterfähigkeiten

**Mage — Arcanist**
- Startwaffe: Magic Bolt
- +20 % magischer Schaden
- −10 % maximale Lebenspunkte

**Knight — Guardian**
- Startwaffe: Sword Slash
- +25 % maximale Lebenspunkte
- +10 % Verteidigung

**Rogue — Shadowblade**
- Startwaffe: Dagger Throw
- +20 % Bewegungsgeschwindigkeit
- +10 % kritische Trefferchance

**Druid — Naturekeeper**
- Startwaffe: Nature Orb
- +20 % Heilung
- Giftfähigkeiten sind stärker

Werte sind erste Balancing-Vorschläge. Für den Prototypen wird ausschließlich der **Mage** verwendet.

---

## 4. Waffen und Fähigkeiten

Das Waffensystem ist das Herzstück. Zwei Kategorien:

- **Waffen:** verursachen direkten Schaden.
- **Passive Fähigkeiten:** verbessern Charakter oder Waffen.

### Geplante Waffen

**1. Magic Bolt** — schießt magische Projektile auf den nächsten Gegner (Startwaffe des Magiers).
- Level 1: ein Projektil
- Level 3: zwei Projektile
- Level 5: drei Projektile
- Level 8: größerer Schaden und Explosion

**2. Fireball** — explodiert beim Aufprall und verursacht Flächenschaden.
- Mehr Explosionen
- Größerer Radius
- Höherer Brandschaden

**3. Chain Lightning** — springt zwischen mehreren Gegnern hin und her.
- Mehr Kettenziele
- Höherer Schaden
- Schnellere Sprünge

**4. Orbit Blades** — Schwerter kreisen um den Charakter.
- Mehr Schwerter
- Größerer Orbit
- Höhere Geschwindigkeit

**5. Poison Nova** — erzeugt eine Giftwolke um den Spieler.
- Größerer Radius
- Längere Vergiftung
- Höherer Giftschaden

**6. Meteor Strike** — lässt regelmäßig Meteore auf Gegner niedergehen.
- Mehr Meteore
- Größere Einschläge
- Kürzere Abklingzeit

Für den ersten Prototypen reichen **Magic Bolt, Fireball und Orbit Blades**.

### Passive Fähigkeiten

| Fähigkeit | Effekt |
| --- | --- |
| Arcane Power | Mehr magischer Schaden |
| Swift Hands | Höhere Angriffsgeschwindigkeit |
| Vitality | Mehr Lebenspunkte |
| Quick Feet | Mehr Bewegungsgeschwindigkeit |
| Magnetism | XP-Kristalle werden aus größerer Entfernung angezogen |
| Armor | Weniger erlittener Schaden |

### Level-up-System

Wenn genügend Erfahrung gesammelt wurde, pausiert das Spiel automatisch. Der Spieler erhält **drei
zufällige Upgrade-Angebote**. Die Angebote sollen abhängig von Charakter, vorhandenen Waffen und
möglichen Builds generiert werden.

Beispielangebote: „Fireball verbessern“ (Waffe, +25 % Explosionsschaden), „Vitality“ (Passiv, +20 max. HP),
„Magnetism“ (Passiv, größere XP-Sammelreichweite).

### Waffen-Evolution (späteres Feature)

Kombination bestimmter Waffen und passiver Fähigkeiten. Beispiel: **Fireball** auf Maximallevel +
**Flame Tome** (passiv) → **Inferno** (größere Explosionen, zusätzliche Flammen). Das gibt Spielern einen
Grund, Builds gezielt zusammenzustellen.

---

## 5. Gegner und Boss-System

Gegner sollen unterschiedliche Verhaltensweisen haben — nicht nur zehn Modelle, die alle auf den Spieler
zulaufen.

### Normale Gegner

| Gegner | Verhalten |
| --- | --- |
| Skeleton | Langsam, wenig Leben, Standardgegner |
| Goblin | Schnell, wenig Leben, greift aggressiv an |
| Zombie | Langsam, aber viele Lebenspunkte |
| Shadow Bat | Fliegt schnell und kann Hindernisse ignorieren |

### Elite-Gegner

Größer und stärker als normale Gegner: mehr Leben, mehr Schaden, bessere Belohnungen.
Beispiele: **Skeleton Champion** (gepanzerter Skelettkrieger), **Goblin Shaman** (magische Projektile),
**Cursed Brute** (riesiges Monster mit Flächenangriffen).

### Boss: The Forest King

Erster Endboss: ein korrumpierter Waldkönig.

- **Bodenstacheln:** mehrere Bereiche werden markiert und kurz darauf angegriffen.
- **Beschwörung:** ruft Skelette zur Hilfe.
- **Charge:** stürmt in Richtung des Spielers.
- **Rage:** bei wenig Leben schneller und aggressiver.

**Wichtig:** Bossangriffe müssen vorher erkennbar sein. Der Spieler soll durch Bewegung ausweichen können
und nicht durch zufälligen Schaden sterben.

---

## 6. Progression und Meta-Game

Zwei Fortschrittsebenen.

### A. Run-Progression

Während eines Runs: XP sammeln, Level aufsteigen, Waffen verbessern, passive Fähigkeiten wählen, Truhen
öffnen, Elite-Gegner besiegen, neue Builds ausprobieren. Nach Tod oder Sieg endet der Run.

### B. Permanente Progression

Zwischen den Runs gibt es eine kleine Heimatbasis namens **Haven**:

| Gebäude | Funktion |
| --- | --- |
| Blacksmith | Waffenverbesserungen |
| Arcane Library | Magische Fähigkeiten |
| Training Grounds | Charakterwerte verbessern |
| Adventurer Guild | Quests und Herausforderungen |
| Portal | Neue Gebiete betreten |

Die Heimatbasis muss nicht von Anfang an frei begehbar sein — ein einfaches Menü mit
Gebäudeillustrationen reicht zunächst.

### Permanente Upgrades

Währung: **Gold**.

| Upgrade | Effekt |
| --- | --- |
| Strength | +2 % Schaden |
| Vitality | +5 maximale HP |
| Agility | +2 % Bewegungsgeschwindigkeit |
| Fortune | +2 % Chance auf seltene Drops |
| Magnetism | +5 % XP-Sammelradius |

Preise steigen mit jedem Kauf. Permanente Upgrades sollen spürbaren Fortschritt bieten, aber spätere Runs
nicht trivial machen.

### Charakter-Freischaltungen

Neue Charaktere durch Meilensteine:

- **Knight:** Erreiche Level 15 mit dem Mage.
- **Rogue:** Besiege 500 Gegner.
- **Druid:** Besiege den Forest King.

---

## 7. Quest-System

| Kategorie | Beispiel | Belohnung |
| --- | --- | --- |
| Daily Quest | Töte 100 Skelette | Gold |
| Run Quest | Erreiche Level 10 | Gold und XP |
| Achievement | Besiege 1.000 Gegner insgesamt | Charakterfreischaltung |

Jedes Gebiet kann eine eigene Hauptquest haben. Beispiel Verfluchter Wald: Betrete den Wald → Besiege 100
Skelette → Sammle drei verfluchte Kristalle → Besiege den Forest King → Schalte die Mine frei.

Für Version 0.1 werden **keine Daily Quests** umgesetzt, nur drei einfache Herausforderungen.

---

## 8. UI und Menüstruktur

Modern, übersichtlich, mobilfreundlich.

### Hauptmenü

- Play
- Heroes
- Upgrades
- Quests
- Settings

Dazu Goldbestand und Spielerlevel anzeigen.

### Ingame-HUD

| Position | Anzeige |
| --- | --- |
| Oben links | Lebenspunkte |
| Oben Mitte | Timer und Gegnerwelle |
| Oben rechts | Pause |
| Unten | XP-Fortschrittsbalken |
| Links unten | Virtueller Joystick |
| Rechts unten | Dash-Button |

Gegner und Spieler dürfen nicht durch zu viele UI-Elemente verdeckt werden.

### Game-Over-Screen

Nach einem Run:

- Überlebte Zeit
- Besiegte Gegner
- Erreichtes Level
- Gesammeltes Gold
- Freigeschaltete Erfolge
- Button für den nächsten Run
- Button zurück zur Heimatbasis

---

## 9. Technische Umsetzung

Empfehlung: **Godot 4 mit GDScript** (kostenlos, Open Source, gute 3D-Unterstützung, Mobile-Export,
geeignet für kleine Indie-Games).

### Projektstruktur

```text
PROJECT_SURVIVOR/
├── scenes/
│   ├── main_menu/
│   ├── game/
│   ├── player/
│   ├── enemies/
│   ├── weapons/
│   ├── bosses/
│   └── ui/
├── scripts/
│   ├── player/
│   ├── enemies/
│   ├── weapons/
│   ├── progression/
│   ├── quests/
│   └── managers/
├── assets/
│   ├── characters/
│   ├── monsters/
│   ├── environments/
│   ├── weapons/
│   ├── effects/
│   └── audio/
└── data/
    ├── characters/
    ├── weapons/
    ├── enemies/
    └── upgrades/
```

### Wichtigste technische Systeme

| System | Aufgabe |
| --- | --- |
| PlayerController | Bewegung und Dash |
| EnemySpawner | Gegner erzeugen |
| EnemyAI | Gegner verfolgen den Spieler |
| WeaponManager | Automatische Waffenangriffe |
| XPManager | XP und Level-ups |
| UpgradeManager | Upgrade-Auswahl |
| WaveManager | Gegnerwellen und Boss-Timer |
| RunManager | Start, Ende und Run-Statistiken |
| SaveManager | Permanenten Fortschritt speichern |
| QuestManager | Herausforderungen verwalten |

Gegner und Projektile sollen später über **Object Pooling** verwaltet werden (Wiederverwendung statt
ständigem Erzeugen/Löschen) — wichtig für viele Gegner auf dem Smartphone.

---

## 10. Entwicklungsplan (Solo)

| Phase | Inhalt | Dauer (Orientierung) |
| --- | --- | --- |
| 1 — Grundlagen | Godot kennenlernen, 3D-Szene, Spieler, Top-Down-Kamera, Joystick | 1–2 Wochen |
| 2 — Kampf & Gegner | Gegner, Verfolgung, HP/Schaden, Magic Bolt, Tod | 1–2 Wochen |
| 3 — Survivor-System | XP-Kristalle, Level-ups, drei Angebote, drei Waffen, Wellen & Timer | 2–3 Wochen |
| 4 — Spielinhalte | Weitere Gegnertypen, Elites, Forest-King-Boss, Run-Ende/Belohnungen, drei Quests | 2–3 Wochen |
| 5 — Meta-Progression | Gold, permanente Upgrades, Charakterauswahl, Speichersystem, Hauptmenü, Game-Over | 2–3 Wochen |
| 6 — Polish & Mobile | Grafik, Animationen, SFX, Performance, echtes Smartphone | 1–2 Wochen |

Grobe Orientierung: **9–15 Wochen**. Für einen kompletten Programmieranfänger deutlich länger; ein
fertiges, umfangreiches Spiel ist damit noch nicht gemeint.

---

## 11. Feature-Grenze Version 0.1

Geplanter Umfang des ersten spielbaren Releases:

- Mage als einziger Charakter
- Drei Waffen: Magic Bolt, Fireball, Orbit Blades
- Drei Gegnertypen
- XP und Level-ups
- Eine Map (Verfluchter Wald)
- Ein Boss (The Forest King)
- Run-Ende mit Statistiken und Neustart

Später: permanente Upgrades, vier Charaktere, fünf Maps, Waffen-Evolution, Heimatbasis, Daily Quests.

Zwischenschritt: **Erst muss eine einzelne Minute Kampf Spaß machen.** Daraus wird dann ein vollständiger
zehnminütiger Run gebaut.

---

## 12. Vertical Slice (erstes Entwicklungsziel)

Der erste spielbare Build soll können:

- Einen Magier über eine kleine Waldkarte steuern.
- Fünf bis zehn Skelette verfolgen den Spieler.
- Automatisch magische Projektile schießen.
- Skelette sterben lassen und XP-Kristalle droppen.
- XP sammeln und aufsteigen.
- Zwischen drei Upgrades wählen.
- Gegner mit der Zeit stärker werden.

Wenn das funktioniert und Spaß macht, steht das Fundament.

---

## 13. Entscheidungen vor Entwicklungsstart

Die ursprünglichen Fragen und der aktuelle Stand im Projekt:

| Frage | Optionen | Entscheidung |
| --- | --- | --- |
| Engine | Godot / Unity | **Godot 4.7.2** (siehe `CLAUDE.md`) |
| Grafik | Stylized Low-Poly / Cartoon 3D / Dark Fantasy 3D | **Stylized Low-Poly**, vorerst Godot-Primitives als Platzhalter |
| Programmiererfahrung | Anfänger / etwas / erfahren | offen (nicht projektrelevant) |
| Testplattform | Android / iPhone / PC zuerst | **PC entwickeln, dann Android, später iOS** |

Grundsatz: Das Spiel wird von Anfang an so gebaut, dass neue Waffen, Gegner und Charaktere später ohne
Neuprogrammierung ergänzt werden können — datengetrieben über `data/`.
