from dataclasses import replace

from characters import oma_parts, oma_shepherd

CHARACTER = replace(oma_shepherd.CHARACTER, pieces=lambda: oma_shepherd._pieces(oma_parts.LONG_LOCK))
