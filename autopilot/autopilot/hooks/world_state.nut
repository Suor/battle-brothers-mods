local mod = ::Hooks.getMod("mod_autopilot_new");

// A dead bro left on the roster breaks the save: it counts him but writes no record of him.
// Not isAlive(): the struck down are not alive till the battle's end makes everyone alive, the dead too;
// kill() unhooks the items of the really dead only.
local function dropDead() {
    local roster = ::World.getPlayerRoster();
    foreach (bro in roster.getAll().filter(@(_, b) ::std.Util.isNull(b.getItems().getActor()))) {
        ::logWarning("Autopilot: " + bro.getName() + " is dead, but was still in the roster, removing");
        roster.remove(bro);
    }
}

mod.hook("scripts/states/world_state", function (q) {
    q.onBeforeSerialize = @(__original) function (_out) {
        dropDead();
        __original(_out);
    }
    // Before the game's own handling, which errors on the dead
    q.onCombatFinished = @(__original) function () {
        dropDead();
        __original();
    }
});
