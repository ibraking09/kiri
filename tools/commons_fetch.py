"""Fetch Commons files listed in a titles file (one per line).
Usage: commons_fetch.py titles.txt outdir [width]   width=0 → original files.
Resumable: existing files are skipped. Writes outdir/meta.json (licence, artist, source page).
"""
import json, sys, time, urllib.request, urllib.parse, pathlib
UA = "kiri-desktop-research/0.1 (personal wallpaper curation script)"
titles = [t.strip() for t in open(sys.argv[1]) if t.strip()]
out = pathlib.Path(sys.argv[2]); out.mkdir(exist_ok=True)
width = int(sys.argv[3]) if len(sys.argv) > 3 else 800
def get(url):
    req = urllib.request.Request(url, headers={"User-Agent": UA})
    for attempt in range(7):
        try:
            with urllib.request.urlopen(req, timeout=120) as r: return r.read()
        except Exception as e:
            print("retry", attempt, e, file=sys.stderr); time.sleep(10 * (attempt + 1))
    raise SystemExit("failed: " + url)
q = urllib.parse.urlencode({"action": "query", "format": "json", "titles": "|".join(titles), "prop": "imageinfo",
    "iiprop": "url|size|extmetadata", "iiurlwidth": width, "iiextmetadatafilter": "LicenseShortName|Artist|ObjectName|DateTimeOriginal|Credit"})
data = json.loads(get("https://commons.wikimedia.org/w/api.php?" + q))
pages = {p["title"]: p for p in data["query"]["pages"].values()}
norm = {n["from"]: n["to"] for n in data["query"].get("normalized", [])}
meta = []
for i, t in enumerate(titles, 1):
    p = pages.get(norm.get(t, t))
    if not p or "imageinfo" not in p: print("missing", t, file=sys.stderr); continue
    ii = p["imageinfo"][0]
    url = ii["thumburl"] if width else ii["url"]
    ext = url.split("?")[0].rsplit(".", 1)[-1].lower()
    dest = out / f"{i:02d}.{ext}"
    if not dest.exists():
        dest.write_bytes(get(url)); time.sleep(4.0)
    m = {k: v.get("value") for k, v in ii.get("extmetadata", {}).items()}
    meta.append({"n": i, "title": p["title"], "page": ii.get("descriptionurl"), "w": ii["width"], "h": ii["height"], **m})
    print(dest.name, ii["width"], "x", ii["height"], m.get("LicenseShortName"), file=sys.stderr)
json.dump(meta, open(out / "meta.json", "w"), indent=1, ensure_ascii=False)
