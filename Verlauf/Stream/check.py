"""Reject failed Godot coroutine assertions even if the main loop reached quit()."""
from pathlib import Path
import re

def read(name, marker):
    log = (Path(__file__).parent / name).read_text()
    if "ERROR" in log or "WARNING" in log or not log.strip().endswith(marker):
        raise ValueError(f"Invalid or incomplete run: {name}")
    for token in ["surface (131, 0, 11) -> (131.0, -0.5, 11.0)",
                  "surface (133, 1, 11) -> (133.0, 1.5, 11.0)"]:
        if log.count(token) != 2:
            raise ValueError(token)
    if "old block released" not in log or re.search(r"stalls [1-9]",log):
        raise ValueError("Release or movement failed")
    return log

first=read("first.log","FIRST OK")
again=read("restart.log","RESTART OK")
if "baked " not in first or "baked " in again:
    raise ValueError("Generator ran on restart or first run missing")
for token in ("active 0 cells 0", "center (31, 25) active 9", "SCALE OK", "Restart 0"):
    if token not in again:
        raise ValueError(token)
if again.count("center (31, 31) active 9")!=2:
    raise ValueError("Missing return")
print("Both processes verified")
