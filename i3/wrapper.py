#!/usr/bin/env python3
import json
import subprocess
import sys
import threading

# "Name in the bar": "process name"
APPS = {
    "Steam": "steam",
    "Discord": "discord",
    "OBS": "obs",
}

def is_running(process):
    result = subprocess.run(["pgrep", "-xi", process], stdout=subprocess.DEVNULL)
    return result.returncode == 0

def handle_clicks():
    for line in sys.stdin:
        line = line.strip().lstrip("[,")
        if not line:
            continue
        click = json.loads(line)
        if click.get("name") == "app" and click.get("button") == 3:  # right-click
            process = click["instance"]
            subprocess.Popen([
                "i3-nagbar", "-t", "warning", "-m", f"Close {process}?",
                "-B", "Close", f"pkill -xi {process}; pkill -nx i3-nagbar",
            ], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

i3status = subprocess.Popen(["i3status"], stdout=subprocess.PIPE, text=True)

# Tell i3bar that we want click events
header = json.loads(i3status.stdout.readline())
header["click_events"] = True
print(json.dumps(header), flush=True)
print(i3status.stdout.readline(), end="", flush=True)

threading.Thread(target=handle_clicks, daemon=True).start()

for line in i3status.stdout:
    prefix = "," if line.startswith(",") else ""
    blocks = json.loads(line.lstrip(","))

    apps = [
        {"name": "app", "instance": proc, "full_text": name}
        for name, proc in APPS.items() if is_running(proc)
    ]

    print(prefix + json.dumps(apps + blocks), flush=True)
