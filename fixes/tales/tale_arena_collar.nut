// mode: campaign seed=bbtest-battle fresh=1
// needs: worldgen saves
// matrix: vanilla, reforged, hardened, legends
// mods: mod_fixes@dev mod_msu stdlib@dev
//       vanilla,reforged,hardened: mod_hooks
//       reforged: mod_reforged
//       hardened: mod_hardened
//       legends: mod_legends

// An arena collar put on over a dog: once the collar is off, taken off or gone with the contract, that dog goes back
// on, not another of its kind earlier in the stash. Legends keeps the collar in a bag, the fix stays out there.

local Collar = "accessory.arena_collar";

local function dog(_name) {
    local item = ::new("scripts/items/accessory/wardog_item");
    item.getFlags().set("tale_dog", _name);
    return item;
}
local function accessory(_bro) {
    local item = _bro.getItems().getItemAtSlot(::Const.ItemSlot.Accessory);
    if (item == null) return null;
    return item.getID() == Collar ? "collar" : item.getFlags().get("tale_dog");
}
local function stashed(_id) {
    local out = [];
    foreach (item in ::World.Assets.getStash().getItems())
        if (item != null && (_id == null || item.getID() == _id)) out.push(item);
    return out;
}
local function stashDogs() {
    local out = [];
    foreach (item in stashed("accessory.wardog")) out.push(item.getFlags().get("tale_dog"));
    out.sort();
    return out;
}
local function arenaTown() {
    foreach (s in ::World.EntityManager.getSettlements())
        if (s.isEnterable() && s.hasBuilding("building.arena") && !s.hasSituation("situation.arena_tournament")) return s;
    return null;
}
local function eventShown() {
    local s = ::World.State.getEventScreen();
    return s.isVisible() && !s.isAnimating();
}
// True once left: the terms' screen on top hides for a while first
local function leaveTown() {
    local event = ::World.State.getEventScreen(), screen = ::World.State.getTownScreen();
    if (event.isVisible() || event.isAnimating() || screen.isAnimating()) return false;
    if (!screen.isVisible()) return true;
    screen.onModuleClosed();
    return false;
}

local function define(_end, _reload) {
    local name = "arena collar " + (_end == "removed" ? "taken off" : "gone after the fight") + (_reload ? ", a load between" : "");
    test(name, function (t) {
        // Legends' own event of the start, the UI may still show it: the town won't open under it
        yield t.until(@() !::World.State.getEventScreen().isVisible() && !::World.State.getEventScreen().isAnimating(),
            600, "no event shown");
        ::Tales.Autoplay = false;
        while (!::World.getTime().IsDaytime) yield t.days(0.1, {quiet = true});
        local town = arenaTown(), townID = town.getID();
        local bro = t.roster()[0], broName = bro.getName();
        ::Tales.equip(bro, dog("own"));
        ::World.Assets.getStash().add(dog("other"));

        ::Tales.visit(town, "building.arena");
        yield t.until(eventShown, 600, "the arena's offer");
        ::World.State.getEventScreen().onButtonPressed(0);  // Task: to the terms
        ::World.State.getEventScreen().onButtonPressed(0);  // Overview: I accept
        t.eq(stashed(Collar).len(), 3, "collars given");

        local cs = ::World.State.m.CharacterScreen;
        cs.onEquipInventoryItem([bro.getID(), stashed(Collar)[0].getInstanceID(), null, null]);
        t.eq([accessory(bro), stashDogs()], ["collar", ["other", "own"]], "[accessory, dogs in the stash] collared");
        yield t.until(leaveTown, 600, "the town left");

        if (_reload) {
            t.save("arena_collar");
            yield t.load("arena_collar");
            bro = ::Tales.byName(broName);
            town = ::World.getEntityByID(townID);
        }

        if (_end == "removed") {
            ::World.State.m.CharacterScreen.onDropPaperdollItem([bro.getID(),
                bro.getItems().getItemAtSlot(::Const.ItemSlot.Accessory).getInstanceID(), null]);
        } else {
            ::Tales.toughen([bro]);
            local restore = ::Tales.tolerateRfAI();
            ::Tales.visit(town, "building.arena");
            yield t.until(eventShown, 600, "the arena's start");
            ::World.State.getEventScreen().onButtonPressed(0);  // Start: into the pit
            yield t.until(::Tales.inBattle, 1200, "the arena fight");
            yield t.until(@() ::Tactical.TurnSequenceBar.getActiveEntity() != null, 1200, "a turn on");
            ::Tales.killAll(bro);
            yield t.until(@() ::Tales.inWorld() && !::LoadingScreen.isVisible(), 3000, "back from the arena");
            restore();
            yield t.until(eventShown, 1200, "the arena's success");
            ::World.State.getEventScreen().onButtonPressed(0);
            yield t.frames(10);
            t.eq(::World.Contracts.getActiveContract(), null, "the contract is over");
            yield t.until(leaveTown, 600, "the town left again");
        }

        local legends = ::Tales.factor("legends");
        t.eq([accessory(bro), stashDogs(), stashed(Collar).len()],
            [legends ? null : "own", legends ? ["other", "own"] : ["other"], _end == "removed" ? 3 : 0],
            "[accessory, dogs in the stash, collars in the stash]");
        ::Tales.Autoplay = true;
    });
}

define("removed", false);
define("removed", true);
define("arena", false);
define("arena", true);
