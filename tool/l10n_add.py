#!/usr/bin/env python3
"""Add strings to app_en.arb + app_ar.arb safely while several people work at once.
Usage: flock /tmp/askvi-l10n.lock python3 tool/l10n_add.py strings.json
strings.json: {"key": {"en": "...", "ar": "...", "placeholders": {...optional}}}
Existing keys are left as they are (pass "replace": true on an entry to overwrite).
Then runs `flutter gen-l10n`."""
import json, sys, subprocess, collections, os
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
new = json.load(open(sys.argv[1]))
for lang in ("en", "ar"):
    path = os.path.join(ROOT, "lib/l10n", f"app_{lang}.arb")
    data = json.load(open(path), object_pairs_hook=collections.OrderedDict)
    added = 0
    for key, v in new.items():
        if key in data and not v.get("replace"):
            continue
        data[key] = v[lang]
        if lang == "en" and v.get("placeholders"):
            data["@" + key] = {"placeholders": v["placeholders"]}
        added += 1
    json.dump(data, open(path, "w"), ensure_ascii=False, indent=2)
    open(path, "a").write("\n")
    print(lang, "added", added)
subprocess.run(["flutter", "gen-l10n"], cwd=ROOT, check=True)
