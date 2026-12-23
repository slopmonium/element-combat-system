"""Starts a character's Blender file from scripts. From then on that file is the source, and
running this again would throw away everything changed in it:

    godot --headless --path . --script res://tools/figures/read_moves.gd -- res://data/characters/verity.tres moves.json
    blender -b -P tools/figures/start.py -- verity moves.json art/figures/verity.blend"""
import importlib
import json
import os
import sys

import bpy

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import armature
import carry
import controls
import measures
import model


def start(name, moves):
    character = importlib.import_module(name)
    scene = bpy.context.scene
    scene.render.fps, scene.render.fps_base = 60, 1.0
    figure = model.build(name.capitalize(), character.pieces(), measures.origins(character.BULK), character.PALETTE)
    joints = measures.skeleton(character.BULK, list(character.SHEETS.values()))
    rig = armature.build("Rig", joints, figure)
    controls.add(rig, character.BULK)
    carry.carry(rig, character.BULK, moves, character.FOLLOW_UPS)
    rig.show_in_front = True
    rig.animation_data.action = bpy.data.actions.get("ready")
    scene.frame_start, scene.frame_end = 0, 60
    return rig, figure


if __name__ == "__main__" and "--" in sys.argv:
    title, source, target = sys.argv[sys.argv.index("--") + 1:]
    if os.path.exists(target):
        sys.exit(f"{target} exists. Delete it first if you really want to start over.")
    bpy.ops.wm.read_factory_settings(use_empty=True)
    with open(source) as file:
        start(title, json.load(file))
    bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(target), compress=True)
