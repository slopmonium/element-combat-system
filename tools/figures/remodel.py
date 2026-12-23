"""Builds a character's body and skeleton again from its script, and keeps the moves its .blend
has. For changes to a body that is still described by its script:

    blender -b -P tools/figures/remodel.py -- verity art/figures/verity.blend

What was changed by hand on the model itself is lost, so do not use it after that."""
import os
import sys

import bpy

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import start


def remodel(name, path):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    rig, _figure = start.body(name)
    with bpy.data.libraries.load(path) as (there, here):
        here.actions = there.actions
    for action in here.actions:
        action.use_fake_user = True
    for library in list(bpy.data.libraries):
        bpy.data.libraries.remove(library)
    rig.animation_data_create()
    start.ready(rig)


if __name__ == "__main__" and "--" in sys.argv:
    title, target = sys.argv[sys.argv.index("--") + 1:]
    remodel(title, os.path.abspath(target))
    bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(target), compress=True)
