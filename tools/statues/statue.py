"""Makes the statues and bones of the game's places. Run by Blender 4, without a window:

    blender -b -P tools/statues/statue.py -- <name> [--look picture.png] [--only-look]

statues/<name>.py says what it is made of. Its skin goes to art/statues/<name>.blend, and to
assets/statues/<name>.glb for the game. Whoever sculpts on in the .blend by hand must not run this for it
again, but only export it from there."""
import argparse
import importlib
import pathlib
import sys
import time

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path.insert(0, str(HERE))

import bpy  # noqa: E402

import workshop  # noqa: E402


def main():
    options = argparse.ArgumentParser(prog="statue.py")
    options.add_argument("name")
    options.add_argument("--look", help="where to put a picture of it")
    options.add_argument("--only-look", action="store_true", help="writes no files for the game")
    options.add_argument("--sides", default="20,15 200,15 110,20", help="degrees around it and above it")
    options.add_argument("--close", help="x,y,z,wide: shows only what is there")
    chosen = options.parse_args(sys.argv[sys.argv.index("--") + 1:])
    begun = time.time()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    thing = workshop.carve(chosen.name, importlib.import_module("statues." + chosen.name).STATUE)
    print(f"STATUE {chosen.name}: {len(thing.data.polygons)} triangles after {time.time() - begun:.0f} s")
    if not chosen.only_look:
        blend, glb = ROOT / "art/statues" / (chosen.name + ".blend"), ROOT / "assets/statues" / (chosen.name + ".glb")
        for folder in (blend.parent, glb.parent):
            folder.mkdir(parents=True, exist_ok=True)
        workshop.write(thing, str(blend), str(glb))
    if chosen.look:
        workshop.picture(thing, chosen.look, [tuple(map(float, side.split(","))) for side in chosen.sides.split()], tuple(map(float, chosen.close.split(","))) if chosen.close else None)


main()
