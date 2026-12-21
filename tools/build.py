#!/usr/bin/env python3
"""Bouwt de app uit src/app.html.

- index.html            algemene versie (geen voorinstellingen)
- <preset>/index.html   versie per klant, uit presets/<preset>/preset.json
                        (+ logo.jpg en icon-*.png in die map)

jsPDF, JSZip, qrcode-generator en de lettertypen worden ingebakken, zodat elke versie
één zelfstandig bestand is dat ook offline werkt.
"""
import base64, json, pathlib, shutil

root = pathlib.Path(__file__).resolve().parent.parent
src = (root / "src/app.html").read_text(encoding="utf-8")
b64 = lambda p: base64.b64encode(pathlib.Path(p).read_bytes()).decode()
safe_js = lambda p: (root / p).read_text(encoding="utf-8").replace("</script", "<\\/script")

LATIN = "U+0000-00FF,U+0131,U+0152-0153,U+02BB-02BC,U+02C6,U+02DA,U+02DC,U+0304,U+0308,U+0329,U+2000-206F,U+20AC,U+2122,U+2191,U+2193,U+2212,U+2215,U+FEFF,U+FFFD"
LATIN_EXT = "U+0100-02BA,U+02BD-02C5,U+02C7-02CC,U+02CE-02D7,U+02DD-02FF,U+0304,U+0308,U+0329,U+1D00-1DBF,U+1E00-1E9F,U+1EF2-1EFF,U+2020,U+20A0-20AB,U+20AD-20C0,U+2113,U+2C60-2C7F,U+A720-A7FF"
fonts_css = ""
for fam, prefix, weights in (("Barlow", "barlow", (400, 500, 600)), ("Barlow Semi Condensed", "barlow-semi-condensed", (600,))):
    for w in weights:
        for sub, rng in (("latin", LATIN), ("latin-ext", LATIN_EXT)):
            data = b64(root / f"vendor/fonts/{prefix}-{sub}-{w}-normal.woff2")
            fonts_css += f"@font-face{{font-family:'{fam}';font-style:normal;font-weight:{w};font-display:swap;src:url(data:font/woff2;base64,{data}) format('woff2');unicode-range:{rng}}}\n"

_cfg = json.loads((root / "supabase/config.json").read_text(encoding="utf-8"))
src = src.replace("/*VIES*/null", json.dumps({"url": _cfg["url"] + "/functions/v1/vies", "key": _cfg["key"]}), 1)
base = (src.replace("/*FONTS_CSS*/", fonts_css, 1).replace("/*JSPDF*/", safe_js("vendor/jspdf.umd.min.js"), 1)
           .replace("/*JSZIP*/", safe_js("vendor/jszip.min.js"), 1)
           .replace("/*QRGEN*/", safe_js("vendor/qrcode.js"), 1)
           .replace("/*I18N*/", safe_js("src/nl.js"), 1)
           .replace("/*I18N_EN*/", safe_js("src/en.js"), 1)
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


# Algemene versie = cloudversie met inloggen (Supabase)
cloud_cfg = json.loads((root / "supabase/config.json").read_text(encoding="utf-8"))
cloud_html = (base.replace("/*PRESET*/null", "null", 1)
                  .replace("/*CLOUD*/null", json.dumps(cloud_cfg), 1)
                  .replace("/*SUPABASE*/", safe_js("vendor/supabase.umd.js"), 1))
cloud_html = cloud_html.replace('<link rel="icon" href="icon-192.png">', '<link rel="icon" href="favicon-32.png" sizes="32x32"><link rel="icon" href="icon-192.png" sizes="192x192">', 1).replace("<title>Fatura", "<title>Many Tools", 1)
(root / "index.html").write_text(cloud_html, encoding="utf-8")
(root / "manifest.webmanifest").write_text(manifest("Many Tools", "#0F1B2D"), encoding="utf-8")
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
                .replace("/*SUPABASE*/", "", 1)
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
