"""The commands of run.py, inside Blender."""
import sys
from pathlib import Path

TOOLS = Path(__file__).resolve().parent.parent
sys.dont_write_bytecode = True
sys.path.insert(0, str(TOOLS))

import bpy

from kit.project import Place
from modelled_face import wear


def main(command, name):
    place = Place(TOOLS)
    if command == "put":
        face = wear.put_on()
        bpy.context.preferences.filepaths.save_version = 0
        bpy.ops.wm.save_mainfile(compress=True)
        triangles = sum(len(polygon.vertices) - 2 for polygon in face.data.polygons)
        print(f"\x1e{face.name}: {triangles} triangles, {len(face.data.vertices)} points, expressions {', '.join(key.name for key in face.data.shape_keys.key_blocks[1:])}")
    else:
        path = place.exported(name)
        wear.export(path, place.project())
        print(f"\x1e{path}")


main(*sys.argv[sys.argv.index("--") + 1:])
