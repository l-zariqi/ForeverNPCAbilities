#!/usr/bin/env python3
"""Generate safely resolvable Wago descriptions for completed spell targets."""

import argparse
import csv
import json
import re
from decimal import Decimal
from pathlib import Path

from build_wago_extra_details import BUILD, load_targets
from update_wago_spells import lua_quote, write_atomic

ROOT = Path(__file__).resolve().parents[1]
TOKEN = re.compile(r"\$(?:d(?![A-Za-z0-9])|t[1-9](?![A-Za-z0-9])|s[1-9](?=%))")


def read_csv(path, required):
    with path.open(encoding="utf-8-sig", newline="") as handle:
        reader = csv.DictReader(handle)
        missing = set(required) - set(reader.fieldnames or [])
        if missing:
            raise ValueError(f"{path}: missing columns {', '.join(sorted(missing))}")
        return list(reader)


def unique_index(rows, key):
    index = {}
    for row in rows:
        value = key(row)
        if value in index:
            raise ValueError(f"Ambiguous duplicate Wago record: {value}")
        index[value] = row
    return index


def duration_text(milliseconds, language):
    if milliseconds % 3600000 == 0:
        amount, unit = milliseconds // 3600000, "hour"
    elif milliseconds % 60000 == 0:
        amount, unit = milliseconds // 60000, "minute"
    else:
        amount, unit = Decimal(milliseconds) / 1000, "second"
    value = str(amount)
    if "." in value:
        value = value.rstrip("0").rstrip(".")
    if language == "de":
        return value.replace(".", ",") + " " + {"hour": "Std.", "minute": "Min.", "second": "Sek."}[unit]
    return value + " " + unit + ("" if amount == 1 else "s")


def resolve_description(text, language, misc, durations, effects, spell_id):
    text = text.strip()
    if not text:
        return None

    def replace(match):
        token = match.group()
        if token == "$d":
            row = misc.get(spell_id)
            duration = row and durations.get(int(row["DurationIndex"]))
            if not duration:
                return token
            ms = int(duration["Duration"])
            if (ms <= 0 or int(duration["DurationPerLevel"]) != 0
                    or int(duration["DurationPerResource"]) != 0
                    or int(duration["MaxDuration"]) not in (0, ms)):
                return token
            formatted = duration_text(ms, language)
            if formatted.endswith(".") and match.string[match.end():].startswith("."):
                return formatted[:-1]
            return formatted
        effect = effects.get((spell_id, int(token[2]) - 1))
        if token.startswith("$s"):
            if not effect or effect["Effect"] != "6" or effect["EffectAura"] != "137":
                return token
            scaling_fields = ("EffectRealPointsPerLevel", "EffectPointsPerResource",
                              "BonusCoefficientFromAP", "Coefficient", "Variance",
                              "ResourceCoefficient", "ScalingClass")
            if any(Decimal(effect[field]) != 0 for field in scaling_fields):
                return token
            base = Decimal(effect["EffectBasePointsF"])
            if not base.is_finite() or base >= 0 or base != base.to_integral_value():
                return token
            return str(abs(int(base)))
        ms = int(effect["EffectAuraPeriod"]) if effect else 0
        if ms <= 0:
            return token
        seconds = format(Decimal(ms) / 1000, "f")
        if "." in seconds:
            seconds = seconds.rstrip("0").rstrip(".")
        return seconds.replace(".", ",") if language == "de" else seconds

    result = TOKEN.sub(replace, text)
    return None if "$" in result else result


def description_from_row(row, language, misc, durations, effects, spell_id):
    description = row["Description_lang"].strip()
    aura = row["AuraDescription_lang"].strip()
    text = description or aura
    if not text:
        return None
    resolved = resolve_description(text, language, misc, durations, effects, spell_id)
    if resolved is not None:
        return resolved
    chilled = {
        "en": (
            "Time between attacks increased by $s1%.\nMovement speed reduced by $s2%.",
            "Time between attacks increased by 25%.\nMovement speed reduced by 30%.",
        ),
        "de": (
            "Zeit zwischen Angriffen um $s1% erhöht.\nBewegungstempo um $s2% verlangsamt.",
            "Zeit zwischen Angriffen um 25% erhöht.\nBewegungstempo um 30% verlangsamt.",
        ),
    }
    template = chilled.get(language)
    if spell_id == 15850 and template and text.replace("\r\n", "\n") == template[0]:
        return template[1]
    # This periodic effect has a spell-power coefficient, so omit the variable
    # damage amount rather than presenting its base points as a fixed value.
    burning_tar = {
        "en": ("$s1 Fire damage inflicted every $t1 sec.", "Fire damage inflicted every $t1 sec."),
        "de": ("Alle $t1 Sek. $s1 Punkt(e) Feuerschaden zugefügt.", "Alle $t1 Sek. Feuerschaden zugefügt."),
    }
    effect = effects.get((spell_id, 0))
    template = burning_tar.get(language)
    if (spell_id == 14797 and template and text == template[0] and effect
            and effect["Effect"] == "6" and effect["EffectAura"] == "3"):
        return resolve_description(template[1], language, misc, durations, effects, spell_id)
    lightning_shield = {
        "en": ("Causes $s1 Nature damage to attacker on hit.  $n charges.",
               "Causes Nature damage to attacker on hit."),
        "de": ("Verursacht beim Angreifer bei einem Treffer $s1 Naturschaden. $n Aufladungen.",
               "Verursacht beim Angreifer bei einem Treffer Naturschaden."),
    }
    template = lightning_shield.get(language)
    if (spell_id == 23552 and template and text == template[0] and effect
            and effect["Effect"] == "6" and effect["EffectAura"] == "42"
            and effect["EffectTriggerSpell"] == "26545"):
        return template[1]
    soot_covering = {
        "en": "Time between attacks increased by $s1%.",
        "de": "Zeit zwischen Angriffen um $s1% erhöht.",
    }
    scaling_fields = ("EffectRealPointsPerLevel", "EffectPointsPerResource",
                      "EffectBonusCoefficient", "BonusCoefficientFromAP", "Coefficient",
                      "Variance", "ResourceCoefficient", "ScalingClass")
    if (spell_id == 7998 and text == soot_covering.get(language) and effect
            and effect["Effect"] == "6" and effect["EffectAura"] == "319"
            and Decimal(effect["EffectBasePointsF"]) == -50
            and all(Decimal(effect[field]) == 0 for field in scaling_fields)):
        return text.replace("$s1", "50")
    enrage = {
        "en": ("Physical damage dealt is increased by $s1.\nAttack speed increased by $s2%.",
               "Physical damage dealt is increased.\nAttack speed increased by {speed}%."),
        "de": ("Verursachter körperlicher Schaden um $s1 Punkt(e) erhöht.\nAngriffstempo um $s2% erhöht.",
               "Verursachter körperlicher Schaden erhöht.\nAngriffstempo um {speed}% erhöht."),
    }
    template = enrage.get(language)
    damage, speed = effects.get((spell_id, 0)), effects.get((spell_id, 1))
    if (spell_id == 8599 and template and text.replace("\r\n", "\n") == template[0]
            and damage and damage["Effect"] == "6" and damage["EffectAura"] == "13"
            and speed and speed["Effect"] == "6" and speed["EffectAura"] == "319"):
        scaling_fields = ("EffectRealPointsPerLevel", "EffectPointsPerResource",
                          "EffectBonusCoefficient", "BonusCoefficientFromAP", "Coefficient",
                          "Variance", "ResourceCoefficient", "ScalingClass")
        base = Decimal(speed["EffectBasePointsF"])
        if (all(Decimal(speed[field]) == 0 for field in scaling_fields)
                and base.is_finite() and base > 0 and base == base.to_integral_value()):
            return template[1].format(speed=int(base))
    return None


def render_lua(records, language):
    if language not in ("en", "de"):
        raise ValueError(f"Unsupported language: {language}")
    header = ("ForeverNPCAbilitiesWagoDescriptions = { en = {"
              if language == "en" else "ForeverNPCAbilitiesWagoDescriptions.de = {")
    lines = ["-- Generated by tools/build_wago_descriptions.py from Wago.Tools build " + BUILD + ".",
             header]
    for spell_id, descriptions in sorted(records.items()):
        if language in descriptions:
            lines.append(f"    [{spell_id}] = {lua_quote(descriptions[language])},")
    return "\n".join([*lines, "} }" if language == "en" else "}", ""])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--progress", required=True, type=Path)
    parser.add_argument("--tables", required=True, type=Path, help="Folder containing versioned Wago CSVs")
    parser.add_argument("--english", required=True, type=Path, help="English Spell CSV")
    parser.add_argument("--german", required=True, type=Path, help="German Spell CSV")
    parser.add_argument("--part", choices=("all", "en", "de"), default="all",
                        help="Generate only one runtime language file")
    args = parser.parse_args()
    targets = load_targets(args.progress)
    misc_rows = read_csv(args.tables / f"SpellMisc.{BUILD}.csv", ("SpellID", "DifficultyID", "DurationIndex"))
    duration_rows = read_csv(args.tables / f"SpellDuration.{BUILD}.csv",
                             ("ID", "Duration", "DurationPerLevel", "MaxDuration", "DurationPerResource"))
    effect_rows = read_csv(args.tables / f"SpellEffect.{BUILD}.csv",
                           ("SpellID", "DifficultyID", "EffectIndex", "EffectAuraPeriod",
                            "Effect", "EffectAura", "EffectTriggerSpell", "EffectBasePointsF", "EffectRealPointsPerLevel", "EffectBonusCoefficient",
                            "EffectPointsPerResource", "BonusCoefficientFromAP", "Coefficient",
                            "Variance", "ResourceCoefficient", "ScalingClass"))
    misc = unique_index((r for r in misc_rows if int(r["DifficultyID"]) == 0 and int(r["SpellID"]) in targets),
                        lambda r: int(r["SpellID"]))
    durations = unique_index(duration_rows, lambda r: int(r["ID"]))
    effects = unique_index((r for r in effect_rows if int(r["DifficultyID"]) == 0 and int(r["SpellID"]) in targets),
                           lambda r: (int(r["SpellID"]), int(r["EffectIndex"])))
    raw, raw_auras, resolved, counts = {}, {}, {}, {}
    for language, path in (("en", args.english), ("de", args.german)):
        rows = read_csv(path, ("ID", "Description_lang", "AuraDescription_lang"))
        for spell_id, row in unique_index(rows, lambda r: int(r["ID"])).items():
            if spell_id not in targets:
                continue
            if row["Description_lang"].strip():
                raw.setdefault(spell_id, {})[language] = row["Description_lang"]
            if row["AuraDescription_lang"].strip():
                raw_auras.setdefault(spell_id, {})[language] = row["AuraDescription_lang"]
            value = description_from_row(row, language, misc, durations, effects, spell_id)
            if value:
                resolved.setdefault(spell_id, {})[language] = value
        counts[language] = {"raw": sum(language in r for r in raw.values()),
                            "raw_auras": sum(language in r for r in raw_auras.values()),
                            "resolved": sum(language in r for r in resolved.values())}
    payload = {"build": BUILD, "target_spells": len(targets), "counts": counts,
               "spells": {str(k): v for k, v in sorted(raw.items())},
               "aura_spells": {str(k): v for k, v in sorted(raw_auras.items())}}
    if args.part == "all":
        write_atomic(ROOT / "Database" / "sources" / "wago_spell_descriptions.json", json.dumps(payload, ensure_ascii=False, indent=2) + "\n")
    else:
        print("Single-language update: combined raw source JSON was not changed.")
    for language in ("en", "de"):
        if args.part == "all" or args.part == language:
            write_atomic(ROOT / "Database" / "runtime" / f"{language.upper()}_spell_descriptions.lua",
                         render_lua(resolved, language))
    print(json.dumps(counts, indent=2))


if __name__ == "__main__":
    main()
