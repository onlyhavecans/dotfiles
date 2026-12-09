#!/usr/bin/env python3
"""Weekly review: time by area and value, pomodoro share, best hours.
Usage: timew review [:week | range]
Tags: an area, 'high' or 'low', and 'pomo' for pomodoro work phases."""
import json
import sys
from collections import defaultdict
from datetime import datetime, timedelta, timezone

cfg = {}
for line in sys.stdin:
    if not line.strip():
        break
    k, _, v = line.partition(":")
    cfg[k.strip()] = v.strip()
intervals = json.load(sys.stdin)
areas = cfg.get("reports.review.areas", "").split(",")


def ts(s):
    return datetime.strptime(s, "%Y%m%dT%H%M%SZ").replace(tzinfo=timezone.utc).astimezone()


area_val = defaultdict(lambda: defaultdict(float))  # area -> value -> hours
pomo = defaultdict(float)  # value -> hours
hour_all = defaultdict(float)
hour_high = defaultdict(float)
now = datetime.now().astimezone()

for iv in intervals:
    tags = set(iv.get("tags", []))
    area = next((a for a in areas if a in tags), "unsorted")
    value = "high" if "high" in tags else "low" if "low" in tags else "unrated"
    start = ts(iv["start"])
    end = ts(iv["end"]) if "end" in iv else now
    hours = (end - start).total_seconds() / 3600
    area_val[area][value] += hours
    if "pomo" in tags:
        pomo[value] += hours
    # Split by clock hour for the best-hours table.
    t = start
    while t < end:
        nxt = min(end, t.replace(minute=0, second=0, microsecond=0) + timedelta(hours=1))
        h = (nxt - t).total_seconds() / 3600
        hour_all[t.hour] += h
        if value == "high":
            hour_high[t.hour] += h
        t = nxt

vals = ("high", "low", "unrated")
row = "{:<10}" + "{:>8}" * 4
print(row.format("area", *vals, "total"))
tot = defaultdict(float)
for a in sorted(area_val, key=lambda a: -sum(area_val[a].values())):
    v = area_val[a]
    for k in vals:
        tot[k] += v[k]
    print(row.format(a, *(f"{v[k]:.1f}" for k in vals), f"{sum(v.values()):.1f}"))
all_h = sum(tot.values())
print(row.format("total", *(f"{tot[k]:.1f}" for k in vals), f"{all_h:.1f}"))
if not all_h:
    sys.exit()

print(f"\nhigh : low      {tot['high']:.1f} : {tot['low']:.1f}")
share = f"pomo share      {sum(pomo.values()) / all_h:.0%} of all"
if tot["high"]:
    share += f", {pomo['high'] / tot['high']:.0%} of high"
print(share)

print("\nhour   all  high")
for h in sorted(hour_all):
    print(f"{h:02d}    {hour_all[h]:4.1f}  {hour_high[h]:4.1f}  {'#' * round(hour_high[h] * 2)}")
