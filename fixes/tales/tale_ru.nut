// mode: menu
// mods: mod_fixes@dev mod_msu stdlib@dev
// langs: ru

test("ru: sickness tells the days left", function (t) {
    t.eq([::Rosetta.translate("Болезнь (1-3 days)"), ::Rosetta.translate("Болезнь (1 day)"),
          ::Rosetta.translate("Болезнь (5 days)")],
        ["Болезнь (1-3 дня)", "Болезнь (1 день)", "Болезнь (5 дней)"]);
});
