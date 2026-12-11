"""Build instance NPC display metadata from saved Wowhead Forever pages."""

import argparse
import json
import re
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
ROSTER_PATTERN = re.compile(r'\{id\s*=\s*(\d+),\s*name\s*=')
PAGE_ID_PATTERN = re.compile(r'_(\d+)\.html?$', re.IGNORECASE)
MODEL_PATTERN = re.compile(r'dataset\.displayId\s*=\s*(\d+)')


def parse_page(html: str, npc_id: int) -> tuple[int | None, int | None, int | None, int | None]:
    marker = f"$.extend(g_npcs[{npc_id}],"
    start = html.find(marker)
    if start < 0:
        raise ValueError(f"NPC {npc_id}: metadata not found")
    obj_start = html.find("{", start + len(marker))
    if obj_start < 0:
        raise ValueError(f"NPC {npc_id}: invalid metadata")
    data, _ = json.JSONDecoder().raw_decode(html[obj_start:])
    if data.get("id") != npc_id:
        raise ValueError(f"NPC {npc_id}: page ID does not match")
    model = MODEL_PATTERN.search(html)
    return (
        int(model.group(1)) if model else None,
        data.get("minlevel"),
        data.get("maxlevel"),
        data.get("classification"),
    )


def parse_instance_page(html: str, npc_id: int) -> tuple[int | None, int | None, int | None, int | None]:
    for match in re.finditer(r'"id":' + str(npc_id) + r'(?=[,}])', html):
        start = html.rfind("{", 0, match.start())
        try:
            data, _ = json.JSONDecoder().raw_decode(html[start:])
        except ValueError:
            continue
        if data.get("id") == npc_id and "displayName" in data and "classification" in data:
            return (None, data.get("minlevel"), data.get("maxlevel"), data["classification"])
    raise ValueError(f"NPC {npc_id}: instance metadata not found")


def render_lua(records: dict[int, tuple[int | None, int | None, int | None, int | None]]) -> str:
    lines = ["-- Generated from saved Wowhead Forever NPC pages.", "local _, addon = ...", "addon.InstanceNpcMetadata = {"]
    for npc_id, fields in sorted(records.items()):
        values = ", ".join("nil" if value is None else str(value) for value in fields)
        lines.append(f"    [{npc_id}] = {{{values}}},")
    lines.append("}")
    return "\n".join(lines) + "\n"


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("pages", type=Path, help="Directory containing saved instance pages")
    parser.add_argument("--onyxia", type=Path, help="Saved Onyxia NPC page")
    parser.add_argument("--output", type=Path, default=ROOT / "Database" / "runtime" / "instance_npc_metadata.lua")
    args = parser.parse_args()

    if not args.pages.is_dir():
        parser.error(f"NPC page directory not found: {args.pages}")
    pages = sorted(args.pages.glob("*/NPCs/*.html"))
    if not pages:
        parser.error(f"No NPC pages found in: {args.pages}")
    roster = {int(value) for value in ROSTER_PATTERN.findall((ROOT / "DungeonWindow.lua").read_text(encoding="utf-8"))}
    records: dict[int, tuple[int | None, int | None, int | None, int | None]] = {}
    invalid_pages = []
    instance_pages: dict[Path, str] = {}
    for page in pages:
        match = PAGE_ID_PATTERN.search(page.name)
        if not match or int(match.group(1)) not in roster:
            continue
        npc_id = int(match.group(1))
        try:
            record = parse_page(page.read_text(encoding="utf-8"), npc_id)
        except ValueError as error:
            instance_page = page.parent.parent / "instance.html"
            if instance_page not in instance_pages:
                instance_pages[instance_page] = instance_page.read_text(encoding="utf-8")
            try:
                record = parse_instance_page(instance_pages[instance_page], npc_id)
            except ValueError:
                invalid_pages.append(f"{page}: {error}")
                continue
            print(f"NPC {npc_id}: using instance metadata; portrait unavailable")
        if npc_id in records and records[npc_id] != record:
            raise ValueError(f"Conflicting metadata for NPC {npc_id}: {page}")
        records[npc_id] = record
    if args.onyxia:
        records[10184] = parse_page(args.onyxia.read_text(encoding="utf-8"), 10184)

    args.output.write_text(render_lua(records), encoding="utf-8", newline="\n")
    for error in invalid_pages:
        print(f"Invalid page: {error}")
    missing = sorted(roster - records.keys())
    print(f"Generated {len(records)} NPC records; {len(missing)} roster NPCs missing: {missing}")


if __name__ == "__main__":
    main()
