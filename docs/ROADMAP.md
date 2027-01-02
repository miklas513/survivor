# Roadmap & Backlog — Project Survivor

Abgeleitet aus [`GAME_DESIGN.md`](GAME_DESIGN.md). Dient als persistente Todo-Liste über Sessions hinweg.
Reihenfolge = empfohlene Umsetzungsreihenfolge. Jede Aufgabe ist klein genug für einen Agenten-Durchlauf.

Legende: `[x]` erledigt · `[ ]` offen · **P1/P2/P3** = Priorität.

---

## Status: Vertical Slice (Basis steht)

Der aktuelle Stand deckt den Kern aus GDD §12 ab:

- [x] Player-Bewegung, Dash mit i-frames, Touch-Joystick, Top-Down-Kamera (P1)
- [x] Fünf reguläre Gegnertypen (Skeleton, Goblin, Zombie, Skeleton Champion, Shadow Bat) plus
      Skeleton-Warlord-Mini-Boss, Verfolgung, Kontaktschaden, Tod + XP-Kristall (P1)
- [x] Elite-Framework: gepanzerte Champions ab 04:00, höhere XP, Aura/Optik (P2)
- [x] EnemySpawner mit Ring-Spawn, an Wellen-Parameter gekoppelt (Intervall, Max-Alive, Difficulty) (P1)
- [x] Auto-Attack Magic Bolt mit Zielsuche, Multi-Bolt ab Lv3/5, Damage-Scaling pro Level (P1)
- [x] Zweite Waffe Fireball (AoE, Burn, Unlock/Upgrade über Level-up) (P1)
- [x] Dritte Waffe Orbit Blades (kreisende Klingen, Kontaktschaden mit Ziel-Cooldown) (P1)
- [x] XP-Kristalle mit Magnetismus (`pickup_radius_mult`) (P1)
- [x] RunManager: XP/Level/Kills/Gold/Elapsed, `has_pending_level_up()` / `consume_level_up()`, Run-Erfolge (P1)
- [x] Level-up-Screen mit drei Angeboten, Pause-Handling (P1)
- [x] Sechs passive Upgrades: Magic Bolt, Arcane Power, Swift Hands, Vitality, Quick Feet, Magnetism (P1)
- [x] HUD (HP, Timer, Kills, Gold, XP, Level, Quest-Tracker) und Pause-fähige UI (P1)
- [x] Platzhalter-SFX-Pass über `AudioManager` (Kampf, Pickups, Level-up, Quests, Sieg/Niederlage) (P2)
- [x] Platzhalter-Musik (Menü/Kampf), `Music`-Bus und Musiklautstärke im Settings-Screen (P2)
- [x] Technischer Audio-Mix: Master-HardLimiter (-1 dB) schützt vor Clipping bei vielen SFX (P2)
- [x] Pause-Menü mit Fortsetzen/Neustart/Hauptmenü, HUD-Button und `Esc`/`Pause` (P2)
- [x] Endboss **Forest King** mit Boss-HP-Leiste, telegraphierten Attacken und Rage-Phase (P1)
- [x] Run-Ende-Screen mit Zeit/Kills/Level/Gold/Erfolgen, „Nächster Run“, „Zur Heimatbasis“ und Sieg-/Niederlage-Titel (P1)
- [x] SaveManager (Autoload) mit versioniertem `user://save.cfg`: Gold, permanente Upgrades, Charakter-Unlocks, Best-Run, Quest-Fortschritt (P1)
- [x] Run-Gold-Formel: 2 pro Kill + 5 pro Level über Lv1 + 5 pro Minute, +50 Sieg-Bonus; Vorschau im HUD, Gutschrift via `SaveManager.complete_run` (P1)
- [x] Hauptmenü als Startscene: Goldbestand, Bestes Level, „Spielen“, Upgrades (öffnet die Haven),
      Helden (Charakterauswahl), Quests (Questübersicht) und Einstellungen (Audio) (P1)
- [x] Haven mit fünf Gebäuden und permanenten Upgrades: steigende Goldpreise, Kauf-UI, Anwendung beim Run-Start (P2)
- [x] Mobile-Feinschliff: `expand`-Stretch, randbegrenzter Touch-Joystick und Safe-Area-Insets fürs HUD (P2)
- [x] Headless-Tests für Player, Enemies, Waves, Weapons, Boss, Pause-Menü, UI, Game-Over, SaveManager, Gold-Rewards, Main Menu, Haven, Heroes, Quests, Settings, Audio, Touch-Steuerung, Smoke (P1)

Noch offen für 0.1: Balance-Feintuning, echter Android-Gerätetest und subjektiver Audio-Feinschliff.
Safe-Area-Insets und Touch-Layout sind headless getestet; ein Gerätetest steht noch aus.
Musik (Menü/Kampf), Lautstärke, Mute, Persistenz und Master-Limiter sind umgesetzt.

---

## Milestone 1 — Run komplett machen (GDD §2, §4, §5, Phase 3–4)

### M1.1 Run-Timer & Wellenplan (P1) — erledigt
- [x] `RunManager` um feste Run-Dauer (**600 s**) und `run_won`-Signal/Stat erweitern.
- [x] `scripts/managers/wave_manager.gd` einführen: Schedule
      `00:00 schwach → 02:00 stärker → 04:00 Elites → 06:00 dichter → 08:00 Mini-Boss → 10:00 Endboss`.
- [x] Spawner an Wellen-Parameter koppeln (Gegnertyp, Rate, Max-Alive, Difficulty) statt nur Zeit-Lerp.
- [x] HUD zeigt verbleibende Zeit bzw. nächste Welle (Timer existiert bereits via `elapsed_changed`).
- [x] Test `tests/test_wave_manager.tscn` für Schedule-Übergänge (headless, `--fixed-fps 60`).

Wellen liegen datengetrieben in `data/waves/*.tres` (`WaveDefinition`). Elite- und Boss-Gegner sind in
M1.5/M1.6 umgesetzt. Die 08:00-Mini-Boss-Welle spawnt den **Skeleton Warlord** einmalig aus einer eigenen
Definition; reguläre Gegner spawnen weiter. Der Warlord hat `spawn_weight = 0.0` und taucht daher nie im
normalen Pool auf. Test: `tests/test_miniboss.tscn`.

### M1.2 Waffe: Fireball (P1) — erledigt
- [x] `data/weapons/fireball.tres` + `scripts/weapons/fireball_weapon.gd` + `scenes/weapons/fireball.tscn`.
- [x] Projektil explodiert beim Aufprall, Flächenschaden, Burn über Zeit.
- [x] Level-Scaling: mehr Explosionen / größerer Radius / höherer Brandschaden.
- [x] Upgrade-Eintrag „Fireball“ (unlock bei Lv1, danach Waffenlevel) in `data/upgrades/`.
- [x] Test erweitern: Feuerball trifft mehrere Ziele (`tests/test_fireball.tscn`).

Fireball ist eine zweite, anfangs gesperrte Waffe am Spieler (`FireballWeapon`). Der erste
Upgrade-Pick entsperrt sie, danach erhöht jeder Pick das Waffenlevel (max. 5). Werte stehen
datengetrieben in `data/weapons/fireball.tres` (`WeaponDefinition`).

### M1.3 Waffe: Orbit Blades (P1) — erledigt
- [x] `data/weapons/orbit_blades.tres` + `scripts/weapons/orbit_blades.gd` + Scene.
- [x] Schwerter kreisen um den Spieler, verursachen Kontaktschaden mit Cooldown pro Ziel.
- [x] Level-Scaling: Anzahl / Orbit-Radius / Rotationsgeschwindigkeit.
- [x] Upgrade-Eintrag „Orbit Blades“.
- [x] Test: Umlaufende Klinge trifft Dummy-Ziel.

Orbit Blades ist die dritte, anfangs gesperrte Waffe (`OrbitBlades`) am Spieler. Klingen werden zur
Laufzeit als `Area3D` erzeugt und kreisen auf y = 1.2 um den Spieler. Anzahl = Waffenlevel (max. 5),
Radius und Winkelgeschwindigkeit steigen pro Level; Kontaktschaden hat einen Cooldown pro Ziel.
Der erste Upgrade-Pick entsperrt die Waffe, danach erhöht jeder Pick das Waffenlevel.

### M1.4 Gegnervielfalt (P2) — erledigt
- [x] Gegner-Definitionen datengetrieben (`data/enemies/*.tres`): HP, Speed, Schaden, XP, Verhalten.
- [x] **Goblin**: schnell, wenig HP, aggressiv.
- [x] **Zombie**: langsam, viel HP.
- [x] **Shadow Bat**: fliegend, ignoriert Hindernisse (Kollision anpassen).
- [x] Spawner wählt Typen nach Wellenplan/Gewichtung.
- [x] Test: jeder Typ spawnt, verfolgt, stirbt, droppt XP.

`EnemyDefinition` (`data/enemies/enemy_definition.gd`) hält die Werte; die vier `.tres` verweisen per
`scene_path` auf ihre Szene. Der Spawner lädt alle Definitionen, schaltet sie über `unlock_time`
(0 / 120 / 240 / 360 s, passend zum Wellenplan) frei und zieht per `spawn_weight`. `behavior = flyer`
nimmt der Shadow Bat die Welt-Kollisionsschicht, sodass sie Bäume ignoriert. Test:
`tests/test_enemy_variety.tscn`.

### M1.5 Elites (P2) — erledigt
- [x] Elite-Framework (Skalierung + Aura/Optik + bessere Drops).
- [x] Erster Elite: **Skeleton Champion** (mehr HP, gepanzert, schwerer Treffer).
- [x] Spawn ab 04:00 gemäß Schedule; HUD zeigt aktuelle Welle inkl. Elite-Hinweis.
- [x] Test: Elite spawnt, hat erhöhte Werte, droppt mehr XP.

`EnemyDefinition` hat jetzt `is_elite` und `damage_reduction`; der Champion nutzt beides. Er ist ab 240 s
im gewichteten Spawn-Pool (Gewicht 0.25), während Elite-Wellen Elite-Gewichte ×3 nehmen. Er hat 240 HP,
30 % Rüstung, 18 Kontaktschaden und droppt einen 6-XP-Kristall. Das HUD zeigt zusätzlich die aktuelle Welle.
Test: `tests/test_elites.tscn`.

### M1.6 Boss: The Forest King (P1 für 0.1) — erledigt
- [x] `scenes/bosses/forest_king.tscn` + `scripts/bosses/forest_king.gd` + Boss-HP-Leiste.
- [x] Telegraphed Attacks: **Bodenstacheln** (Markierung → Treffer), **Beschwörung**, **Charge**, **Rage**.
- [x] Angriffe klar sichtbar/ausweichbar; kein unfaire Zufallsschaden.
- [x] Spawn bei 10:00; Sieg beendet den Run als Erfolg.
- [x] Test: Boss spawnt, Attacken werden angekündigt, HP-Leiste reagiert.

Der Forest King hat 2500 HP, 15 % Rüstung und kämpft in vier telegraphierten Attacken: Bodenstacheln
(rote Markierung, Treffer nur wenn man stehen bleibt), Beschwörung (drei Skelette), Charge (rote Linie)
und Rage unter 40 % HP (schneller, stärker, Aura). Der Spawner setzt ihn bei 10:00 ein, das HUD zeigt
Name und HP-Leiste. Sein Tod ruft `RunManager.end_run(true)` auf; der Game-Over-Screen zeigt bereits
„Sieg!“. Test: `tests/test_boss.tscn`.

### M1.7 Run-Ende: Sieg & Statistik (P1) — erledigt
- [x] `RunManager.end_run(victory: bool)`; Game-Over-Screen unterscheidet Niederlage/Sieg.
- [x] Statistiken: Zeit, Kills, Level, Gold, Erfolge.
- [x] Buttons: „Nächster Run“ (vorhanden) und „Zur Heimatbasis“ (Platzhalter bis Meta-Menü).
- [x] Test: Sieg-Pfad zeigt korrekte Werte und Buttons.

Der Run-Ende-Screen zeigt beide Pfade mit Zeit, Kills, Level, Gold und erreichten Erfolgen. Erfolge werden
im `RunManager` vergeben: Erster Kill, 50/150 Kills, Level 5/10, 5 Minuten überlebt und Waldkönig besiegt.
`SaveManager.complete_run` übernimmt sie beim Run-Ende dedupliziert in den Save. „Nächster Run“ startet
die Szene neu; „Zur Heimatbasis“ öffnet die Haven. Test: `tests/test_game_over.tscn` prüft Niederlage
und Sieg inklusive aller Labels, Buttons und persistierter Erfolge.

---

## Milestone 2 — Meta-Game & Menüs (GDD §6, §8, Phase 5)

### M2.1 SaveManager (P1) — erledigt
- [x] `scripts/managers/save_manager.gd` (Autoload) mit `user://save.cfg` (ConfigFile).
- [x] Speichert: Gold, permanente Upgrades, Charakter-Unlocks, Best-Run, Quest-Fortschritt.
- [x] Versioniertes Schema + Migration/Defaults; Test für Speichern/Laden.

`SaveManager` ist der zweite Autoload und kapselt `user://save.cfg` (Schema-Version 2, mit Sicherungskopie). API für Gold
(`get_gold`, `add_gold`, `stage_spending`), permanente Upgrades, Charakter-Unlocks, Quest-Fortschritt und
Best-Run; alle Änderungen werden sofort gespeichert. Fehlende oder ältere Felder werden beim Laden mit
Defaults ergänzt (Mage ist immer freigeschaltet). Der Run-Ende-Screen meldet das Ergebnis an
`SaveManager.complete_run`, das den Best-Run pflegt und die Gold-Belohnung gutschreibt; Best-Run ist Sieg
vor Zeit vor Kills vor Level. Test: `tests/test_save_manager.tscn` prüft Defaults, Speichern/Laden,
Best-Run-Auswahl, Migration und Isolation vom echten Save.

### M2.2 Gold & Belohnungen (P1) — erledigt
- [x] Gold beim Run-Ende vergeben (statt `gold = kills`); Formel an Zeit/Kills/Level koppeln.
- [x] Gold im HUD/Game-Over anzeigen; Bestand persistieren.
- [x] Test `tests/test_gold_rewards.tscn`: Formel, Gutschrift, Best-Run und Save/Load.

Formel: `2 × Kills + 5 × (Level − 1) + 5 × volle Minuten`, bei Sieg zusätzlich `+50`. Das HUD zeigt die
Vorschau als `Gold: +N`; der Game-Over-Screen zeigt Belohnung und neuen Gesamtbestand (`Bestand: N`).
`RunManager.end_run` schreibt den finalen Reward in die Stats, `SaveManager.complete_run` schreibt ihn
einmalig gut und aktualisiert den Best-Run.

### M2.3 Hauptmenü (P1) — erledigt
- [x] `scenes/main_menu/main_menu.tscn`: Play, Heroes, Upgrades, Quests, Settings.
- [x] Goldbestand + Spielerlevel anzeigen; „Play“ startet `game.tscn`.
- [x] Projekt-Startscene auf Main Menu umstellen (Editor-Start bleibt testbar).

Das Hauptmenü ist jetzt die Projekt-Startscene und zeigt Gold sowie das beste erreichte Level aus dem
`SaveManager`. „Spielen“ startet einen frischen Run in `game.tscn`; Helden, Upgrades, Quests und
Einstellungen öffnen ihre Meta-Screens. Test:
`tests/test_main_menu.tscn` prüft Startscene, Anzeige und Buttons.

### M2.4 Pause-Menü (P2) — erledigt
- [x] Pause-Button im HUD (oben rechts), Overlay mit Fortsetzen/Neustart/Hauptmenü.
- [x] Nutzt `get_tree().paused` konsistent mit Level-up/Game-Over.
- [x] `Esc`/`Pause` toggelt, Touch-Joystick wird freigegeben, andere Overlays blockieren das Öffnen.
- [x] Neustart/Hauptmenü räumen den Run über `RunManager.abort_run()` ab.

Das Pause-Menü (`scenes/ui/pause_menu.tscn`, `PROCESS_MODE_ALWAYS`, Layer 15) ist in `game.tscn`
eingebunden. Der HUD-Button „II“ öffnet es; „Fortsetzen“ entpausiert, „Neustart“ lädt die Szene neu und
„Hauptmenü“ wechselt zurück. Test: `tests/test_pause_menu.tscn` prüft Öffnen/Schließen, Pause-Zustand,
Button-Beschriftungen, Joystick-Reset und `abort_run`.

### M2.5 Haven & permanente Upgrades (P2) — erledigt
- [x] Haven-Menü mit Gebäuden: Blacksmith, Arcane Library, Training Grounds, Adventurer Guild, Portal.
- [x] Permanente Upgrades: Strength +2 % Dmg, Vitality +5 HP, Agility +2 % Move,
      Fortune +2 % Rare-Drop, Magnetism +5 % Pickup-Radius.
- [x] Steigende Goldpreise; Werte beim Run-Start anwenden.
- [x] Test: Kauf zieht Gold ab, erhöht Wert, Preis steigt, Save/Load hält.

Die Haven (`scenes/haven/haven.tscn`) lädt fünf datengetriebene Definitionen aus `data/haven/*.tres`
(`PermanentUpgradeDefinition`). Jede Stufe kostet `50 + 25 × aktuelle Stufe`, maximal Stufe 10.
`PermanentUpgradeCatalog` übernimmt Preis, Kauf, Speicherung über `SaveManager` und wendet die Boni beim
Run-Start in `game.gd` an. Test: `tests/test_haven.tscn` prüft Preise, Käufe, Persistenz und die
Run-Start-Werte (Damage, HP, Move, Pickup-Radius, Rare-Drop).

### M2.6 Charaktere & Unlocks (P3) — erledigt
- [x] Charakter-Definitionen (`data/characters/*.tres`) mit Startwaffe und Stat-Modifikatoren.
- [x] Mage-Startwerte an GDD §3 anpassen.
- [x] Knight (Sword Slash), Rogue (Dagger Throw), Druid (Nature Orb) spielbar.
- [x] Unlock-Bedingungen: Knight = Mage Lv15, Rogue = 500 Kills, Druid = Forest King besiegt.

`CharacterDefinition` + `CharacterCatalog` laden vier datengetriebene Helden. Alle vier sind
spielbar; Magier (+20 % Schaden, −10 % max. HP); Ritter, Schurkin und Druidin werden über Lebenszeit-Kills,
höchstes Level und Boss-Siege freigeschaltet. Die
Heldenauswahl (`scenes/heroes/heroes.tscn`) ist über das Hauptmenü erreichbar; die gewählte Figur wird im
Save gehalten und vor den Haven-Boni auf den Spieler angewendet. Test: `tests/test_heroes.tscn`.

---

## Milestone 3 — Quests & Inhalte (GDD §7, Phase 4) — erledigt

- [x] `QuestManager` + `data/quests/*.tres`; drei einfache Herausforderungen für 0.1 (keine Dailies).
- [x] Forest-Hauptquest: Wald betreten → 100 Skelette → 3 verfluchte Kristalle → Forest King → Mine freischalten.
- [x] Achievement-/Meilenstein-Tracking: Lebenszeit-Zähler (Kills, Max-Level, Boss-Siege) und
      persistente Erfolge im Save; eine eigene Meta-UI für die Erfolgsliste bleibt optional.
- [x] Quest-UI im Hauptmenü und als Ingame-Hinweis.

`QuestManager` lädt sieben datengetriebene Quests (`data/quests/*.tres`): die vierteilige
Forest-Hauptquest und drei Herausforderungen (100 Kills, Level 10, 5 Minuten). Die Hauptquest schaltet
sich linear weiter; Abschlüsse und Goldbelohnungen werden im Save persistiert. Bei der Skelettstufe
spawnt `CursedCrystalSpawner` drei einsammelbare Kristalle; der Waldkönig schaltet die Vergessene Mine
frei. Die Questübersicht ist über das Hauptmenü erreichbar, das HUD zeigt den aktiven Hauptquest-Schritt.
Test: `tests/test_quests.tscn`.

---

### Rückmeldung nach dem Spielen (Miklas, 01.01.2027)

Gespielt mit voll ausgebautem Helden auf der höchsten wählbaren Schwierigkeit, zwei Minuten im Endlosmodus, im Stehen.

- [ ] **Schwere Stufen sind viel zu leicht (P1):** Gegner haben etwa 300 % mehr Leben und sterben trotzdem sofort.
- [ ] **Viel mehr Gegner auf schweren Stufen und im Endlosmodus (P1):** Bisher steigen nur Leben, Schaden und Belohnung. Die Anzahl ist auf allen
  Stufen gleich, und der Endlosmodus bleibt bei den Werten der Boss-Welle stehen (im Wald höchstens 88 Gegner, einer alle 0,68 Sekunden).
  Vorher prüfen, wie viele Gegner ein Handy flüssig schafft (siehe Object Pooling).
- [ ] **Gegner müssen den Helden erreichen (P1):** Wer voll ausgebaut ist, darf nicht einfach stehen bleiben können.
- [ ] **Mini-Boss macht scheinbar keinen Schaden (P1):** Ursache noch offen. Prüfen, ob er den Helden nie erreicht, zu früh stirbt,
  die Rüstung zu viel abfängt oder ein Fehler vorliegt.
- [ ] **Mit voll ausgebautem Helden testen (P1):** Die Balance auch mit voller, verbesserter Ausrüstung samt Runen und allen Heimat-Upgrades prüfen,
  auf jeder Schwierigkeit und im Endlosmodus.
- [ ] **Knopf „Run beenden“ (P1):** Im Endlosmodus den Run jederzeit beenden, Belohnung behalten und das Ergebnis sehen. Bisher speichert nur
  „Hauptmenü“ oder „Neustart“ in der Pause den Endlos-Run, ohne dass es dort steht und ohne Ergebnis.
- [ ] **Menge der Rohstoffe prüfen (P2):** Es kommen sehr viele. Miklas schaut noch, ob es zu viele sind. Mehr Gegner bringen auch mehr Rohstoffe,
  deshalb erst nach der Gegnerzahl anpassen.
- [ ] **Schmied als eigener Ort (P1):** Items mit Rohstoffen verbessern. Das gibt es schon (bis Stufe 10), es ist aber nur über den Knopf im
  Ausrüstungsmenü erreichbar und wurde nicht gefunden. Mit Miklas klären: eigenes Gebäude auf der Startseite oder zusätzliche Verbesserungen.
- [ ] **Grafik noch einmal überarbeiten (P1):** Sie sieht immer noch schlecht aus. Vorher mit Miklas klären, was am meisten stört
  (Run, Figuren, Menüs oder Stadt).

Weitere Wünsche vom selben Tag:

- [ ] **Nur gefundene Items herstellen (P1):** Der Schmied bietet nur an, was man schon einmal gefunden hat. Festlegen, was als gefunden zählt
  (Platz, Set und Seltenheit) und ob Gekauftes mitzählt. Was in alten Spielständen schon im Inventar liegt, gilt als gefunden.
- [ ] **Nur gefundene Runen herstellen (P1):** Dasselbe für Runen. Bisher gibt es sie nur beim Schmied und am Markt, also müssen sie zuerst
  auch im Run zu finden sein. Runen, die man schon besitzt, gelten als gefunden.
- [ ] **Ausrüstung zerlegen (P1):** Items beim Schmied zerlegen und dafür Runen passend zur Seltenheit bekommen: je seltener, desto besser.
  Eingesetzte Runen gehen dabei nicht verloren. Mit Miklas klären, ob es auch Rohstoffe zurückgibt.
- [ ] **Bauen dauert etwas (P1):** Ein Ausbau in der Stadt braucht Zeit, am Anfang etwa eine Minute und mit jeder Stufe länger, aber nie ewig.
  Die Zeit läuft auch weiter, wenn das Spiel zu ist. Mit Miklas klären, wie lange die höchste Stufe dauert.

### Farmen, Schmied und Stadt (Wunsch von Miklas, 01.01.2027)

- [x] Rohstoffe fallen auf allen normalen Karten; das „Tal der Rohstoffe“ und die Stadtverteidigung sind auf Wunsch wieder entfernt (P1)
- [x] Schmied: Ausrüstung herstellen (Platz, Set und Seltenheit wählbar) und bis Stufe 10 verbessern (P1)
- [ ] Schmiedepreise nach echtem Spielen anpassen (P1)
- [x] Sechs Materialien: Holz, Stein, Erz, Leder, Kräuter, Kristall (P1)
- [x] Stadt: Burg, Sägewerk, Steinbruch, Mine, Lagerhaus und Köhlerei, produziert auch offline, ohne Reset oder Verlust (P1)
- [x] Stadt als richtiges Stadtbild: antippbare Gebäude, die mit ihrer Stufe anders aussehen (P1)
- [x] Vergleich mit der angelegten Ausrüstung überall, wo es Ausrüstung gibt (P1)
- [ ] Ideen für den Incremental-Teil mit Miklas besprechen, ohne Reset (P2)
- [x] Runen: beim Schmied aus Stein, Gold und Kristall herstellen, in Ausrüstung einsetzen und jederzeit kostenlos wieder herausnehmen (P2)
- [x] Markt: Material tauschen und täglich wechselnde Ausrüstung, Runen und Materialbündel für Gold kaufen (P2)

## Später (nach 0.1)

### Als Nächstes (Wünsche von Miklas, 28.12.2026)

Nur die abgehakten Punkte sind gebaut. Offene Fragen vor dem Bauen mit Miklas klären.

- [x] **Ziele, zu denen man hinläuft:** Lichtsäule, leuchtender Bodenring und Symbol über jedem Ziel, dazu Pfeile mit Entfernung am
  Bildschirmrand und eine kurze Erklärung beim ersten Mal. Aufträge geben mit 35 % Chance ein Item, und etwa zweimal pro Run
  erscheint eine bewachte Schatztruhe, die immer ein Item enthält.
- [x] **Eigenes Item pro Boss:** jeder der acht Endbosse hat einen einzigartigen Schatz mit eigenem Effekt, zum Beispiel Dornen bei Treffern
  oder eine Feuerspur beim Dash. Der erste Sieg bringt ihn sicher; die Sammlung „Boss-Schätze“ im Ausrüstungsmenü zeigt, was noch fehlt.
  Die Hydraklauen sind entschärft: Ihre Giftspucke trifft nicht mehr selbst, sondern vergiftet nur noch leicht (zwei Köpfe alle 6 Sekunden).
- [x] **Ausrüstung sichtbar machen:** Beute springt mit Lichtstrahl aus dem Boss, ein Banner nennt das Item, das Rundenende listet
  alles auf und das Hauptmenü zeigt neue Items an. Die Ausrüstung vergleicht jedes Item, legt auf Knopfdruck die besten an und ist
  am Helden selbst zu sehen, im Menü und im Run.
- [x] **Ausrüstung pro Held:** ein gemeinsames Inventar, aber jeder Held trägt seine eigenen sechs Items. Angelegtes aus alten
  Spielständen gehört dem dort gewählten Helden; im Menü wechselt man zwischen den Helden und sieht, wer ein Item gerade trägt.
- [x] **Haustiere:** Fuchs (sammelt XP), Glühwürmchen-Fee (heilt), Eule (markiert den gefährlichsten Gegner) und Wolf (kämpft mit).
  Der Fuchs kommt nach dem ersten Boss-Sieg gratis mit, die anderen werden durch Ziele entdeckt und mit Gold gekauft. Im Menü
  „Haustiere“ steigen sie bis Stufe 5 auf.
- [x] **Mehr und andere Hindernisse:** jede Karte spielt sich jetzt anders: Dornenhecken, Stollen mit Sprengfässern, Eisflächen, Lavaflüsse mit
  Brücken, Schlammfelder, Ruinen mit Stachelfallen, Schlossräume mit einstürzenden Mauern und Risse zum Teleportieren. Nichts kann stecken bleiben;
  Zerstörtes kommt erst wieder, wenn es außer Sicht ist.

### Weitere Punkte

- [x] Ultra-Waffen: jede der neun Waffen verschmilzt mit ihrem Passiv, wenn beide Stufe 5 haben (z. B. Fireball + Flame Tome → **Inferno**).
- [x] Weitere Waffen: Chain Lightning, Poison Nova, Meteor Strike.
- [x] Zweite Karte: Vergessene Mine mit eigenen Gegnern, Mini-Boss und Endboss.
- [x] Dritte und vierte Karte: Eislande und Inferno mit eigenen Gegnern, Mini-Bossen und Endbossen.
- [x] Zweiter Pfad: Giftsumpf, Wüstengräber, Geisterschloss und Schattenreich mit eigenen Gegnern, Bossen und je einer Sonderregel.
- [x] Gold-Shop erweitert: Angriffstempo, Präzision, Brutalität, Goldgier, Weisheit, Neue Karten und Startlevel.
- [x] Entdecken: Waffen, Passive, Ultra-Paare und Helden bleiben bis zum Fund geheim; Helden kosten Gold; Dash-Anzeige.
- [x] Schreine und Nebenaufträge im Run (Portale, Jagd, Unverletzt, Kreis halten).
- [x] Drei Schwierigkeitsstufen je Karte und Endlosmodus mit Rekord.
- [x] Ausrüstung: sechs Plätze, zufällige Werte, vier Sets, Beute von Bossen.
- [x] Alles auf Maximum: ein Level-up bietet dann Gold (+25) oder Leben (30 % Heilung, +10 maximale Lebenspunkte) an.
- [x] Startseite als Stadt von oben: Jedes Gebäude (Stadttor, Taverne, Schmiede, Zwinger, Magierturm, Schwarzes Brett) führt zu einem Bildschirm.
- [x] Alle Menüs hinter der Stadt im Stil der Stadt: Jedes hat einen eigenen Raum (Stadttor, Taverne, Schmiede, Zwinger, Turmstube, Schwarzes Brett, Schreibtisch, Schatzkammer) mit Holz, Leder und Pergament. Listen lassen sich jetzt auch auf den Karten selbst mit dem Finger ziehen.
- [x] Gemalte Bilder für alle Helden, Haustiere, Item-Arten und Boss-Schätze statt der flachen Zeichnungen: 25 düstere Miniaturen mit echtem Material, Licht und Schatten. Jedes ist auch klein an Umriss und Farbe zu erkennen.
- [x] Der Run im selben Stil: ruhige Anzeigen aus dunklem Eisen, Tafeln aus Holz, Leder und Pergament für Level-up, Pause, Ergebnis und Beute. Alle Upgrades, Ultra-Waffen, Heimat-Upgrades, Karten und Ziele haben gemalte Bilder; Ultra-Waffen erkennt man am goldenen Stachelring.
  Das düstere, detailreiche Nachtbild ist aus eigenen 3D-Modellen vorberechnet und gibt den neuen Stil vor.
- [x] Alles auf Maximum: ein Level-up bietet dann Gold (+25) oder einen Heiltrank (heilt fest 30 Lebenspunkte, ohne Bonus auf das Maximum) an.
- [ ] Weitere Bosse und Elite-Varianten.
- [ ] Gespeicherte Erfolge im Menü auflisten (optional).
- [ ] Object Pooling für Gegner/Projektile.
- [ ] Finaler Audio-Mix, Animationen, Partikel, echte Audio- und Low-Poly-Assets.
- [ ] Performance-Profiling und Test auf echtem Android-Gerät; danach iOS.

### Neue Ideen (Vorschläge vom 28.12.2026, noch nicht freigegeben)

Vorschläge aus der Umsetzung der Wünsche oben. Nichts davon wird gebaut, bevor Miklas es ausgewählt hat.
Aufwand: **S** klein, **M** mittel.

Empfohlen als Erstes:

- **Test auf einem echten Android-Handy (S):** alle neuen Inhalte liefen bisher nur auf dem PC und in Simulationen.
  Lesbarkeit, Bildrate und Bedienung mit dem Daumen sind offen.
- **Wüstengräber und Geisterschloss prüfen (S):** Test-Bots haben dort nie gewonnen. Vielleicht sind die beiden Karten zu schwer;
  das zeigt nur Spielen von Hand.
- **Aufräumen im Inventar (S):** alle gewöhnlichen oder schwächeren Items auf einmal verkaufen, Lieblingsitems sperren.
- **Hinweis nach dem Run (S):** das Ergebnis zeigt auch neu entdeckte Haustiere, nicht nur Items.

Mehr Gründe zu spielen:

- **Mini-Boss-Schätze (M):** auch jeder Mini-Boss bekommt ein eigenes Item, etwas schwächer als die der Endbosse.
- **Belohnung für alle acht Boss-Schätze (S):** zum Beispiel ein besonderes Aussehen für den Helden.
- **Truhen in drei Stufen (S):** Holz, Silber und Gold, mit stärkeren Wächtern und besserer Beute.
- **Tägliche Herausforderung (M):** jeden Tag eine feste Karte mit einer Sonderregel und einer Belohnung.
- **Items verbessern (M):** überflüssige Items zerlegen und mit dem Material Lieblingsitems aufwerten.

Mehr Abwechslung im Run:

- **Aufträge mit einem Ort (M):** eine Karawane begleiten, ein Dorf verteidigen oder Gefangene befreien.
- **Zufällige Ereignisse (M):** Goldregen, Nebel oder ein Händler, bei dem man im Run Gold ausgibt.

Aussehen:

- **Fee als Licht im Schattenreich (S):** sie vergrößert dort die Sicht, damit die Wahl des Haustiers von der Karte abhängt.
- **Held mit Ausrüstung im Heldenmenü (S):** dort ist er bisher nur ohne seine Items zu sehen.
- **Farben für Haustiere (S):** freischaltbar durch gemeinsame Siege.

---

## Offene Design-Entscheidungen

- **Waffen-Max-Level:** entschieden am 27.12.2026: Für 0.1 bleibt es bei Level 5. Das im GDD
  genannte Level 8 für Magic Bolt (inkl. Explosion) ist nicht Teil von 0.1.
- **Gold-Ökonomie:** Run-Formel für 0.1 festgelegt (2/Kill, 5/Level über Lv1, 5/Minute, +50 Sieg).
  Haven-Preise: `50 + 25 × aktuelle Stufe`, maximale Stufe 10.
- **Run-Dauer:** exakt 600 s inkl. Boss, oder Boss-Spawn bei 10:00 mit Sieg erst nach Boss-Tod?
- **Sieg/Niederlage-Flow:** Nach Boss-Sieg direkt Game-Over-Screen oder kurze Victory-Sequenz?
- **Charakter-Freischaltung:** global im Save umgesetzt (M2.6); Unlock-Fortschritt basiert auf
  Lebenszeit-Kills, höchstem Level und Boss-Siegen.

---

## Nächste drei Aufgaben (empfohlen)

1. **Schwere Stufen und Endlosmodus** — mehr Gegner, Mini-Boss-Schaden, geprüft mit voll ausgebautem Helden.
2. **Knopf „Run beenden“ und Schmied als eigener Ort.**
3. **Grafik-Durchgang** — danach Menge der Rohstoffe nachstellen.
- [x] Magier als klares, rundes 3D-Modell; alles andere behält seinen Stil (P1)
- [x] Ritter im selben klaren 3D-Stil (P1)
- [x] Jede Klasse hat genau ein Aussehen, Ausrüstung ist am Helden nicht mehr sichtbar (P1)
