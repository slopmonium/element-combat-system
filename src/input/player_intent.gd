class_name PlayerIntent
extends RefCounted
## What the player wants this frame, whichever device they used.

## x: right, y: down (toward the camera).
var move := Vector2.ZERO
var attack := false
var attack_held := false
var skill := false
var ultimate := false
var dodge := false
var dodge_held := false
var jump := false
## Party slot asked for, or -1.
var swap_index := -1
## -1 previous, 1 next, 0 none.
var swap_step := 0
