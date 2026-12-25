"""Prepares the game's music and sound effects from recordings with free licences.

Every sound is a few layers of recordings: trimmed, sped up or slowed down, mixed, and
brought to one loudness, so that data/sounds decides alone how loud something is.
Who made the recordings is in data/credits. Add new ones there too.

Recordings are downloaded once, into tools/audio/recordings. Needs ffmpeg, numpy and py7zr.
Give names to prepare only those: python3 tools/audio/sounds.py parry wind"""
import subprocess
import sys
import urllib.request
import zipfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
RECORDINGS = HERE / 'recordings'
OUT_DIR = HERE.parents[1] / 'assets/audio'
RATE = 44100

ART = 'https://opengameart.org/sites/default/files/'
BUCKLEY = 'https://www.scottbuckley.com.au/library/wp-content/uploads/'
SOURCES = {
    'battle': BUCKLEY + '2024/11/IntoTheWilds.mp3',
    'calm': BUCKLEY + '2025/05/EchoesOfHome.mp3',
    'still': BUCKLEY + '2024/06/AtTheEndOfAllThings.mp3',
    'swords': ART + 'sword_-_starninjas_1.zip',
    'clashes': ART + 'sword_clash_-_starninjas_0.zip',
    'blocks': ART + 'impact_-_starninjas.zip',
    'swishes': ART + 'swishes.zip',
    'rpg': ART + 'rpg_sound_pack.zip',
    'punches': ART + 'independent_nu_ljudbank-hits_and_punches.7z',
    'steps': ART + 'Fantozzi-footsteps.7z',
    'spells': ART + '80-CC0-RPG-SFX_0.zip',
    'breaking': ART + 'sfx_breaking_and_falling.zip',
    'gongs': ART + '100-CC0-SFX_0.zip',
    'creatures': ART + '80-CC0-creature-SFX_0.zip',
    'dogs': ART + 'dog_0.7z',
    'magic': ART + '8_rpg_battle_magic_sfx_free_samples.zip',
    'buffs': ART + '8_rpg_heals_buffs_sfx_samples.zip',
    'moves': ART + 'player_movement_samples.zip',
    'interface': ART + 'kenney_interfaceSounds.zip',
    'things': ART + 'RPGsounds_Kenney.zip',
    'gusts': ART + 'wind%20woosh%20loop_0.ogg',
}


def layer(source, file, db=0.0, speed=1.0, at=0.0, length=None, sharp=False):
    """One recording: how loud against the others, how fast, when it starts, how much of it
    is used in seconds, and whether to skip to its blow."""
    return dict(source=source, file=file, db=db, speed=speed, at=at, length=length, sharp=sharp)


def punch(number, db=0.0, length=0.26):
    return layer('punches', f'hit{number}', db, length=length, sharp=True)


def each(names, *others, **how):
    """A variation for each file, all with the same layers added."""
    source, files = names
    return [[layer(source, file, **how), *others] for file in files]


EFFECTS = {
    # Weapons through the air
    'swing_light': each(('swishes', ['swish-10', 'swish-11', 'swish-12', 'swish-13'])),
    'swing_blade': [
        [layer('swishes', 'swish-4'), layer('swords', 'sword.3', -9)],
        [layer('swishes', 'swish-6'), layer('swords', 'sword.4', -9)],
        [layer('swishes', 'swish-9'), layer('swords', 'sword.6', -9)],
    ],
    'swing_heavy': [
        [layer('swishes', 'swish-1', speed=0.62), layer('rpg', 'swing', -5, 0.7, 0.03)],
        [layer('swishes', 'swish-7', speed=0.62), layer('rpg', 'swing2', -5, 0.7, 0.03)],
        [layer('swishes', 'swish-8', speed=0.62), layer('rpg', 'swing3', -5, 0.7, 0.03)],
    ],
    'cast': [
        [layer('spells', 'spell_01')],
        [layer('spells', 'spell_01', speed=1.12)],
        [layer('spells', 'spell_02', speed=0.8)],
    ],
    # Weapons on bodies
    'hit_light': [[punch(14)], [punch(16)], [punch(17)], [punch(23)]],
    'hit_blade': [
        [punch(14), layer('things', 'knifeSlice.', -6, 1.2, length=0.25)],
        [punch(18), layer('things', 'knifeSlice.', -6, 1.35, length=0.25)],
        [punch(23), layer('swords', 'sword.6', -6, 1.2, length=0.2)],
    ],
    'hit_heavy': [
        [punch(21, length=0.4), layer('breaking', 'bfh1_hit_07', -2)],
        [punch(22, length=0.4), layer('breaking', 'bfh1_hit_02', -2)],
        [punch(33, length=0.4), layer('breaking', 'bfh1_hit_07', -2, 0.88)],
    ],
    'burst': [
        [layer('spells', 'spell_02', speed=1.1), layer('breaking', 'bfh1_hit_07', -6, 1.2)],
        [layer('spells', 'spell_02', speed=1.25), layer('breaking', 'bfh1_hit_02', -6, 1.3)],
    ],
    'stagger': [
        [layer('blocks', 'impact.2', sharp=True), punch(21, -3, 0.4)],
        [layer('blocks', 'impact.7', sharp=True), punch(22, -3, 0.4)],
    ],
    'defeat': [[layer('buffs', '21_Debuff', length=1.6), layer('breaking', 'bfh1_hit_02', -1, 0.8)]],
    'parry': [
        [layer('clashes', 'sword_clash.1.'), layer('clashes', 'sword_clash.9', -3), layer('things', 'metalPot1', -9, 1.5)],
        [layer('clashes', 'sword_clash.3'), layer('clashes', 'sword_clash.10', -3), layer('things', 'metalPot1', -9, 1.6)],
    ],
    # Warnings: an attack that can be parried, and one that cannot
    'glint': [[layer('gongs', 'bell_02', speed=1.2), layer('rpg', 'metal-ringing', -8, 1.6, length=0.3)]],
    'danger': [[layer('rpg', 'metal-ringing', speed=0.45, length=0.7), layer('swords', 'sword.1.', -8, 0.7, length=0.5)]],
    # What is thrown and what blows up
    'lob': [[layer('swishes', 'swish-4', speed=0.7), layer('spells', 'spell_fire_07', -5, 1.1)]],
    'fuse': [[layer('spells', 'spell_fire_02', speed=1.25), layer('spells', 'spell_fire_01', -3, 1.4, 0.3)]],
    'jug': [[layer('breaking', 'bfh1_glass_breaking_01', speed=0.7), layer('spells', 'spell_fire_06', -2, 0.9), punch(21, -4, 0.3)], [layer('breaking', 'bfh1_glass_breaking_06', speed=0.7, length=0.6), layer('spells', 'spell_fire_06', -2, 1.0), punch(22, -4, 0.3)]],
    'blast': [[layer('gongs', 'explosion', speed=0.62), layer('breaking', 'bfh1_hit_07', -2, 0.6), layer('magic', '04_Fire', -4, 0.9, length=1.1)]],
    'crystal_lob': [[layer('gongs', 'glass_02', speed=0.9, length=0.7), layer('swishes', 'swish-4', -3, 0.6)]],
    'crystal_break': [[layer('breaking', 'bfh1_glass_breaking_01', speed=0.95), layer('gongs', 'glass_01', -5, 0.7, length=0.8), punch(21, -3, 0.3)], [layer('breaking', 'bfh1_glass_breaking_06', speed=0.95, length=0.7), layer('gongs', 'glass_02', -5, 0.65, length=0.8), punch(22, -3, 0.3)]],
    # The three families of reactions
    'accord': [[layer('buffs', '16_Atk_buff', length=1.3), layer('interface', 'glass_004', -4, 0.75)]],
    'tension': [[layer('magic', '18_Thunder', length=1.1), punch(21, -3, 0.4)]],
    'schism': [[layer('magic', '30_Earth', length=1.4, at=0.02), layer('magic', '04_Fire', -3, 0.8, length=1.4)]],
    # The crown of the Heirs: it falls and bounces twice, is picked up, put on and stolen. A bell calls to strike
    'crown_fall': [[layer('breaking', 'bfh1_metal_hit_02', at=0.27, speed=1.5, length=0.6), layer('rpg', 'metal-ringing', -4, 1.5, 0.27, length=0.5), layer('breaking', 'bfh1_metal_hit_04', -5, 1.7, 0.61, length=0.4), layer('rpg', 'metal-ringing', -9, 1.7, 0.61, length=0.4), layer('things', 'metalPot1', -9, 1.7, 0.95), layer('things', 'metalPot2', -12, 1.9, 1.08)]],
    'crown_take': [[layer('rpg', 'metal-ringing', speed=1.3, length=0.5), layer('rpg', 'metal-small1', -4)]],
    'crown_on': [[layer('gongs', 'gong_02', speed=0.95, length=1.8), layer('gongs', 'bell_01', -5, 0.6), layer('rpg', 'chainmail1', -6)]],
    'crown_stolen': [[layer('buffs', '16_Atk_buff', length=1.4), layer('gongs', 'bell_02', -3, 0.9), layer('rpg', 'metal-ringing', -6, 1.2, length=0.5)]],
    'summons': [[layer('gongs', 'bell_01', speed=0.62), layer('gongs', 'bell_01', -3, 0.62, 0.42), layer('swords', 'sword.1.', -6, 0.8, length=0.5)]],
    # What an emblem's power sounds like
    'crown': [[layer('buffs', '17_Def_buff', length=1.5), layer('gongs', 'bell_01', -12, 0.5)]],
    'cradle': [[layer('buffs', '02_Heal')]],
    'fang': [[layer('spells', 'creature_roar_03'), layer('swords', 'sword.7', -12, 0.8)]],
    'torch': [[layer('magic', '04_Fire', length=1.4), layer('spells', 'spell_fire_06', -4)]],
    'swift': [[layer('magic', '25_Wind'), layer('swishes', 'swish-7', -4, 0.5)]],
    'veil': [[layer('buffs', '39_Absorb', length=1.6)]],
    'ultimate': [[layer('magic', '45_Charge', length=1.3), layer('gongs', 'gong_02', -8, 0.75)]],
    'rally': [[layer('buffs', '16_Atk_buff', length=1.5, speed=0.8)]],
    # Bodies moving
    # What creatures let out
    'bite': [[layer('creatures', 'eat_02'), layer('swishes', 'swish-10', -6, 1.2)], [layer('creatures', 'eat_01', length=0.3), layer('swishes', 'swish-12', -6, 1.2)]],
    'snarl': [[layer('dogs', 'dog-snarl')], [layer('dogs', 'dog-growl', speed=1.1)], [layer('dogs', 'dog-grumble', speed=0.9), layer('creatures', 'barking_01', -5, 0.6, 0.1), layer('swishes', 'swish-1', -6, 0.5)]],
    'lunge_roar': [[layer('creatures', 'roar_02', speed=1.05), layer('dogs', 'dog-snarl', -5, 0.8)]],
    'howl': [[layer('creatures', 'howl.', speed=0.40), layer('creatures', 'howl.', -3, 0.34, 0.40), layer('creatures', 'howl.', -12, 0.6, 0.2)]],
    'yelp': [[layer('creatures', 'hurt_03', speed=0.85)], [layer('creatures', 'hurt_03')]],
    'whimper': [[layer('creatures', 'hurt_03', speed=0.8), layer('creatures', 'hurt_04', -4, 0.8, 0.35)]],
    'deep_grunt': [[layer('creatures', 'grunt_01', speed=0.62)], [layer('creatures', 'grunt_03', speed=0.66)]],
    'snort': [[layer('creatures', 'breath', speed=0.62), layer('creatures', 'grunt_05', -5, 0.8, 0.02)], [layer('creatures', 'breath', speed=0.55), layer('creatures', 'grunt_05', -5, 0.72, 0.02)]],
    'inhale': [[layer('creatures', 'nose', speed=0.38), layer('creatures', 'snore', -6, 0.45, 0.1)]],
    'breath_blast': [[layer('creatures', 'roar_02', speed=0.5), layer('magic', '25_Wind', -3, 0.7, length=1.8), layer('creatures', 'roar_01', -4, 0.4, 0.5)]],
    'deep_roar': [[layer('creatures', 'roar_02', speed=0.42), layer('creatures', 'troll_02', -5, 0.45, 0.05), layer('creatures', 'roar_01', -3, 0.36, 0.75)]],
    'deep_groan': [[layer('creatures', 'troll_01', speed=0.55)], [layer('creatures', 'hurt_05', speed=0.55)]],
    'last_breath': [[layer('creatures', 'troll_01', speed=0.45), layer('creatures', 'breath', -4, 0.42, 0.9), layer('breaking', 'bfh1_hit_02', -4, 0.7, 0.85)]],
    'cackle': [[layer('creatures', 'cute_04', speed=0.86), layer('creatures', 'cute_05', -2, 0.94, 0.30)], [layer('creatures', 'cute_05', speed=0.88), layer('creatures', 'cute_01', -2, 0.9, 0.34)]],
    'jeer': [[layer('creatures', 'cute_06', speed=0.80), layer('creatures', 'grunt_04', -9, 1.2)], [layer('creatures', 'cute_07', speed=0.80), layer('creatures', 'grunt_04', -9, 1.3)]],
    'squeal': [[layer('creatures', 'hurt_02', speed=0.82)], [layer('creatures', 'hurt_02', speed=0.92)]],
    'gibber': [[layer('creatures', 'burble_01', speed=0.95), layer('creatures', 'cute_09', -5, 1.1, 0.5), layer('creatures', 'burble_02', -3, 1.05, 1.1)]],
    'shriek': [[layer('creatures', 'scream_01', speed=1.2, length=0.75)]],
    'cat_snarl': [[layer('dogs', 'dog-snarl', speed=0.8), layer('creatures', 'roar_03', -5, 0.8)], [layer('dogs', 'dog-growl', speed=0.85), layer('creatures', 'monster_03', -6, 0.8, 0.1)]],
    'cat_hiss': [[layer('creatures', 'monster_02', speed=0.85), layer('creatures', 'breath', -3, 0.8, 0.05), layer('dogs', 'dog-snarl', -9, 1.1)]],
    'cat_roar': [[layer('creatures', 'roar_02', speed=0.62), layer('dogs', 'dog-snarl', -4, 0.55, 0.05), layer('creatures', 'scream_02', -12, 0.62, 0.05)]],
    'cat_yowl': [[layer('creatures', 'hurt_03', speed=0.62), layer('creatures', 'roar_03', -7, 0.8)], [layer('creatures', 'hurt_03', speed=0.7), layer('dogs', 'dog-snarl', -8, 0.9)]],
    'cat_moan': [[layer('creatures', 'hurt_04', speed=0.5), layer('creatures', 'breath', -6, 0.5, 0.55)]],
    'shell_hiss': [[layer('creatures', 'breath', speed=0.7), layer('creatures', 'monster_02', -9, 0.6), layer('things', 'creak1', -10, 0.6, 0.1, length=0.5)]],
    'shell_shut': [[layer('breaking', 'bfh1_hit_02', speed=0.6), punch(33, -1, 0.5), layer('breaking', 'bfh1_rock_falling_03', -8, 0.9, 0.05, length=0.8)]],
    'shell_shake': [[layer('breaking', 'bfh1_rock_falling_03', speed=0.7, length=1.8), layer('things', 'creak2', -8, 0.45, 0.1)]],
    'quake': [[layer('magic', '30_Earth', speed=0.8, length=1.6), layer('breaking', 'bfh1_hit_07', -1, 0.5), punch(33, -2, 0.5)]],
    'old_bellow': [[layer('creatures', 'howl.', speed=0.26), layer('creatures', 'troll_02', -2, 0.36, 0.05), layer('creatures', 'roar_01', -5, 0.3, 0.3)]],
    'old_snort': [[layer('creatures', 'grunt_03', speed=0.5), layer('creatures', 'breath', -4, 0.6)], [layer('creatures', 'grunt_01', speed=0.48), layer('creatures', 'breath', -4, 0.56)]],
    'old_groan': [[layer('creatures', 'troll_01', speed=0.42), layer('things', 'creak3', -8, 0.45, 0.2)]],
    # The Rumour hardly has a voice: breath, wind and somebody else's words
    'whispers': [[layer('creatures', 'breath', speed=0.9), layer('creatures', 'burble_02', -9, 0.85, 0.12), layer('creatures', 'breath', -2, 1.15, 0.42)], [layer('creatures', 'breath', speed=1.0), layer('creatures', 'burble_01', -9, 0.8, 0.05), layer('creatures', 'breath', -2, 0.85, 0.38)]],
    'ghost_hiss': [[layer('creatures', 'breath', speed=1.1), layer('swishes', 'swish-12', -5, 0.7)]],
    'wail': [[layer('creatures', 'howl.', speed=0.62), layer('creatures', 'scream_01', -9, 0.7, 0.06), layer('creatures', 'howl.', -5, 0.5, 0.45), layer('creatures', 'breath', -8, 0.5, 0.7)]],
    'babble': [[layer('creatures', 'burble_01', speed=0.8), layer('creatures', 'burble_02', -2, 1.1, 0.35), layer('creatures', 'burble_01', -1, 1.25, 0.7), layer('magic', '25_Wind', -6, 0.8, 0.3, length=1.3)]],
    'ghost_moan': [[layer('creatures', 'ooh', speed=0.6), layer('creatures', 'breath', -6, 0.6, 0.2)]],
    'ghost_sigh': [[layer('creatures', 'howl.', speed=0.42), layer('creatures', 'breath', -3, 0.42, 0.7), layer('things', 'cloth3', -6, 0.7, 0.9)]],
    'smoke': [[layer('magic', '25_Wind', speed=1.3, length=0.9), layer('things', 'cloth2', -5, 0.8, length=0.5)], [layer('magic', '25_Wind', speed=1.15, length=0.9), layer('things', 'cloth1', -5, 0.8, length=0.5)]],
    # The Harrier: short harsh cries that fall in pitch, and a lot of air
    'hawk_cry': [[layer('creatures', 'hurt_02', speed=1.38), layer('creatures', 'scream_01', -7, 1.6, 0.04)], [layer('creatures', 'hurt_02', speed=1.5), layer('creatures', 'misc_01', -6, 1.25, 0.03)]],
    'hawk_screech': [[layer('creatures', 'hurt_02', speed=1.3), layer('creatures', 'scream_01', -3, 1.3, 0.02), layer('creatures', 'hurt_02', -1, 1.18, 0.32), layer('creatures', 'scream_02', -7, 1.25, 0.34)]],
    'hawk_squawk': [[layer('creatures', 'misc_01', speed=1.0), layer('creatures', 'hurt_02', -3, 1.05, 0.02)], [layer('creatures', 'misc_01', speed=1.12), layer('creatures', 'hurt_02', -3, 1.15, 0.02)]],
    'hawk_death': [[layer('creatures', 'hurt_02', speed=0.98), layer('creatures', 'scream_01', -6, 1.0, 0.05), layer('creatures', 'misc_03', -9, 0.8, 0.62)]],
    'wingbeat': [[layer('swishes', 'swish-12', speed=0.42), layer('things', 'cloth3', -3, 0.7, length=0.5)], [layer('swishes', 'swish-13', speed=0.4), layer('things', 'cloth1', -3, 0.7, length=0.5)]],
    'swoop': [[layer('magic', '25_Wind', speed=1.7, length=0.9), layer('swishes', 'swish-7', -2, 0.38, 0.04), layer('things', 'cloth3', -10, 1.1, length=0.5)]],
    'downfall': [[punch(33, length=0.45), layer('things', 'cloth3', -4, 0.8, 0.05, length=0.6), layer('breaking', 'bfh1_rock_falling_03', -10, 1.2, 0.08, length=0.6), layer('things', 'cloth1', -7, 1.2, 0.3, length=0.4)]],
    'hoofbeat': [[punch(21, length=0.4), layer('steps', 'StoneL1.ogg', -5, 0.6, length=0.3)], [punch(22, length=0.4), layer('steps', 'StoneR2.ogg', -5, 0.6, length=0.3)], [punch(33, length=0.4), layer('steps', 'StoneL3.ogg', -5, 0.6, length=0.3)]],

    'step': each(('steps', ['StoneL1.ogg', 'StoneR1.ogg', 'StoneL2.ogg', 'StoneR2.ogg', 'StoneL3.ogg', 'StoneR3.ogg']), length=0.24),
    'jump': [[layer('moves', '30_Jump'), layer('rpg', 'cloth.', -8)]],
    'land': [[layer('moves', '45_Landing'), layer('steps', 'StoneL1.ogg', -4, 0.85, length=0.24)]],
    'dodge': [
        [layer('swishes', 'swish-7', speed=0.5), layer('things', 'cloth3', -5, 1.3, length=0.35)],
        [layer('swishes', 'swish-8', speed=0.5), layer('things', 'cloth1', -5, 1.3, length=0.35)],
    ],
    'climb': [[layer('moves', '42_Cling', -3), layer('things', 'cloth1', 0, 0.9, length=0.4)]],
    # Tarry: what its few living things sound like, and what the rest does if they stop
    'lamp_take': [[layer('things', 'metalLatch', speed=1.1), layer('things', 'metalClick', -6, 0.9, 0.08), layer('rpg', 'metal-small1', -14, 0.8, 0.1, length=0.5)]],
    'lamp_hang': [[layer('things', 'metalClick', speed=0.8), layer('rpg', 'metal-small2', -9, 0.75, 0.05, length=0.6)]],
    'lamp_out': [[layer('swishes', 'swish-13', speed=0.42), layer('spells', 'spell_fire_01', -10, 0.6, length=0.7)]],
    'lurch': [[layer('breaking', 'bfh1_rock_falling_03', speed=0.5, length=3.0), layer('magic', '30_Earth', -2, 0.45, length=3.0), layer('gongs', 'gong_01', -4, 0.4)]],
    'doze': [[layer('gongs', 'gong_02', speed=0.4), layer('gongs', 'bell_01', -14, 0.4, 0.6)]],
    'door': [[layer('things', 'metalLatch', -5, 0.8), layer('things', 'creak1', -3, 0.6, 0.45), layer('things', 'doorOpen_1', 0, 0.75, 0.3), layer('things', 'creak3', -6, 0.55, 1.3)]],
    'rope': [[layer('things', 'creak2', speed=0.7), layer('things', 'creak3', -4, 0.6, 0.7)], [layer('things', 'creak1', speed=0.65), layer('things', 'creak2', -4, 0.55, 0.8)]],
    'little_lamp': [[layer('gongs', 'glass_01', speed=0.8, length=1.0), layer('swishes', 'swish-12', -10, 0.6)], [layer('gongs', 'glass_02', speed=0.8, length=1.0), layer('swishes', 'swish-13', -10, 0.6)]],
    # The interface: a book, since the emblems come from one
    'press': [[layer('interface', 'select_002')]],
    'focus': [[layer('interface', 'select_001')]],
    'page': each(('things', ['bookFlip2', 'bookFlip3']), length=0.3),
    'open': [[layer('things', 'bookOpen')]],
    'close': [[layer('things', 'bookClose')]],
    'swap': [[layer('swishes', 'swish-4', speed=0.7), layer('interface', 'glass_003', -5), layer('things', 'cloth2', -8, 1.4, length=0.25)]],
    'chain': [[layer('gongs', 'bell_01', speed=0.75), layer('swishes', 'swish-7', -2, 0.4)]],
}

# How loud the loudest twentieth of a second of an effect is, and the highest peak, in dB
EFFECT_LEVEL = -15.0
PEAK = -1.5
MUSIC_LEVEL = -17.0 # LUFS


def fetch(source):
    """The path of a source's recording, or the folder of its unpacked archive."""
    url = SOURCES[source]
    target = RECORDINGS / (source if Path(url).suffix in ('.zip', '.7z') else source + Path(url).suffix)
    if target.exists():
        return target
    RECORDINGS.mkdir(exist_ok=True)
    request = urllib.request.Request(url, headers={'User-Agent': 'sound-fetch'})
    archive = RECORDINGS / f'{source}.part'
    archive.write_bytes(urllib.request.urlopen(request, timeout=120).read())
    if target.suffix:
        archive.rename(target)
        return target
    unpack(archive, Path(url).suffix, target)
    archive.unlink()
    return target


def unpack(archive, kind, folder):
    """Into a folder of its own. Both libraries refuse to write anywhere else."""
    if kind == '.zip':
        with zipfile.ZipFile(archive) as packed:
            packed.extractall(folder)
        return
    import py7zr
    with py7zr.SevenZipFile(archive) as packed:
        packed.extractall(folder)


def find(source, name):
    path = fetch(source)
    if path.is_file():
        return path
    found = sorted(p for p in path.rglob(f'*{name}*') if p.suffix.lower() in ('.wav', '.ogg', '.flac', '.mp3') and '__MACOSX' not in p.parts)
    if not found:
        raise SystemExit(f'{source} has no {name}')
    return found[0]


def read(path, channels=1, rate=RATE):
    command = ['ffmpeg', '-v', 'error', '-i', path, '-ac', str(channels), '-ar', str(rate), '-f', 'f32le', '-']
    data = np.frombuffer(subprocess.run(command, capture_output=True, check=True).stdout, np.float32)
    return data.reshape(-1, channels).astype(np.float64)


def write(path, sound, quality):
    path.parent.mkdir(parents=True, exist_ok=True)
    command = ['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(RATE), '-ac', str(sound.shape[1]), '-i', '-',
               '-map_metadata', '-1', '-fflags', '+bitexact', '-flags:a', '+bitexact', '-c:a', 'libvorbis', '-q:a', str(quality), path]
    subprocess.run(command, input=sound.astype(np.float32).tobytes(), check=True)


def gain(db):
    return 10 ** (db / 20)


def loudest(sound):
    """Loudness of the loudest twentieth of a second, in dB."""
    window = RATE // 20
    power = np.convolve((sound ** 2).mean(1), np.ones(window) / window)
    return 10 * np.log10(power.max() + 1e-12)


def trimmed(sound, sharp):
    """Without the silence before and after, and without what comes before the blow."""
    size = np.abs(sound).max(1) / np.abs(sound).max()
    start = np.argmax(size > gain(-9 if sharp else -42))
    return sound[max(start - 80, 0):len(size) - np.argmax(size[::-1] > gain(-42))]


def faded(sound, start, end):
    """Fades in and out over so many seconds."""
    sound = sound.copy()
    first, last = min(int(start * RATE), len(sound)), min(int(end * RATE), len(sound))
    if first:
        sound[:first] *= np.linspace(0, 1, first)[:, None]
    if last:
        sound[-last:] *= np.cos(np.linspace(0, np.pi / 2, last))[:, None] ** 2
    return sound


def without_rumble(sound, below):
    spectrum = np.fft.rfft(sound, axis=0)
    frequencies = np.fft.rfftfreq(len(sound), 1 / RATE)
    return np.fft.irfft(spectrum * (1 / (1 + (below / np.maximum(frequencies, 1)) ** 4))[:, None], len(sound), axis=0)


def prepared(part):
    # Reading it at another rate changes speed and pitch together, as a tape would.
    sound = trimmed(read(find(part['source'], part['file']), rate=int(RATE / part['speed'])), part['sharp'])
    if part['length']:
        sound = faded(sound[:int(part['length'] * RATE)], 0, part['length'] * 0.55)
    sound = faded(sound, 0.001, 0.02) * gain(part['db'] - loudest(sound))
    return np.concatenate([np.zeros((int(part['at'] * RATE), 1)), sound])


def mixed(sounds):
    total = np.zeros((max(map(len, sounds)), sounds[0].shape[1]))
    for sound in sounds:
        total[:len(sound)] += sound
    return total


def levelled(sound, level=EFFECT_LEVEL):
    """Brought to a loudness. Peaks that stick out are rounded off."""
    sound = sound * gain(level - loudest(sound))
    top = gain(PEAK)
    return np.tanh(sound / top) * top if np.abs(sound).max() > top else sound


def loudness(sound):
    """LUFS of a whole piece."""
    command = ['ffmpeg', '-hide_banner', '-f', 'f32le', '-ar', str(RATE), '-ac', str(sound.shape[1]), '-i', '-', '-af', 'ebur128', '-f', 'null', '-']
    report = subprocess.run(command, input=sound.astype(np.float32).tobytes(), capture_output=True, check=True).stderr.decode()
    return float(report.rsplit('I:', 1)[1].split('LUFS')[0])


def as_music(sound, level=MUSIC_LEVEL):
    sound = sound * gain(level - loudness(sound))
    return sound * min(1.0, gain(PEAK) / np.abs(sound).max())


def looped(track, start, end, ring=0.35):
    """Ends so that jumping back sounds like going on: the music at the end rings out under
    the same bar near the beginning. Returns it with where to jump back to, in seconds."""
    lead = int(0.02 * RATE)
    first, last, tail = int(start * RATE), int(end * RATE), int(ring * RATE)
    result = track[:last + tail].copy()
    joint = slice(last - lead, last + tail)
    coming = np.concatenate([np.linspace(0, 1, lead), np.ones(tail)])
    going = np.concatenate([np.linspace(1, 0.35, lead), 0.35 * np.cos(np.linspace(0, np.pi / 2, tail)) ** 2])
    result[joint] = track[joint] * going[:, None] + track[first - lead:first + tail] * coming[:, None]
    return result, start + ring


def battle_track():
    """Nine phrases of 16 seconds that lead into each other."""
    track, back_to = looped(read(find('battle', ''), 2), 6.4, 150.4)
    write(OUT_DIR / 'music/into_the_wilds.ogg', as_music(track), 3)
    print(f'into_the_wilds: {len(track) / RATE:.2f} s, loop_offset = {back_to:.2f}')


def calm_track():
    """The gentle first part, before the piece swells."""
    track = read(find('calm', ''), 2)[:126 * RATE]
    write(OUT_DIR / 'music/echoes_of_home.ogg', as_music(faded(track, 0, 6.0), MUSIC_LEVEL - 3), 3)


def still_track():
    """Up to where the piece takes a breath."""
    track = read(find('still', ''), 2)[:int(142.5 * RATE)]
    write(OUT_DIR / 'music/at_the_end_of_all_things.ogg', as_music(faded(track, 0, 6.0), MUSIC_LEVEL - 3), 3)


def hum():
    """What a star sounds like that is asleep on its feet: G and D, breathing. Made of waves
    that fit into the loop a whole number of times, so there is no seam."""
    seconds = 8
    time = np.arange(seconds * RATE) / RATE
    fit = lambda pitch: round(pitch * seconds) / seconds
    breath = lambda turns, phase: 0.65 + 0.35 * np.sin(2 * np.pi * (turns * time / seconds + phase))
    waves = [(98.0, 1.0, 1), (98.0 + 2 / seconds, 0.7, 1), (146.83, 0.55, 2), (196.0, 0.5, 1), (196.0 + 3 / seconds, 0.4, 2), (293.66, 0.26, 3), (392.0, 0.16, 2), (587.33, 0.07, 3), (783.99, 0.05, 5), (1174.66, 0.02, 4)]
    sound = sum(size * breath(turns, 0.37 * index) * np.sin(2 * np.pi * fit(pitch) * time) for index, (pitch, size, turns) in enumerate(waves))
    write(OUT_DIR / 'effects/hum.ogg', levelled(sound[:, None], -20), 3)


def drum(pitch, chance):
    """A great drum of hide: its tone sinks as the skin comes to rest, after the slap of a hand."""
    time = np.arange(int(2.2 * RATE)) / RATE
    turns = 2 * np.pi * np.cumsum(pitch * (1 + 0.55 * np.exp(-time / 0.045))) / RATE
    skin = sum(size * np.sin(turns * ratio) * np.exp(-time / ring) for ratio, size, ring in [(1, 1.0, 0.55), (1.59, 0.45, 0.28), (2.14, 0.3, 0.2), (2.65, 0.16, 0.13)])
    slap = softened(chance.standard_normal(len(time)), 24) * np.exp(-time / 0.018) * 2.2
    return faded((skin + slap)[:, None], 0.001, 0.6)


def knock(pitch, chance, seconds=0.22):
    """A plank that strikes something: a few short tones that do not fit each other."""
    time = np.arange(int(seconds * RATE)) / RATE
    tones = sum(np.sin(2 * np.pi * pitch * ratio * time + chance.random() * 6) * np.exp(-time * (18 + 9 * ratio)) for ratio in (1.0, 1.83, 2.71, 4.4))
    return (tones + softened(chance.standard_normal(len(time)), 7) * np.exp(-time / 0.012) * 1.5)[:, None]


def crash():
    """A pile of wood gives way: a splintering blow, then planks that come down one by one."""
    chance = np.random.default_rng(6)
    time = np.arange(int(0.5 * RATE)) / RATE
    splinter = softened(chance.standard_normal(len(time)), 5) * np.exp(-time / 0.09) * (chance.random(len(time)) > 0.35)
    parts = [splinter[:, None] * 2.4, knock(95, chance, 0.5) * 1.3]
    for at in np.sort(chance.random(15) ** 1.4) * 1.05 + 0.04:
        plank = knock(chance.uniform(170, 520), chance) * chance.uniform(0.35, 0.9) * (1.2 - at * 0.6)
        parts.append(np.concatenate([np.zeros((int(at * RATE), 1)), plank]))
    return faded(mixed(parts), 0.001, 0.25)


def clack(pitch, chance, seconds=0.16):
    """Two pebbles: short high tones, and hardly any noise."""
    time = np.arange(int(seconds * RATE)) / RATE
    tones = sum(size * np.sin(2 * np.pi * pitch * ratio * time + chance.random() * 6) * np.exp(-time * (38 + 16 * ratio)) for ratio, size in ((1.0, 1.0), (1.47, 0.8), (2.32, 0.6), (3.9, 0.3)))
    return (tones + softened(chance.standard_normal(len(time)), 4) * np.exp(-time / 0.004) * 1.2)[:, None]


def grind(chance, seconds, ends):
    """A great stone slides over another: it sticks and gives way many times a second, low and
    rough. If it [ends] there, it falls into its place."""
    time = np.arange(int(seconds * RATE)) / RATE
    share = time / seconds
    grains = softened(chance.standard_normal(len(time)), 90) + 0.35 * softened(chance.standard_normal(len(time)), 14)
    catches = 0.55 + 0.45 * np.sin(2 * np.pi * np.cumsum(17 + 9 * np.sin(2 * np.pi * share * 1.3) + 5 * softened(chance.standard_normal(len(time)), 4000)) / RATE) ** 3
    body = sum(size * np.sin(2 * np.pi * pitch * time + 2.2 * np.cumsum(softened(chance.standard_normal(len(time)), 900)) / 900) for pitch, size in ((46, 0.35), (71, 0.22), (118, 0.10)))
    sound = ((grains * 1.3 + body) * catches * np.minimum(share / 0.12, 1) * np.minimum((1 - share) / 0.15, 1))[:, None]
    if not ends:
        return faded(sound, 0.05, 0.3)
    ring = np.arange(int(0.7 * RATE)) / RATE
    thud = sum(size * np.sin(2 * np.pi * pitch * ring * (1 + 0.25 * np.exp(-ring / 0.03))) * np.exp(-ring / fades) for pitch, size, fades in ((52, 1.6, 0.16), (87, 0.9, 0.10), (143, 0.4, 0.05)))
    thud += softened(chance.standard_normal(len(ring)), 20) * np.exp(-ring / 0.02) * 1.2
    return faded(mixed([sound, np.concatenate([np.zeros((int(seconds * 0.9 * RATE), 1)), thud[:, None]])]), 0.01, 0.3)


def stones():
    """The lid of the eye goes up and comes down, and a pebble is laid on others."""
    chance = np.random.default_rng(8)
    write(OUT_DIR / 'effects/lid_open_1.ogg', levelled(grind(chance, 1.7, False)), 3)
    write(OUT_DIR / 'effects/lid_shut_1.ogg', levelled(grind(chance, 0.5, True)), 3)
    for number, pitch in enumerate((1450.0, 1720.0, 1240.0), 1):
        settles = np.concatenate([np.zeros((int(0.07 * RATE), 1)), clack(pitch * 1.12, chance) * 0.35])
        write(OUT_DIR / f'effects/pebble_{number}.ogg', levelled(mixed([clack(pitch, chance), settles])), 3)


def string(pitch, chance, seconds, damped):
    """A thread that somebody plucks: its high tones fade first."""
    time = np.arange(int(seconds * RATE)) / RATE
    tones = sum(np.sin(2 * np.pi * pitch * part * (1 + 0.0004 * part * part) * time) / part ** 1.1 * np.exp(-time * (damped + 2.6 * part)) for part in range(1, 9))
    return (tones + softened(chance.standard_normal(len(time)), 6) * np.exp(-time / 0.003) * 0.5)[:, None]


def threads():
    """A thread is tied, a thread is cut, and what it sounds like to recover beside a fire."""
    chance = np.random.default_rng(11)
    later = lambda sound, at: np.concatenate([np.zeros((int(at * RATE), 1)), sound])
    for number, pitch in enumerate((392.0, 440.0), 1):
        write(OUT_DIR / f'effects/tied_{number}.ogg', levelled(mixed([string(pitch, chance, 0.7, 4), later(string(pitch * 1.5, chance, 0.6, 5) * 0.6, 0.09)])), 3)
        time = np.arange(int(0.12 * RATE)) / RATE
        snap = softened(chance.standard_normal(len(time)), 3) * np.exp(-time / 0.012)
        sinks = string(pitch * 1.34, chance, 0.35, 14) * 0.7
        write(OUT_DIR / f'effects/torn_{number}.ogg', levelled(mixed([snap[:, None] * 1.6, sinks, later(string(pitch * 0.67, chance, 0.4, 11) * 0.5, 0.05)])), 3)
    for number, (low, high) in enumerate(((294.0, 440.0), (330.0, 494.0), (294.0, 370.0)), 1):
        time = np.arange(int(1.5 * RATE)) / RATE
        breath = sum(size * np.sin(2 * np.pi * tone * time + 0.25 * np.sin(2 * np.pi * 4.6 * time)) for tone, size in ((low, 1.0), (high, 0.6), (low * 2, 0.16)))
        write(OUT_DIR / f'effects/mending_{number}.ogg', levelled(faded((breath * np.sin(np.pi * time / 1.5) ** 1.5)[:, None], 0.05, 0.4)), 3)


def downs():
    """A gust that sweeps by, a ribbon that snaps in it, and the bell of a wagon."""
    chance = np.random.default_rng(23)
    for number, seconds in enumerate((2.3, 2.6), 1):
        time = np.arange(int(seconds * RATE)) / RATE
        air = chance.standard_normal(len(time))
        low, high = softened(air, 90), softened(air, 26)
        swell = np.interp(time / seconds, [0, 0.22, 0.4, 1], [0, 1, 0.75, 0]) ** 1.6
        whistle = 0.05 * np.sin(2 * np.pi * np.cumsum(430 + 160 * swell + 12 * softened(chance.standard_normal(len(time)), 6000)) / RATE)
        write(OUT_DIR / f'effects/gust_{number}.ogg', levelled(((low * (1 - 0.5 * swell) + high * 0.8 * swell + whistle) * swell)[:, None]), 3)
    for number, beats in enumerate(((0.0, 0.07, 0.15), (0.0, 0.09, 0.16)), 1):
        time = np.arange(int(0.34 * RATE)) / RATE
        cloth = softened(chance.standard_normal(len(time)), 9)
        flaps = sum((time >= at) * np.exp(-np.maximum(time - at, 0) / 0.022) * size for at, size in zip(beats, (1.0, 0.75, 0.5)))
        write(OUT_DIR / f'effects/ribbon_{number}.ogg', levelled(faded((cloth * flaps)[:, None], 0.002, 0.05)), 3)
    for number, pitch in enumerate((1318.5, 1480.0, 1174.7), 1):
        time = np.arange(int(1.1 * RATE)) / RATE
        ring = sum(size * np.sin(2 * np.pi * pitch * part * time) * np.exp(-time / fades) for part, size, fades in ((1.0, 1.0, 0.34), (2.41, 0.5, 0.16), (3.9, 0.28, 0.08), (0.5, 0.3, 0.4)))
        write(OUT_DIR / f'effects/bell_{number}.ogg', levelled(faded(ring[:, None], 0.001, 0.3)), 3)


def sleeper():
    """The snoring of something very large: a rattle on the way in, and a long sigh on the way out."""
    chance = np.random.default_rng(41)
    for number, (flutter, seconds) in enumerate(((23.0, 3.7), (20.5, 3.9)), 1):
        time = np.arange(int(seconds * RATE)) / RATE
        air = chance.standard_normal(len(time))
        inward = np.interp(time, [0.0, 0.5, 1.15, 1.45], [0, 0.8, 1, 0]) ** 1.4
        outward = np.interp(time, [1.75, 2.05, 2.6, seconds], [0, 0.75, 0.5, 0]) ** 1.3
        beat = np.cumsum(flutter * (1 + 0.10 * softened(chance.standard_normal(len(time)), 9000) * 60)) / RATE
        rattle = np.exp(-((beat % 1.0) / 0.22))
        throat = sum(size * np.sin(2 * np.pi * pitch * time + turn) for pitch, size, turn in ((62, 1.0, 0.0), (97, 0.7, 1.1), (151, 0.35, 2.0)))
        rough = softened(air, 60) * 6
        wave = inward * rattle * (0.55 * throat + rough) + outward * (0.5 * softened(air, 34) * 5 + 0.12 * throat)
        write(OUT_DIR / f'effects/snore_{number}.ogg', levelled(faded(wave[:, None], 0.02, 0.2)), 3)


def water():
    """Steps in shallow water, and a gulp of it."""
    chance = np.random.default_rng(52)
    for number in range(1, 5):
        time = np.arange(int(0.62 * RATE)) / RATE
        air = chance.standard_normal(len(time))
        slap = softened(air, 5) * np.exp(-time / 0.045)
        wash = softened(air, 13) * np.interp(time, [0, 0.05, 0.16, 0.62], [0, 0.4, 0.9, 0]) ** 1.5 * 1.4
        drops = sum(_drop(time, at, pitch, size) for at, pitch, size in zip(chance.uniform(0.05, 0.42, 7), chance.uniform(420, 1300, 7), chance.uniform(0.05, 0.16, 7)))
        write(OUT_DIR / f'effects/splash_{number}.ogg', levelled(faded((slap + wash + drops)[:, None], 0.001, 0.1)), 3)
    for number, beats in enumerate(((0.0, 0.34), (0.0, 0.30)), 1):
        time = np.arange(int(0.8 * RATE)) / RATE
        gulps = sum(_drop(time, at + 0.02, 190 + 25 * turn, 1.0) + 0.5 * _drop(time, at + 0.075, 300 + 30 * turn, 0.8) for turn, at in enumerate(beats))
        wet = softened(chance.standard_normal(len(time)), 8) * sum((time >= at) * np.exp(-np.maximum(time - at, 0) / 0.03) for at in beats) * 0.25
        write(OUT_DIR / f'effects/gulp_{number}.ogg', levelled(faded((gulps + wet)[:, None], 0.002, 0.1)), 3)


def _drop(time, at, pitch, size):
    """A bubble that closes: its pitch rises while it fades."""
    since = np.maximum(time - at, 0)
    return size * (time >= at) * np.sin(2 * np.pi * pitch * (since + 3.2 * since ** 2)) * np.exp(-since / 0.035) * np.minimum(since / 0.003, 1)


def softened(noise, width):
    """Noise without what is higher than a few samples can hold."""
    soft = np.convolve(noise, np.hanning(width + 2)[1:-1], 'same')
    return soft / np.abs(soft).max()


def drums():
    chance = np.random.default_rng(3)
    for number, pitch in enumerate((62.0, 55.0), 1):
        write(OUT_DIR / f'effects/drum_{number}.ogg', levelled(drum(pitch, chance)), 3)


def crashes():
    write(OUT_DIR / 'effects/crash_1.ogg', levelled(crash()), 3)


def takeover():
    """An ideology takes over the arena: the battle track's last chord over a gong."""
    chord = read(find('battle', ''), 2)[int(223.99 * RATE):int(228.2 * RATE)]
    chord = faded(chord, 0.005, 2.0)
    gong = np.repeat(prepared(layer('gongs', 'gong_02', speed=0.5)), 2, axis=1)
    write(OUT_DIR / 'music/takeover.ogg', levelled(mixed([chord * gain(-loudest(chord)), gong * gain(-7)]), -13), 3)


def wind():
    """A breeze that goes round without a seam."""
    gusts = without_rumble(read(find('gusts', '')), 90)
    slow = without_rumble(read(find('gusts', ''), rate=int(RATE / 0.63)), 90)
    length = len(slow) * 2
    turn = lambda sound: np.resize(np.roll(sound[:, 0], len(sound) // 3), length)[:, None]
    seam = int(0.5 * RATE)
    sound = turn(slow) + 0.6 * turn(gusts)
    rise = np.linspace(0, 1, seam)[:, None]
    sound[-seam:] = sound[-seam:] * np.sqrt(1 - rise) + sound[:seam] * np.sqrt(rise)
    write(OUT_DIR / 'effects/wind.ogg', levelled(sound[seam:], -20), 3)


SPECIAL = {'battle': battle_track, 'calm': calm_track, 'still': still_track, 'hum': hum, 'drum': drums, 'crash': crashes, 'stones': stones, 'threads': threads, 'downs': downs, 'sleeper': sleeper, 'water': water, 'takeover': takeover, 'wind': wind}


def effect(name):
    for number, parts in enumerate(EFFECTS[name], 1):
        sound = levelled(mixed([prepared(part) for part in parts]))
        write(OUT_DIR / f'effects/{name}_{number}.ogg', faded(sound, 0, 0.03), 4)


def main(names):
    for source in SOURCES:
        fetch(source)
    names = names or [*SPECIAL, *EFFECTS]
    with ThreadPoolExecutor(3) as workers:
        list(workers.map(lambda name: SPECIAL[name]() if name in SPECIAL else effect(name), names))


if __name__ == '__main__':
    main(sys.argv[1:])
