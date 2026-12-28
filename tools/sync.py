#!/usr/bin/env python3
"""Copy the biome code from VuloForeverUI into Shared/.

VuloForeverUI is where it is written: fix a biome bug there, then run

    python3 tools/sync.py            # copy
    python3 tools/sync.py --check    # only say whether the copies are current

A commit in VuloForeverUI runs it by itself (tools/hooks/post-commit there).

It also compares the settings: a new biome setting over there has to be built
in here (SAME) or be named as something only the suite has (SUITE_ONLY), and
the defaults both have must be equal.

Copied: BiomeData.lua, CreatureData.lua, Biome.lua, BiomeBar.lua, the icon art, and out of the
locale files the strings those and Options.lua use.
"""
import os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(os.path.dirname(ROOT), "VuloForeverUI")
LOCALES = ["deDE", "frFR", "esES", "ptBR", "ruRU"]
NOTE = "-- COPY from VuloForeverUI (tools/sync.py). Change it there, not here.\n"

SAME = {"biomeColor", "biomeLook", "biomeCaption", "biomeTarget", "biomeGear", "biomeGearSize", "biomeKinds"}
SUITE_ONLY = {"biomeMode", "biomePosition", "biomeSize", "biomeOffsetX", "biomeOffsetY", "biomeScale",
              "biomeFont", "biomeOutline", "biomeShadow", "biomeShadowOffset", "biomeShadowColor"}

read = lambda p: open(p, encoding="utf8").read()
KEY = re.compile(r'L\["((?:[^"\\]|\\.)*)"\]')


def build():
    out = {}
    for f in ("BiomeData.lua", "CreatureData.lua", "Biome.lua", "BiomeBar.lua"):
        out["Shared/" + f] = NOTE + read(f"{SRC}/Modules/Minimap/{f}")
    keys = []
    for text in [out["Shared/Biome.lua"], out["Shared/BiomeBar.lua"], read(f"{ROOT}/Options.lua")]:
        for k in KEY.findall(text):
            if k not in keys:
                keys.append(k)
    own = read(f"{ROOT}/Locales.lua")
    parts = [NOTE, "local _, ns = ...\n"]
    for code in LOCALES:
        table = dict(re.findall(r'^\s*\["((?:[^"\\]|\\.)*)"\] = "((?:[^"\\]|\\.)*)",', read(f"{SRC}/Locales/{code}.lua"), re.M))
        parts.append(f'\nns.AddStrings("{code}", {{\n')
        for k in keys:
            if f'["{k}"]' in own:
                continue
            if k not in table:
                sys.exit(f"{code}: no translation for {k!r}")
            parts.append(f'    ["{k}"] = "{table[k]}",\n')
        parts.append("})\n")
    out["Shared/Strings.lua"] = "".join(parts)
    return out


def settings():
    """What differs between the biome settings of the two addons."""
    pick = lambda text: dict(re.findall(r"\b(biome\w+)\s*=\s*([^,\n]+),", re.sub(r"--.*", "", text)))
    suite = pick(read(f"{SRC}/Modules/Minimap/Style.lua"))
    here = pick(read(f"{ROOT}/Core.lua"))
    out = [f"new setting {k} in VuloForeverUI: build it in or add it to SUITE_ONLY"
           for k in suite if k not in SAME | SUITE_ONLY]
    out += [f"default of {k}: {suite.get(k)} there, {here.get(k)} here" for k in sorted(SAME) if suite.get(k) != here.get(k)]
    return out


def main():
    check, stale = "--check" in sys.argv, []
    files = {k: v.encode("utf8") for k, v in build().items()}
    for m in ("iconring.tga", "iconmask.tga", "biomes32.tga", "biomes64.tga"):
        files["Media/Masks/" + m] = open(f"{SRC}/Media/Masks/{m}", "rb").read()
    for rel, data in files.items():
        path = os.path.join(ROOT, rel)
        if os.path.exists(path) and open(path, "rb").read() == data:
            continue
        stale.append(rel)
        if not check:
            open(path, "wb").write(data)
    print(("stale: " if check else "written: ") + ", ".join(stale) if stale else "up to date")
    differs = settings()
    for line in differs:
        print("settings: " + line)
    sys.exit(1 if differs or (check and stale) else 0)


if __name__ == "__main__":
    main()
