"""Compares shanten_gen.dart output with mahjong 2.3.0."""
import json
import sys

from mahjong.shanten import Shanten

bad = 0
n = 0
for line in open(sys.argv[1]):
    h = json.loads(line)
    n += 1
    want = (Shanten.calculate_shanten(h["c"]), Shanten.calculate_shanten_for_regular_hand(h["c"]))
    if want != (h["s"], h["r"]):
        bad += 1
        if bad <= 10:
            print("mismatch", h, "expected", want)
print(f"{n - bad}/{n} agree")
sys.exit(1 if bad else 0)
