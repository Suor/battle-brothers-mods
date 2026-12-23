::HPV <- {
    function row0(_bro) {
        local data = ::UIDataHelper.convertEntityToUIData(_bro, null);
        return "customPerkTree" in data ? data.customPerkTree[0].map(@(p) p.ID) : null;
    }
    // The stock first row with Student replaced
    function expectedRow0(_potentialID) {
        return ::Const.Perks.Perks[0].map(@(p) p.ID == "perk.student" ? _potentialID : p.ID);
    }
    function levelTo(_bro, _level) {
        _bro.m.XP = ::Const.LevelXP[_level - 1];
        _bro.updateLevel();
    }
    function potentialID(_bro) {
        local potential = ::HackflowsPerks.getPotential(_bro);
        return potential == null ? null : potential.getID();
    }
    function pickPotential(_bro) {
        _bro.m.PerkPoints = 1;
        _bro.unlockPerk("perk.hackflows.potential_0");
        return ::HackflowsPerks.getPotential(_bro);
    }
    // The level up dialog's lines as [title, item ids]
    function levelUpLines(_bro) {
        return ::UIDataHelper.convertEntityToUIData(_bro, null).levelUpChanges
            .map(@(line) [line.title, line.items.map(@(item) item.id)]);
    }
}
