local function countHerbs(q) {
    q.onNewDay = @(__original) function () {
        local ff = ::FunFacts.s2ff(this), assets = ::World.Assets.get();
        local addMedicine = assets.addMedicine;
        assets.addMedicine = function (_amount) {
            addMedicine(_amount);
            if (_amount < 0) ff.onUseHerbs(-_amount);
        }

        __original();

        assets.addMedicine = addMedicine;
    }
}
::FunFacts.mh.hook("scripts/skills/injury/injury", countHerbs);
// Pandora's Hobby heals these
::FunFacts.mh.hook("scripts/skills/injury_permanent/permanent_injury", countHerbs);
