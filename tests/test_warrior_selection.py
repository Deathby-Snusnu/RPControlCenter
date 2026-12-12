"""KriegerRP is optionally configurable without imposing a hard dependency."""
from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parents[1]

class WarriorIntegrationTests(unittest.TestCase):
    def test_krieger_in_addon_picker(self):
        code = (ROOT / "RPControlCenter.lua").read_text(encoding="utf-8")
        toc = (ROOT / "RPControlCenter.toc").read_text(encoding="utf-8")
        self.assertIn('"KriegerRP"', code.split('local names = {',1)[1].split('}',1)[0])
        self.assertIn('ipairs(names)', code)
        self.assertIn('"KriegerRP"', code)
        self.assertIn('MagierRP, KriegerRP', toc)
        self.assertIn('Volkstypische Fähigkeits- und Zaubertexte', code)
        self.assertIn('local mage = present and selected~="RPChatMod" and type(d.racialTextChance)=="number"', code)

    def test_disabling_krieger_output_resets_ambient_timer(self):
        code = (ROOT / "RPControlCenter.lua").read_text(encoding="utf-8")
        self.assertIn('KriegerRP=true', code.split('local resetOnMute = {',1)[1].split('}',1)[0])
        self.assertIn('resetOnMute[selected] and key == "textChance" and tonumber(value) == 0', code)
        self.assertIn("addon.ResetAmbientTimer()", (ROOT / "RPControlCenter.lua").read_text(encoding="utf-8"))

if __name__ == "__main__":
    unittest.main()
