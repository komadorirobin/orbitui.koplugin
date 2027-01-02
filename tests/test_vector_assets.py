import hashlib
import importlib.util
import json
from pathlib import Path
import unittest
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
BASE = ROOT / "assets/vector-icons"
spec = importlib.util.spec_from_file_location("vector_build", ROOT / "scripts/build-vector-icons.py")
builder = importlib.util.module_from_spec(spec)
spec.loader.exec_module(builder)


class VectorAssetsTest(unittest.TestCase):
    def test_pinned_inventory_and_checksums(self):
        manifest = json.loads((BASE / "generated.json").read_text())
        selection = json.loads((BASE / "selection.json").read_text())
        expected = set()
        inputs = set()
        for pack, source, style in builder.PACKS:
            config = selection[source]
            self.assertEqual(manifest["sources"][source]["commit"], config["commit"])
            self.assertRegex(config["commit"], r"^[0-9a-f]{40}$")
            names = []
            for group, icons in config["groups"].items():
                self.assertIn(group, ("Reading", "Navigation", "System", "Tools"))
                for path, _ in icons:
                    name = builder.re.sub(r"[^a-z0-9]+", "-", path.split("/")[-1].lower()).strip("-")
                    names.append(name)
                    upstream = f"icons/SVG/{style}/{path}.svg" if style else f"icons/outline/{path}.svg"
                    key = f"{source}:{upstream}"
                    inputs.add(key)
                    self.assertRegex(manifest["inputs"][key]["git_blob"], r"^[0-9a-f]{40}$")
                    self.assertRegex(manifest["inputs"][key]["sha256"], r"^[0-9a-f]{64}$")
            if source == "solar":
                names.insert(0, "manga")
            self.assertEqual(len(names), len(set(names)))
            self.assertEqual({p.stem for p in (BASE / pack).glob("*.svg")}, set(names))
            expected.update(f"assets/vector-icons/{pack}/{name}.svg" for name in names)
            expected.add(f"core/orbitui_{pack.replace('-', '_')}_catalogue.lua")
        for path in (BASE / "custom").glob("*.svg"):
            key = str(path.relative_to(ROOT))
            inputs.add(key)
            self.assertEqual(manifest["inputs"][key]["sha256"], builder.sha(path.read_bytes()))
        self.assertEqual(set(manifest["inputs"]), inputs)
        expected.add("assets/vector-icons/TABLER-LICENSE.txt")
        self.assertEqual(set(manifest["outputs"]), expected)
        for path, digest in manifest["outputs"].items():
            self.assertEqual(hashlib.sha256((ROOT / path).read_bytes()).hexdigest(), digest, path)
        self.assertLess(sum((ROOT / p).stat().st_size for p in expected), 1_000_000)

    def test_licenses_and_modification_attribution(self):
        self.assertIn("Attribution 4.0 International", (BASE / "SOLAR-LICENSE.txt").read_text())
        self.assertIn("MIT License", (BASE / "TABLER-LICENSE.txt").read_text())
        notice = (BASE / "NOTICE.txt").read_text()
        for text in ("480 Design", "Pawel Kuna", "CC BY 4.0", "rescaled/repositioned", "OrbitUI"):
            self.assertIn(text, notice)

    def test_svg_subset_and_native_styles(self):
        for path in BASE.rglob("*.svg"):
            data = path.read_bytes()
            builder.normalized_svg(data)
            self.assertNotIn(b"currentColor", data)
            self.assertNotIn(b"<text", data)
            if path.parent.name == "solar-outline":
                self.assertNotIn(b"opacity=", data, path)
            if path.parent.name == "tabler":
                self.assertEqual(ET.fromstring(data).get("stroke-width"), "2")
        mono = (BASE / "solar-outline/manga.svg").read_bytes()
        duo = (BASE / "solar-duotone/manga.svg").read_bytes()
        self.assertEqual(duo.replace(b' opacity="0.5"', b""), mono)
        self.assertEqual(mono, builder.normalized_svg((BASE / "custom/manga-outline.svg").read_bytes()))
        self.assertEqual(duo, builder.normalized_svg((BASE / "custom/manga-duotone.svg").read_bytes()))

    def test_bookorbit_dock_icons_share_a_transparent_outline(self):
        shapes = []
        # Exact outline assets by alxhslm, pinned in assets/vector-icons/NOTICE.txt.
        for variant, color, digest in (
            ("mono", "#000000", "7a83cf20fbdc7da176efd7762019ec3fda5c11650b672e3c895b2d69952e3c0a"),
            ("color", "#6c68d8", "b7e616069dfb7f1bdea1de2bc8d1da871dd72f49e25fac1193bb7a693aed6104"),
        ):
            path = ROOT / "assets/integrations" / f"bookorbit-{variant}.svg"
            self.assertEqual(hashlib.sha256(path.read_bytes()).hexdigest(), digest)
            svg = ET.parse(path).getroot()
            self.assertEqual((svg.get("width"), svg.get("height")), ("48", "48"))
            self.assertEqual(svg.get("viewBox"), "0 0 48 48")
            group, = svg
            self.assertEqual(group.tag, f"{{{builder.NS}}}g")
            self.assertEqual(group.get("transform"), "scale(2)")
            self.assertEqual(group.get("fill"), "none")
            self.assertEqual(group.get("stroke"), color)
            self.assertEqual(group.get("stroke-width"), "0.75")
            self.assertEqual([node.tag.rsplit("}", 1)[-1] for node in group],
                             ["path", "path", "circle"])
            for node in group:
                self.assertNotIn("fill", node.attrib)
                self.assertNotIn("stroke", node.attrib)
            shapes.append([node.attrib for node in group])
        self.assertEqual(*shapes)

    def test_bookorbit_notice_preserves_upstream_text_and_provenance(self):
        notice = (BASE / "NOTICE.txt").read_bytes()
        terms = (ROOT / "assets/integrations/ADDITIONAL_TERMS.md").read_bytes()
        self.assertIn(terms, notice)
        self.assertIn(b"4aa9f9942ceabd41be7b78e0453659e89d7e7873", notice)
        self.assertIn(b"f58823650d252364ce94749ed85fca429fb01262", notice)
        self.assertIn(b"2027-01-02", notice)
        self.assertIn(b"This is a modified version of BookOrbit and is not an official BookOrbit release.", notice)
        self.assertEqual(builder.sha(terms), "2fa766f96ed569f2a0633dd5684aecd311707f80e8ac6cc68b79271678c48e36")
        self.assertIn(b"BookOrbit Attribution and Legal Notice", notice)
        self.assertIn(b"Powered by BookOrbit", notice)

    def test_svg_sanitizer_rejects_nonlocal_content(self):
        for child in ('<image href="https://example.com"/>', '<text>font dependency</text>',
                      '<script>alert(1)</script>', '<path fill="url(https://example.com)"/>',
                      '<path onload="alert(1)"/>'):
            with self.assertRaises(ValueError):
                builder.normalized_svg((f'<svg xmlns="{builder.NS}" viewBox="0 0 24 24">'
                                        + child + '</svg>').encode())


if __name__ == "__main__":
    unittest.main()
