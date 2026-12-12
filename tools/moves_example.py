"""Animated moves: which video and which seconds to cut (EXAMPLE, no real sources).

Copy this file to tools/moves_local.py (git-ignored) and fill in your own videos:
video_id is any text that appears in the video's file name under --dir (an Instagram or
YouTube ID works well). None = draw a placeholder card. Keep the order: the index is the
media number used in source/Program.mc, so add new moves at the end.

(name, video_id, start_s, end_s, frac)
frac: where to place the 3:4 crop (tall video: 0 = top, 1 = bottom; wide video: 0 = left, 1 = right).
"""

MOVES = [
    ("Split squat", None, 0, 0, 0.5),           # 0
    ("Thomas stretch", None, 0, 0, 0.5),        # 1
    ("Hip ext + abd", None, 0, 0, 0.5),         # 2
    ("Foot-wall RDL", None, 0, 0, 0.5),         # 3
    ("Bridge squeeze", None, 0, 0, 0.5),        # 4
    ("Slider lunge", None, 0, 0, 0.5),          # 5
    ("Step-down", None, 0, 0, 0.5),             # 6
    ("Roll + flex/extend", None, 0, 0, 0.5),    # 7
    ("Glute med band", None, 0, 0, 0.5),        # 8
    ("Copenhagen short", None, 0, 0, 0.5),      # 9
    ("Band TKE", None, 0, 0, 0.5),              # 10
    ("Hamstring stretch", None, 0, 0, 0.5),     # 11
    ("SL ham bridge", None, 0, 0, 0.5),         # 12
    ("Spanish squat", None, 0, 0, 0.5),         # 13
    ("SL box lowers", None, 0, 0, 0.5),         # 14
    ("Nordic curl", None, 0, 0, 0.5),           # 15
    ("Copenhagen bridge", None, 0, 0, 0.5),     # 16
    ("Reverse Copenhagen", None, 0, 0, 0.5),    # 17
    ("Tib raises", None, 0, 0, 0.5),            # 18
    ("Wall calf raise", None, 0, 0, 0.5),       # 19
    ("Bent-knee calf", None, 0, 0, 0.5),        # 20
    ("Lateral pogos", None, 0, 0, 0.5),         # 21
    ("Box jumps", None, 0, 0, 0.5),             # 22
    ("Broad jumps", None, 0, 0, 0.5),           # 23
    ("Multi-dir jumps", None, 0, 0, 0.5),       # 24
    ("Eccentric SL RDL", None, 0, 0, 0.5),      # 25
    ("Dynamic Bulgarian", None, 0, 0, 0.5),     # 26
]
