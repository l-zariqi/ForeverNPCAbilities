# Forever NPC Abilities

Adds known NPC abilities to in-game tooltips, including icons and available details such as range, cast time, spell school, and dispel type.
Ability icons can be hidden in the addon options.

![Tooltip abilities](https://media.forgecdn.net/attachments/2179/310/screenshot-2026-11-09-230918-png.png) ![Instance Abilities window](https://media.forgecdn.net/attachments/2373/674/screenshot-2026-12-10-190810-png.png)

## Install

### [CurseForge](https://www.curseforge.com/wow/addons/forever-npc-abilities)

- Install through the CurseForge app, or install it manually by extracting the projects .ZIP files into WoW's Interface/AddOns folder.

## Ability data

The catalog shows abilities for listed friendly, neutral, hostile, and vehicle NPCs. Mappings come from Wowhead Forever NPC pages, limited to the 4,472 spells in the completed scan and including all embedded ability modes. Spell data comes from Wago.Tools and the game client; some descriptions may be unavailable.

Descriptions appear with the configured keybind or can be shown always. Known and observed abilities can be sorted separately by default order, name, or spell ID; entries without IDs sort last by ID.

Optional cooldowns and fixed mana, focus, and energy costs come from Wago.Tools build `1.60.1.71139` and may differ from actual NPC behavior.

To regenerate details and descriptions from the completed scraper progress and Wago exports:

```powershell
python tools\build_wago_extra_details.py --progress "C:\path\to\progress.json" --tables "C:\path\to\wago tables"
python tools\build_wago_descriptions.py --progress "C:\path\to\progress.json" --tables "C:\path\to\wago tables" --english "C:\path\to\Spell.csv" --german "C:\path\to\Spell_deDE.csv"
```

Descriptions with unresolved values are omitted unless a safe fallback is available. The addon uses client descriptions where available.

## Localization and spell data

English and German spell text and supplemental descriptions are stored separately in `Database/runtime/`; `spell_details.lua` contains shared data. German interface translations are in `Locales/DE.lua`, with English as the fallback.

Regenerate metadata with `python tools\build_localized_spell_metadata.py`; use `--part en`, `--part de`, or `--part details` for individual files. The description generator also accepts `--part en` or `--part de`, leaving the combined source JSON unchanged. Adding a language requires translations, localized data, locale selection, a spell loader, and generator support.

`Database/sources/` contains generator data; `Database/legacy/` contains historical snapshots. Neither is loaded by the addon. The separate `ForeverNPCAbilityReverseLookup` project can cross-check NPC pages; its `--old-index` input is `Database/legacy/npc_ability_users.json`. Re-imports can reintroduce conflicts, so rerun its filter against a completed cross-check and preserve the removal report.

## Commands

- `/fna status` reports whether the core and tooltip hook loaded.
- `/fna debug` adds the hovered NPC ID and catalog counts to its tooltip. The setting is saved between sessions.
- `/fna dungeon` opens or closes the standalone instance ability browser. Its open state and selected instance are restored after reloading the UI.
- `/fna options` opens the addon settings.
- If unit visibility is restricted, debug mode reports this and the addon skips its ability list for that tooltip.

## Contributors

- German (`deDE`) localisation by [byi77](https://github.com/byi77).
