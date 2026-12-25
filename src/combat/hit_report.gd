class_name HitReport
extends RefCounted
## What happened when damage was dealt.

enum Kind { HIT, REACTION, ECHO, SHARED, BURN, PACK }

var attacker: Combatant ## May be null.
var victim: Combatant
var amount: float
var kind: Kind
var emblem: Emblem.Id
var heavy := false
## Most of it was kept off by a [Shelter].
var sheltered := false
var defeated := false
var position: Vector3
