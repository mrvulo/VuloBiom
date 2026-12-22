# VuloBiom

Kleines Addon für World of Warcraft: Forever (1.60.1, Interface 16001): die
Biom-Zeile und die Biom-Ausrüstung aus VuloForeverUI für sich allein. Der
Repo-Wurzelordner ist der Addon-Ordner. Antworten auf Deutsch, kurz.

- **`Shared/` nie von Hand ändern.** Das sind Kopien aus
  `../VuloForeverUI/Modules/Minimap/` (`BiomeData`, `Biome`, `BiomeBar`) und
  dessen Sprachdateien. Dort ändern und committen: der Hook
  `tools/hooks/post-commit` dort kopiert, prüft und committet hier von selbst
  (von Hand: `python3 tools/sync.py`).
- Eigenes: `Core.lua` (Wirt für die Kopien, Einstellungen), `Display.lua`
  (Zeile, Verschieben), `Options.lua` (Einstellungsseite des Spiels),
  `Locales.lua` (nur eigene Texte, alle fünf Sprachen).
- Klein halten: kein automatischer Tausch, keine Bewertung, kein Regel-Editor.
- Mit VuloForeverUI zusammen zeigt VuloBiom die Biome, VuloForeverUI blendet
  seine Zeile aus (`MM.BiomeElsewhere` dort).
- Vor jedem Commit: `node tools/check.js` muss `RESULT: OK` melden.
- Nie ein fremdes Addon nennen. Commits deutsch, ohne `Co-Authored-By`.
- Es gelten die Regeln aus `../VuloForeverUI/docs/concepts.md`.
