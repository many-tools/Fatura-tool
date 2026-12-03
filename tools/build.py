#!/usr/bin/env python3
"""Bouwt de app uit src/app.html.

- index.html            algemene versie (geen voorinstellingen)
- <preset>/index.html   versie per klant, uit presets/<preset>/preset.json
                        (+ logo.jpg en icon-*.png in die map)

jsPDF, JSZip en de lettertypen worden ingebakken, zodat elke versie
één zelfstandig bestand is dat ook offline werkt.
"""
import base64, json, pathlib, shutil

root = pathlib.Path(__file__).resolve().parent.parent
src = (root / "src/app.html").read_text(encoding="utf-8")
b64 = lambda p: base64.b64encode(pathlib.Path(p).read_bytes()).decode()
safe_js = lambda p: (root / p).read_text(encoding="utf-8").replace("</script", "<\\/script")

base = (src.replace("/*JSPDF*/", safe_js("vendor/jspdf.umd.min.js"), 1)
           .replace("/*JSZIP*/", safe_js("vendor/jszip.min.js"), 1)
           .replace("/*I18N*/", safe_js("src/nl.js"), 1)
           .replace("/*FONT_REG*/", b64(root / "vendor/DejaVuSans-sub.ttf"), 1)
           .replace("/*FONT_BOLD*/", b64(root / "vendor/DejaVuSans-Bold-sub.ttf"), 1))


def manifest(name, color):
    return json.dumps({
        "name": name, "short_name": name, "lang": "tr", "start_url": "./", "scope": "./",
        "display": "standalone", "background_color": "#f3f5f8", "theme_color": color,
        "icons": [
            {"src": "icon-192.png", "sizes": "192x192", "type": "image/png"},
            {"src": "icon-512.png", "sizes": "512x512", "type": "image/png", "purpose": "any maskable"},
        ],
    }, indent=2, ensure_ascii=False)


# Algemene versie
(root / "index.html").write_text(base.replace("/*PRESET*/null", "null", 1), encoding="utf-8")
(root / "manifest.webmanifest").write_text(manifest("Fatura", "#1f3a5f"), encoding="utf-8")
print("index.html", (root / "index.html").stat().st_size // 1024, "KB")

# Versies per klant
for pj in sorted((root / "presets").glob("*/preset.json")):
    pdir = pj.parent
    preset = json.loads(pj.read_text(encoding="utf-8"))
    logo = pdir / "logo.jpg"
    if logo.exists():
        preset["settings"]["logo"] = "data:image/jpeg;base64," + b64(logo)
    color = preset["settings"].get("color", "#1f3a5f")
    name = preset.get("appName", "Fatura")
    html = (base.replace("/*PRESET*/null", json.dumps(preset, ensure_ascii=False).replace("</", "<\\/"), 1)
                .replace('content="#1f3a5f"', f'content="{color}"', 1)
                .replace('<meta name="apple-mobile-web-app-title" content="Fatura">',
                         f'<meta name="apple-mobile-web-app-title" content="{name}">', 1)
                .replace("<title>Fatura</title>", f"<title>{name}</title>", 1))
    out = root / preset["id"]
    out.mkdir(exist_ok=True)
    (out / "index.html").write_text(html, encoding="utf-8")
    (out / "manifest.webmanifest").write_text(manifest(name, color), encoding="utf-8")
    for size in (180, 192, 512):
        icon = pdir / f"icon-{size}.png"
        shutil.copy(icon if icon.exists() else root / f"icon-{size}.png", out / f"icon-{size}.png")
    print(f"{preset['id']}/index.html", (out / "index.html").stat().st_size // 1024, "KB")
