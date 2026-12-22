// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_autopilot_new@dev mod_ap_probe mod_challenges@dev mod_druid@dev stdlib@dev
// include: lib/helpers.nut lib/refused_helpers.nut

// Items other mods refuse in item_container.equip(): Challenges' bans, Druid's Beastform.

local Greatsword = "scripts/items/weapons/greatsword", Knife = "scripts/items/weapons/knife";
local function ban() {
    ::Challenges.Mod.ModSettings.getSetting("noTwoHandedSwords").set(true);
}
local function beastform(_bro) {
    _bro.getSkills().add(::new("scripts/skills/perks/perk_druid_beastform"));
}

test("greatswords banned, one next to him, a knife further: he takes the knife", function (t) {
    ban();
    yield ::APR.fights(t, function (_bro) {
        ::APR.inHand(_bro, null);
        ::APR.drop(_bro, Greatsword, 1);
        ::APR.drop(_bro, Knife, 2);
    });
    ::APR.report(t, [[null, []], ["weapon.knife", []]]);
});

test("greatswords banned, one in the bag: it stays there", function (t) {
    ban();
    yield ::APR.fights(t, function (_bro) {
        ::APR.inHand(_bro, Knife);
        ::APT.bag(_bro, Greatsword);
    });
    ::APR.report(t, [["weapon.knife", ["weapon.greatsword"]]]);
});

test("greatswords banned, one in the bag before an axe: he draws the axe", function (t) {
    ban();
    yield ::APR.fights(t, function (_bro) {
        ::APR.inHand(_bro, null);
        ::APT.bag(_bro, Greatsword);
        ::APT.bag(_bro, "scripts/items/weapons/hand_axe");
    });
    ::APR.report(t, [[null, ["weapon.greatsword", "weapon.hand_axe"]],
                     ["weapon.hand_axe", ["weapon.greatsword"]]]);
});

test("a druid in Beastform, javelins in the bag: they stay there", function (t) {
    yield ::APR.fights(t, function (_bro) {
        ::APR.inHand(_bro, null);
        beastform(_bro);
        ::APT.bag(_bro, "scripts/items/weapons/javelin");
    });
    ::APR.report(t, [[null, ["weapon.javelin"]]]);
});

test("a druid in Beastform, a heavy shield in the bag: it stays there", function (t) {
    yield ::APR.fights(t, function (_bro) {
        ::APR.inHand(_bro, Knife);
        beastform(_bro);
        ::APT.bag(_bro, "scripts/items/shields/heater_shield");
    });
    ::APR.report(t, [["weapon.knife", ["shield.heater_shield"]]]);
});
