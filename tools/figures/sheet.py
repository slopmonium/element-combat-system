"""One move as a table: what every control does in every frame. Tools change moves through this,
so that they need to know nothing about curves and keys."""
import bpy
import numpy as np

import curves

PLACE, ANGLE = 0.0015, 0.004 ## how far curves may be off: metres, and about half a degree


class Sheet:
    def __init__(self, rig, action):
        self.rig, self.action = rig, action
        self.first, self.last = (int(end) for end in action.frame_range)
        self.loops = bool(action.get("loop", False))
        self.blows = sorted(marker.frame for marker in action.pose_markers if marker.name == "blow")
        self._curves, self._values = {}, {}
        for curve in action.fcurves:
            self._curves.setdefault(curve.data_path, []).append(curve)
        frames = range(self.first, self.last + 1)
        for path, group in self._curves.items():
            group.sort(key=lambda curve: curve.array_index)
            self._values[path] = np.array([[curve.evaluate(frame) for curve in group] for frame in frames])

    def __len__(self):
        return self.last - self.first + 1

    def values(self, bone, kind):
        """A row for each frame. Change it in place, then call write."""
        return self._values[self._path(bone, kind)]

    def show(self, row):
        """Puts the skeleton into a frame. The action must not be playing meanwhile."""
        for path, values in self._values.items():
            value = values[row]
            if path.endswith('"]["both"]'):
                self.rig.pose.bones["ctl_hand_l"]["both"] = float(value[0])
            else:
                bone, kind = path[len('pose.bones["'):].split('"].')
                setattr(self.rig.pose.bones[bone], kind, value)

    def write(self, bone, kind):
        """Draws the curves of a control again, with a key wherever it had one."""
        path = self._path(bone, kind)
        values, old = self._values[path], self._curves[path]
        if kind == "rotation_quaternion":
            values /= np.linalg.norm(values, axis=1)[:, None]
            for row in range(1, len(values)): # both signs mean the same turn
                if np.dot(values[row], values[row - 1]) < 0:
                    values[row] *= -1
        keys = {int(round(point.co.x)) - self.first for curve in old for point in curve.keyframe_points}
        for curve in old:
            self.action.fcurves.remove(curve)
        keys = curves.fit(values, keys | {blow - self.first for blow in self.blows}, ANGLE if kind == "rotation_quaternion" else PLACE)
        curves.write(self.action, path, bone, values, keys)
        self._curves[path] = [curve for curve in self.action.fcurves if curve.data_path == path]

    @staticmethod
    def _path(bone, kind):
        return f'pose.bones["{bone}"]' + ('["both"]' if kind == "both" else f".{kind}")


class at_rest:
    """While this is open, sheets can show frames, and quickly: no action plays and nothing is drawn."""

    def __init__(self, rig):
        self.rig, self.meshes = rig, [child for child in rig.children if child.type == "MESH"]

    def __enter__(self):
        self.was = self.rig.animation_data.action
        self.rig.animation_data.action = None
        for mesh in self.meshes:
            mesh.hide_viewport = True

    def __exit__(self, *_trouble):
        for mesh in self.meshes:
            mesh.hide_viewport = False
        self.rig.animation_data.action = self.was


def placed(rig, names):
    """Where bones are, as 4x4 arrays, after the pose was changed."""
    bpy.context.view_layer.update()
    return [np.array(rig.pose.bones[name].matrix) for name in names]
