"""The world map for the app's Map tab: the game's own minimap tiles, and the
completion points placed in the world — chests, red orbs, obelisks and
respawn points — each with its position and zone. For the minimap overlay,
the rest it places ("extra"): resources (a gatherable, its prefab's),
companions (a Critter unit's spawner) and merchants.

Tiles: res.map.pak Level/World/<world>.dat/minimap/<tx>_<ty>_1024.png. Tile
(tx, ty) covers world x in [tx*576, (tx+1)*576), same for y; +y is south.

Points: the world level's elements (HBSON), by the prefab they instance, in
world coordinates; one nested in another object is placed through its parent
(offset, rotation in degrees). Counts match questlog.gg's."""
import io
import json
import math
import re
import struct
from pathlib import Path

import hbson
import imgcache
import pak_extract
from collection_data import _levels

WORLD = "W1_Siagarta"
UNITS_PER_TILE = 576.0
TILE_SRC_PX = 1024
TILE_PX = 512
CATEGORIES = {"WorldChest.prefab": "chest", "VaultChest.prefab": "vault",
              "Recipe_Chest.prefab": "recipe", "RedOrb_World.prefab": "orb",
              "Obelisk.prefab": "obelisk", "RespawnPoint.prefab": "respawn"}


# each point category's marker (icon sheet rows)
MARKER_ICONS = {"chest": "ChestCompletion", "vault": "VaultChestMarker",
                "recipe": "RecipeChestMarker", "orb": "RedOrbCompletion",
                "obelisk": "ObeliskMarker", "respawn": "RespawnPointMarker",
                "dungeon": "Dungeon", "merchant": "DialogTrade"}
# the rifts have no icon row: the activities sheet's chaos eye
RAW_ICONS = {"rift": {"file": "UI/icons/activities.png", "size": 128,
                      "x": 2, "y": 2}}


def build(game_dir, tile_dir=None):
    game_dir = Path(game_dir)
    cdb = json.loads(pak_extract.read_entry(game_dir / "res.light.pak",
                                            "data.cdb"))
    if tile_dir is not None:
        from collection_data import _images
        icons = {ln["id"]: ln.get("gfx") for s in cdb["sheets"]
                 if s["name"] == "icon" for ln in s["lines"]
                 if isinstance(ln.get("id"), str)}
        _images(game_dir, tile_dir,
                {"icon_" + c: icons.get(i) for c, i in MARKER_ICONS.items()
                 if icons.get(i)}
                | {"icon_" + c: g for c, g in RAW_ICONS.items()})
    zones = {ln["id"]: ln for s in cdb["sheets"] if s["name"] == "zone"
             for ln in s["lines"] if isinstance(ln.get("id"), str)}

    def region(z):
        seen = set()
        while z in zones and z not in seen:
            seen.add(z)
            if zones[z].get("type") == 0:
                return z
            z = zones[z].get("parent")
        return None

    def area(z):
        """The zone right under its region (the game's map's "Méridion"
        for Z1_Meridion_Sand), or ""."""
        seen = set()
        while z in zones and z not in seen:
            seen.add(z)
            up = zones[z].get("parent")
            if up in zones and zones[up].get("type") == 0:
                return z
            z = up
        return ""

    points = []
    extra = []
    activities = {}
    prefab_ids = {}
    prefab_gathers = {}
    units = {ln["id"]: ln for s in cdb["sheets"] if s["name"] == "unit"
             for ln in s["lines"] if isinstance(ln.get("id"), str)}

    def prefab_gather(source):
        """The gatherable a resource's prefab sets (res.pak), or None."""
        if source not in prefab_gathers:
            prefab_gathers[source] = None
            try:
                raw = pak_extract.read_entry(game_dir / "res.pak", source)
                stack = [hbson.loads(raw)] if raw and raw[:5] == b"HBSON" else []
            except Exception:  # noqa: BLE001
                stack = []
            while stack:
                o = stack.pop()
                if isinstance(o, dict):
                    if isinstance(o.get("gatherable"), str):
                        prefab_gathers[source] = o["gatherable"]
                        break
                    stack.extend(o.values())
                elif isinstance(o, list):
                    stack.extend(o)
        return prefab_gathers[source]

    def prefab_id(source):
        """The element id a prefab sets itself (res.pak), or None."""
        if source not in prefab_ids:
            prefab_ids[source] = None
            try:
                raw = pak_extract.read_entry(game_dir / "res.pak", source)
                stack = [hbson.loads(raw)] if raw and raw[:5] == b"HBSON" else []
            except Exception:  # noqa: BLE001
                stack = []
            while stack:
                o = stack.pop()
                if isinstance(o, dict):
                    pr = o.get("props")
                    if (isinstance(pr, dict) and pr.get("$cdbtype") == "element"
                            and pr.get("id")):
                        prefab_ids[source] = pr["id"]
                        break
                    stack.extend(o.values())
                elif isinstance(o, list):
                    stack.extend(o)
        return prefab_ids[source]

    def walk(o, zone, px, py, rot):
        if isinstance(o, dict):
            props = o.get("props") if isinstance(o.get("props"), dict) else {}
            zone = props.get("zoneBaked") or o.get("zoneBaked") or zone
            x, y = o.get("x"), o.get("y")
            wx, wy, wr = px, py, rot
            if isinstance(x, (int, float)) and isinstance(y, (int, float)):
                c, s = math.cos(math.radians(rot)), math.sin(math.radians(rot))
                wx, wy = px + x * c - y * s, py + x * s + y * c
                wr = rot + float(o.get("rotationZ") or 0)
            cat = CATEGORIES.get(str(o.get("source") or "").split("/")[-1])
            # its element's id, else its prefab's own (two respawn points
            # set no id: they are the prefab's LEVEL_RespawnPoint)
            eid = props.get("id") or prefab_id(o.get("source")) if cat else None
            if cat and eid:
                points.append({"c": cat, "id": eid,
                               "x": round(wx, 1), "y": round(wy, 1),
                               "zone": zone or "", "region": region(zone) or "",
                               "area": area(zone)})
            # an activity placed in the world (its row inside: its kind,
            # its zone), once each
            if (props.get("$cdbtype") == "activity" and isinstance(props.get("id"), str)
                    and isinstance(x, (int, float)) and isinstance(y, (int, float))
                    and props["id"] not in activities):
                activities[props["id"]] = {"id": props["id"], "x": round(wx, 1), "y": round(wy, 1),
                                           "zone": zone or "", "area": area(zone)}
            if (o.get("$cdbtype") == "activity" and isinstance(o.get("id"), str)
                    and o.get("inherit")):
                a = activities.setdefault(o["id"], {"id": o["id"]})
                a["k"] = o["inherit"]
                if o.get("zoneBaked") and not a.get("zone"):
                    a["zone"], a["area"] = o["zoneBaked"], area(o["zoneBaked"])
            if isinstance(x, (int, float)) and isinstance(y, (int, float)):
                more = _extra(o, props, prefab_gather, units)
                if more:
                    extra.append(dict(more, x=round(wx, 1), y=round(wy, 1),
                                      zone=zone or "", region=region(zone) or ""))
            for k, v in o.items():
                if k == "children":
                    walk(v, zone, wx, wy, wr)
                else:
                    walk(v, zone, px, py, rot)
        elif isinstance(o, list):
            for v in o:
                walk(v, zone, px, py, rot)

    for path, level in _levels(game_dir):
        if path.startswith(f"Level/World/{WORLD}.dat/gameplayData/"):
            walk(level, None, 0.0, 0.0, 0.0)

    tiles = _tiles(game_dir, tile_dir)
    xs = [t[0] for t in tiles] or [0]
    ys = [t[1] for t in tiles] or [0]
    meta = {"world": WORLD, "units_per_tile": UNITS_PER_TILE,
            "tile_px": TILE_PX, "tx": [min(xs), max(xs)],
            "ty": [min(ys), max(ys)],
            "tiles": sorted(f"{tx}_{ty}" for tx, ty in tiles)}
    # the activities placed (a position, a kind): the quests overlay's
    # "region" (the zone's activities, done or not)
    acts = [a for a in activities.values() if "x" in a and a.get("k")]
    return {"meta": meta, "points": points, "extra": extra, "activities": acts}


MERCHANTS = {"WanderingMerchant.prefab", "Glory_Merchant.prefab"}


def _extra(o, props, prefab_gather, units):
    """A minimap point the Map tab doesn't count: a resource (its gatherable),
    a companion's spawner (a Critter unit), a merchant; else None."""
    source = str(o.get("source") or "")
    if "/Gatherables/Ores/" in source or "/Gatherables/Plants/" in source:
        g = prefab_gather(source)
        if g:
            return {"c": "ore" if "/Ores/" in source else "plant", "g": g}
    if source.split("/")[-1] in MERCHANTS:
        return {"c": "merchant", "id": source.split("/")[-1][:-len(".prefab")]}
    if props.get("$cdbtype") == "spawner" and props.get("unit"):
        if (units.get(props["unit"]) or {}).get("type") == "Critter":
            return {"c": "pet", "u": props["unit"]}
    return None


def _tiles(game_dir, out_dir):
    """The world's minimap tiles, out_dir/<tx>_<ty>.webp at TILE_PX."""
    from PIL import Image
    pak = game_dir / "res.map.pak"
    pat = re.compile(rf"Level/World/{WORLD}\.dat/minimap/(-?\d+)_(-?\d+)_"
                     rf"{TILE_SRC_PX}\.png$", re.I)
    found = []
    with open(pak, "rb") as f:
        header = struct.unpack_from("<i", f.read(12), 4)[0]
        f.seek(0)
        entries, off = pak_extract.read_tree(f.read(header), pak.name)
        if out_dir is not None:
            Path(out_dir).mkdir(parents=True, exist_ok=True)
        for e in entries:
            m = pat.search(e.path)
            if not m:
                continue
            tx, ty = int(m.group(1)), int(m.group(2))
            found.append((tx, ty))
            if out_dir is None:
                continue
            f.seek(off + e.pos)
            im = Image.open(io.BytesIO(f.read(e.size))).convert("RGB")
            imgcache.save(im.resize((TILE_PX, TILE_PX), Image.LANCZOS),
                          Path(out_dir) / f"{tx}_{ty}.webp", quality=78,
                          method=4)
    return found
