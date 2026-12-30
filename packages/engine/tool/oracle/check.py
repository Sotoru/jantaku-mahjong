"""Scores every hand from gen.dart with the `mahjong` library and reports
disagreements with our engine. Exit code 1 on any mismatch.

    python check.py hands.jsonl
"""
import json
import sys

from mahjong.constants import EAST
from mahjong.hand_calculating.hand import HandCalculator
from mahjong.hand_calculating.hand_config import HandConfig, OptionalRules
from mahjong.meld import Meld

TYPES = {"chi": Meld.CHI, "pon": Meld.PON, "daiminkan": Meld.KAN, "shouminkan": Meld.SHOUMINKAN, "ankan": Meld.KAN}
RULES = OptionalRules(has_open_tanyao=True, has_aka_dora=True, has_double_yakuman=True, kiriage=False)

bad = 0
n = 0
for line in open(sys.argv[1]):
    h = json.loads(line)
    w = h["win"]
    melds = [
        Meld(TYPES[m["type"]], m["tiles"], opened=m["type"] != "ankan", called_tile=m.get("called"))
        for m in w["melds"]
    ]
    tiles = w["hand"] + [t for m in w["melds"] for t in m["tiles"]]
    cfg = HandConfig(
        is_tsumo="from" not in w,
        is_riichi=w.get("riichi", False) or w.get("doubleRiichi", False),
        is_ippatsu=w.get("ippatsu", False),
        is_haitei=w.get("haitei", False),
        is_houtei=w.get("houtei", False),
        is_rinshan=w.get("rinshan", False),
        is_chankan=w.get("chankan", False),
        is_daburu_riichi=w.get("doubleRiichi", False),
        tsumi_number=h["honba"],
        player_wind=EAST + h["seatWind"],
        round_wind=EAST + h["roundWind"],
        options=RULES,
    )
    r = HandCalculator.estimate_hand_value(tiles, w["tile"], melds=melds, dora_indicators=h["dora"],
                                           ura_dora_indicators=h["ura"] or None, config=cfg)
    n += 1
    if r.error:
        theirs = {"han": 0, "fu": 0, "total": 0}
    else:
        theirs = {"han": r.han, "fu": r.fu, "total": r.cost["total"]}
    ours = h["ours"]
    yakuman = ours["yakuman"] > 0
    same = ours["total"] == theirs["total"] and ours["han"] == theirs["han"] and (yakuman or ours["fu"] == theirs["fu"])
    if not same:
        bad += 1
        if bad <= 15:
            print(json.dumps({"ours": ours, "theirs": {**theirs, "yaku": [str(y) for y in (r.yaku or [])], "err": r.error, "fu_details": r.fu_details}, "hand": w, "seatWind": h["seatWind"], "roundWind": h["roundWind"]}))
print(f"{n - bad}/{n} agree", file=sys.stderr)
sys.exit(1 if bad else 0)
