local function countHerbs(o) {
    local onNewDay = ::mods_getMember(o, "onNewDay");
    o.onNewDay <- function () {
        local ff = ::FunFacts.s2ff(this), assets = ::World.Assets.get();
        local addMedicine = assets.addMedicine;
        assets.addMedicine = function (_amount) {
            addMedicine(_amount);
            if (_amount < 0) ff.onUseHerbs(-_amount);
        }

        onNewDay();

        assets.addMedicine = addMedicine;
    }
}
::mods_hookExactClass("skills/injury/injury", countHerbs);
// Pandora's Hobby heals these
::mods_hookExactClass("skills/injury_permanent/permanent_injury", countHerbs);
