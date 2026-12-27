// mode: campaign
// mods: mod_translate_reforged@dev mod_hackflows_translations@dev mod_rosetta@dev stdlib@dev
//       mod_reforged[default]==0.10.0
// langs: ru
// needs: ui

// Screenshots of the translated screens. Run by name, with --lang ru --env app.

local screen = @() ::World.State.m.CharacterScreen;
local town = @() ::World.State.getTownScreen();

local module = "Screens.WorldCharacterScreen.mRightPanelModule.mPerksModule";

test("shots of the world", function (t) {
    ::World.State.showCharacterScreen();
    yield t.until(@() screen().isVisible() && !screen().isAnimating());
    t.js("Screens.WorldCharacterScreen.mRightPanelModule.mHeaderModule.mSwitchToPerksButton"
        + ".trigger('click')");
    yield t.frames(60);
    t.js("$('.perk-image-layer').eq(4).addClass('tale-perk')");
    t.hover(".tale-perk");
    yield t.untilJs("$('.tooltip-module').hasClass('display-block')");
    yield t.frames(60);
    t.shot("1_perk_tooltip");
    t.unhover(".tale-perk");
    t.js(module + ".toggleModule()");
    yield t.frames(60);
    t.shot("2_groups");
    ::World.State.toggleCharacterScreen();
    yield t.until(@() !screen().isVisible() && !screen().isAnimating());
    local place = ::World.EntityManager.getSettlements()[0];
    place.updateRoster(true);
    ::World.State.enterLocation(place);
    yield t.until(@() town().isVisible() && !town().isAnimating());
    town().getHireDialogModule().setRosterID(::World.EntityManager.getSettlements()[0].getID());
    town().showHireDialog();
    yield t.frames(120);
    t.shot("3_hire");
});

test("shot of a battle", function (t) {
    yield t.battle({spawn = "BanditRaiders", resources = 120, player = ::Tales.scripted([
        ::Tales.wait(60),
        function (t) {
            local enemies = ::Tactical.Entities.getAllInstancesAsArray()
                .filter(@(_, unit) !unit.isPlayerControlled()).map(@(unit) unit.getID());
            t.js("$('.entity-image').filter(function () { return [" + ::std.Str.join(",", enemies)
                + "].indexOf($(this).data('entity').id) != -1; }).first().closest('.image-layer')"
                + ".addClass('tale-enemy')");
            t.hover(".tale-enemy");
        },
        ::Tales.wait(600),
        function (t) {
            t.shot("4_enemy");
            t.unhover(".tale-enemy");
            ::Tactical.State.setPause(true);
        },
        ::Tales.wait(30),
        function (t) {
            t.shot("6_pause");
            ::Tactical.State.setPause(false);
        }
    ])});
});

test("shot of the settings", function (t) {
    ::MSU.SettingsScreen.show(::MSU.SettingsFlags.World);
    yield t.untilJs("Screens.ModSettingsScreen.mOrderedPanels.length > 0");
    t.js("(function (s) { var p = s.getPanel('mod_reforged'); s.switchToPanel(p);"
        + "s.switchToFirstPage(p); })(Screens.ModSettingsScreen)");
    yield t.frames(200);
    t.shot("5_settings");
});

test("shot of an item comparison", function (t) {
    ::MSU.getMod("mod_reforged").ModSettings.getSetting("CharacterScreen_CompareEquippedItems")
        .set("Always");
    ::World.Assets.getStash().add(::new("scripts/items/weapons/arming_sword"));
    ::World.State.showCharacterScreen();
    yield t.until(@() screen().isVisible() && !screen().isAnimating());
    yield t.frames(30);
    t.js("$('img[src*=sword]').filter(':visible').parents('.item').addClass('tale-item')");
    t.hover(".tale-item");
    yield t.untilJs("$('.msu-nested-tooltip').length == 2");
    yield t.frames(5);
    t.shot("7_comparison");
});
