import base
import mod


def test():
    base.check_compile()
    base.squirrel("test_mod_vap.nut", cwd=mod.DIR / "scripts/!mods_preload")
