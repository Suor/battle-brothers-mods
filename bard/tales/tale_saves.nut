// mode: campaign
// stages: old -> dev
// mods: mod_reforged
//       dev: mod_bard@dev

// Trees are filled in at load for bards hired before the mod. Guests of a contract have no
// background, they load too.

stage("old", function () {
    test("a company with a guest to load", function (t) {
        local guest = ::World.getGuestRoster()
            .create("scripts/entity/tactical/humans/militia_guest");
        guest.setName("Guest");
        guest.assignRandomEquipment();
        t.eq(guest.getBackground(), null);
        t.save("guests");
    });
});

stage("dev", function () {
    test("a company with a guest loads", function (t) {
        yield t.load("guests");
        t.eq(::World.getGuestRoster().getAll().map(@(g) g.getNameOnly()), ["Guest"]);
    });
});
