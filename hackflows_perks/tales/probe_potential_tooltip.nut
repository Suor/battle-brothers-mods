// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_hackflows_perks@dev mod_hooks mod_msu stdlib@dev
// include: lib/vanilla.nut
// needs: ui

// Vanilla Potential's tooltip in the perk tree, a shot per stage, failed ones too

test("Potential tooltips", function (t) {
    local states = [[0, false], [0, true], [1, false], [1, true], [2, false], [2, true], [3, false]];
    local bros = [];
    foreach (s in states) {
        local bro = ::Tales.hire("beggar_background");
        local potential = ::HPV.pickPotential(bro);
        potential.m.Stage = s[0];
        potential.m.Failed = s[1];
        potential.setup();
        if (s[0] == 2) { bro.getFlags().set("hackflows.potential_cured", "Clumsy"); bro.getFlags().set("hackflows.potential_cured_injury", false); }
        if (s[0] == 3) { bro.getFlags().set("hackflows.potential_cured", "Brain Damage"); bro.getFlags().set("hackflows.potential_cured_injury", true); }
        bros.push(bro);
    }

    ::World.State.showCharacterScreen();
    yield t.until(@(t) !::World.State.m.CharacterScreen.isAnimating(), 300, "the screen faded in");
    t.js("Screens.WorldCharacterScreen.mRightPanelModule.mHeaderModule.mSwitchToPerksButton.trigger('mousedown').trigger('mouseup').trigger('click'), true");
    yield t.frames(30);

    foreach (i, bro in bros) {
        local id = ::HPV.potentialID(bro);
        t.js("$('#hp-potential').trigger('mouseleave').removeAttr('id'); $('.tooltip-module').addClass('display-none').removeClass('display-block')");
        t.js("Screens.WorldCharacterScreen.mDataSource.selectedBrotherById(" + bro.getID() + "), true");
        yield t.frames(30);
        local rect = t.js("(function () { var m = Screens.WorldCharacterScreen.mRightPanelModule.mPerksModule;"
            + " var p = [].concat.apply([], m.mPerkTree).filter(function (p) { return p.ID == '" + id + "' })[0];"
            + " p.Image.attr('id', 'hp-potential'); var r = p.Image[0].getBoundingClientRect();"
            + " return [Math.round(r.left + r.width / 2), Math.round(r.top + r.height / 2)]; })()");
        ::UI.setCursorPosition(rect[0], rect[1]);
        t.hover("#hp-potential");
        yield t.untilJs("$('.tooltip-module').hasClass('display-block') && $('.tooltip-module').css('opacity') > 0.95", 600);
        yield t.frames(10);
        t.shot(::Tales.join("_", [i + 1, id.slice(id.find("potential"))]));
        if (id != "perk.hackflows.potential_2" && id != "perk.hackflows.potential_3") continue;

        // The same Potential among the effects under the portrait
        t.js("$('#hp-potential').trigger('mouseleave').removeAttr('id'); $('.tooltip-module').addClass('display-none').removeClass('display-block')");
        yield t.frames(10);
        local icon = id.slice(id.find("potential")) + ".png";
        local at = t.js("(function () { var e = $(\"img[src$='" + icon + "']\").filter(function () { return $(this).closest('.perks-module').length == 0 }).first();"
            + " e.attr('id', 'hp-potential'); var r = e[0].getBoundingClientRect();"
            + " return [Math.round(r.left + r.width / 2), Math.round(r.top + r.height / 2)]; })()");
        ::UI.setCursorPosition(at[0], at[1]);
        t.hover("#hp-potential");
        yield t.untilJs("$('.tooltip-module').hasClass('display-block') && $('.tooltip-module').css('opacity') > 0.95", 600);
        yield t.frames(10);
        t.shot(::Tales.join("_", [i + 1, id.slice(id.find("potential")), "effect"]));
    }
});
