"""Convert an Overpass JSON extract into a local metric road graph.
Usage: python tools/import_osm.py input.json data/roads.json
Source attribution: OpenStreetMap contributors, ODbL 1.0.
"""
import json, math, sys
from pathlib import Path

def convert(raw):
    nodes = {e["id"]: e for e in raw["elements"] if e["type"] == "node"}
    ways = [e for e in raw["elements"] if e["type"] == "way" and e.get("tags", {}).get("highway") in {"residential","primary","secondary","tertiary","unclassified","service","living_street"}]
    used = {n for w in ways for n in w["nodes"] if n in nodes}
    if not used:
        raise ValueError("No usable roads")
    lat = sum(nodes[n]["lat"] for n in used)/len(used)
    lon = sum(nodes[n]["lon"] for n in used)/len(used)
    points = {str(n): [round((nodes[n]["lon"]-lon)*111320*math.cos(math.radians(lat)),2), round((lat-nodes[n]["lat"])*111320,2)] for n in sorted(used)}
    edges = []
    for w in ways:
        tags = w.get("tags", {})
        for a,b in zip(w["nodes"],w["nodes"][1:]):
            if a not in used or b not in used or a == b:
                continue
            if tags.get("oneway") != "-1":
                edges.append([str(a),str(b)])
            if tags.get("oneway") not in {"yes","1","true"}:
                edges.append([str(b),str(a)])
    return {"origin":[lat,lon],"points":points,"edges":edges,"attribution":"© OpenStreetMap contributors, ODbL 1.0"}

if __name__ == "__main__":
    result = convert(json.loads(Path(sys.argv[1]).read_text()))
    target = Path(sys.argv[2])
    target.parent.mkdir(parents=True,exist_ok=True)
    target.write_text(json.dumps(result,ensure_ascii=False))
