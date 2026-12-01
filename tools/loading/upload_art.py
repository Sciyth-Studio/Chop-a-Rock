import json
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))), "scripts"))
from upload_icons import api_key, upload

OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))), "assets", "Icons", "LoadingScreen")
NAMES = ["Crack1", "Crack2", "Crack3", "HalfLeft", "HalfRight"]

key = api_key()
ids = {}
for name in NAMES:
    ids[name] = upload(key, os.path.join(OUT, f"{name}.png"), f"LoadingScreen_{name}")
    print(name, ids[name], flush=True)
with open(os.path.join(OUT, "uploaded.json"), "w") as f:
    json.dump(ids, f, indent=2)
