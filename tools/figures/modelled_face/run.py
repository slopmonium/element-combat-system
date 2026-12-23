#!/usr/bin/env python3
"""python3 tools/figures/modelled_face/run.py put|export <name>

put: builds the modelled face into the character's .blend, in place of an earlier one.
export: writes body, face, expressions and moves as one .glb."""
import os
import shutil
import subprocess
import sys
from pathlib import Path

TOOLS = Path(__file__).resolve().parent.parent
WORK = Path(__file__).resolve().parent / "inside.py"


def main():
    if len(sys.argv) != 3 or sys.argv[1] not in ("put", "export"):
        sys.exit(__doc__)
    sys.path.insert(0, str(TOOLS))
    sys.dont_write_bytecode = True
    from kit.project import Place
    file = Place(TOOLS).file(sys.argv[2])
    if not file.exists():
        sys.exit(f"There is no {file} yet.")
    blender = os.environ.get("BLENDER_BIN") or shutil.which("blender") or sys.exit("Blender was not found.")
    done = subprocess.run([blender, "-b", str(file), "--python-exit-code", "1", "-P", str(WORK), "--", *sys.argv[1:]], capture_output=True, text=True)
    told = [line[1:] for line in done.stdout.split("\n") if line.startswith("\x1e")]
    print("\n".join(told) if done.returncode == 0 else done.stdout[-3000:] + done.stderr[-3000:])
    sys.exit(done.returncode)


main()
