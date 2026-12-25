// mode: campaign
// needs: worldgen
// mods: mod_turn_it_in@../../../3rdparty/turn_it_in mod_cpack@../../../cpack mod_reforged
//       mod_hackflows_translations@dev mod_rosetta@dev mod_hooks
// langs: ru

// Content Pack translates "Return to <town>" of any contract, "any town of" would stay English

test("the way back to any town of a house is in Russian", function (t) {
    local house = ::World.FactionManager.getFactionsOfType(::Const.FactionType.NobleHouse)[0];
    local objective = "Return to any town of " + house.getName();
    t.eq([::Rosetta._(objective), ::Rosetta._(objective + " to get paid")],
         ["Вернуться в любое поселение дома " + house.getName(),
          "Вернуться в любое поселение дома " + house.getName() + ", дабы получить награду"]);
});

test("the way back to a single town is still in Russian", function (t) {
    t.eq(::Rosetta._("Return to Вайльбург"), "Вернуться в Вайльбург");
});
