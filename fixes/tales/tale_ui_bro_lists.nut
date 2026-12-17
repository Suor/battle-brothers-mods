// mode: campaign
// matrix: vanilla, reforged, legends, breditor
// mods: mod_fixes@dev stdlib@dev
//       reforged: mod_reforged==0.9.3
//       legends: mod_legends
//       breditor: mod_reforged==0.9.3 mod_hooks mod_breditor[vanilla]
// needs: ui worldgen

// Keeps the tooltip query and the data the page gets next in window.fxTip
local function catchTip(t) {
    t.js(@"(function () {
        window.fxTip = undefined; window.fxTipQuery = undefined;
        var tm = Screens.TooltipScreen.mTooltipModule;
        if (!tm.fxQuery) tm.fxQuery = tm.notifyBackendQueryTooltipData;
        tm.notifyBackendQueryTooltipData = function (_data, _callback) {
            window.fxTipQuery = _data;
            return tm.fxQuery.call(this, _data, function (_ret) { window.fxTip = _ret; _callback(_ret); });
        };
    })(), true");
}

local function injure(t) {
    t.roster()[0].getSkills().add(::new("scripts/skills/injury/cut_arm_injury"));
}

local function enterTown(t, building) {
    local town = ::Tales.townWith(building);
    if (town == null) throw "no town with " + building;
    ::World.State.enterLocation(town);
    t.state.town <- town;
    return t.until(@(t) ::World.State.getTownScreen().isVisible() && !::World.State.getTownScreen().isAnimating(), 120,
        "the town screen is shown");
}

local function openBuilding(building) {
    return function (t) {
        t.state.town.getBuilding(building).onClicked(::World.State.getTownScreen());
    }
}

local function openCamp(t) {
    ::World.State.showCampScreen();
    return t.until(@(t) ::World.State.getCampScreen().isVisible() && !::World.State.getCampScreen().isAnimating(), 120,
        "the camp screen is shown");
}

local function openCampBuilding(id) {
    return function (t) {
        ::World.Camp.getBuildingByID(::Legends.Camp.CampBuildings[id]).onClicked(::World.State.getCampScreen());
    }
}

// Shift+X, as Breditor binds it
local function pressBreditorKey(t) {
    ::World.State.helper_handleContextualKeyInput({
        getState = @() 0, getKey = @() 34, getModifier = @() 1
    });
}

// Each place: the page module listing bros, then the steps opening it, each may return a wait
local places = {
    temple = ["Screens.WorldTownScreen.mTempleDialogModule", [injure, @(t) enterTown(t, "building.temple"),
        openBuilding("building.temple")]]
    training = ["Screens.WorldTownScreen.mTrainingDialogModule", [@(t) enterTown(t, "building.training_hall"),
        openBuilding("building.training_hall")]]
}
if (!::Tales.factor("legends"))
    places.barber <- ["Screens.WorldTownScreen.mBarberDialogModule", [@(t) enterTown(t, "building.barber"),
        openBuilding("building.barber")]];
else {
    places.camp_barber <- ["Screens.CampScreen.mBarberDialogModule", [openCamp, openCampBuilding("Barber")]];
    places.camp_healer <- ["Screens.CampScreen.mHealerDialogModule", [injure, openCamp, openCampBuilding("Healer")]];
    places.camp_painter <- ["Screens.CampScreen.mPainterDialogModule", [openCamp, openCampBuilding("Painter")]];
}
if (::Tales.factor("breditor"))
    places.breditor <- ["Screens.WorldBreditorScreen", [pressBreditorKey]];

local function placeTest(place, module, steps) {
    test("a bro listed in " + place + " shows his tooltip", function (t) {
        // Legends' campaign start leaves its legendary locations event on the menu stack a moment
        yield t.until(@() !::World.State.getMenuStack().hasBacksteps(), 300, "the world map idle");
        foreach (step in steps) {
            local wait = step(t);
            if (wait != null) yield wait;
        }
        yield t.untilJs(module + ".isVisible() && $('.list-entry:visible .name').length > 0");

        local name = t.js("$('.list-entry:visible .name').first().text()");
        foreach (sel in [".list-entry:visible .column.is-left", ".list-entry:visible .name"]) {
            catchTip(t);
            t.hover(sel);
            yield t.untilJs("window.fxTip !== undefined", 120);
            t.probe(sel, t.js("fxTipQuery"));
            local tip = t.js("fxTip");
            t.eq(tip == null ? null : tip[0], {id = 1, type = "title", text = name}, sel);
            t.unhover(sel);
        }
        t.hover(".list-entry:visible .name");
        yield t.untilJs("$('.ui-control-tooltip-module:visible').css('opacity') > 0.95");
        t.shot(place);
    });
}
foreach (place, spec in places) placeTest(place, spec[0], spec[1]);
