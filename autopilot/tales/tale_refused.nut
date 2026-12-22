// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_autopilot_new@dev mod_ap_probe stdlib@dev
// include: lib/helpers.nut lib/refused_helpers.nut

// Items a bro on AI can't take in hand: he leaves them be and loses none.

local Greatsword = "scripts/items/weapons/greatsword", Knife = "scripts/items/weapons/knife";
local function loseHand(_bro) {
    _bro.getSkills().add(::new("scripts/skills/injury_permanent/missing_hand_injury"));
}

test("no left hand, a greatsword next to him, a knife further: he takes the knife", function (t) {
    yield ::APR.fights(t, function (_bro) {
        ::APR.inHand(_bro, null);
        loseHand(_bro);
        ::APR.drop(_bro, Greatsword, 1);
        ::APR.drop(_bro, Knife, 2);
    });
    ::APR.report(t, [[null, []], ["weapon.knife", []]]);
});

test("a greatsword and a knife on one tile, no left hand: he takes the knife", function (t) {
    yield ::APR.fights(t, function (_bro) {
        ::APR.inHand(_bro, null);
        loseHand(_bro);
        ::APR.drop(_bro, [Greatsword, Knife], 1);
    });
    ::APR.report(t, [[null, []], ["weapon.knife", []]]);
});

test("no left hand, a greatsword in the bag: it stays there", function (t) {
    yield ::APR.fights(t, function (_bro) {
        ::APR.inHand(_bro, Knife);
        loseHand(_bro);
        ::APT.bag(_bro, Greatsword);
    });
    ::APR.report(t, [["weapon.knife", ["weapon.greatsword"]]]);
});

test("no left hand, a shield in the bag: it stays there", function (t) {
    yield ::APR.fights(t, function (_bro) {
        ::APR.inHand(_bro, Knife);
        loseHand(_bro);
        ::APT.bag(_bro, "scripts/items/shields/wooden_shield");
    });
    ::APR.report(t, [["weapon.knife", ["shield.wooden_shield"]]]);
});

test("a greatsword refused only when taken: back to the bag, the knife in hand", function (t) {
    yield ::APR.fights(t, function (_bro) {
        ::APR.inHand(_bro, Knife);
        ::APT.bag(_bro, Greatsword);
        local items = _bro.getItems(), equip = items.equip;
        items.equip <- function (_item) {
            if (_item.getID() == "weapon.greatsword"
                && _item.getCurrentSlotType() == ::Const.ItemSlot.None) return false;
            return equip.call(this, _item);
        };
    });
    ::APR.report(t, [["weapon.knife", ["weapon.greatsword"]]]);
});

test("no Pickup Weapon behavior: he doesn't go for a knife", function (t) {
    yield ::APR.fights(t, function (_bro) {
        ::APR.inHand(_bro, null);
        ::APR.drop(_bro, Knife, 2);
        local enable = _bro.enableAIControl;
        _bro.enableAIControl <- function () {
            enable();
            this.getAIAgent().removeBehavior(::Const.AI.Behavior.ID.PickupWeapon);
        };
    });
    t.eq(::APT.autoBehaviors("Bertel").filter(@(_, b) b.what == "autopilot_seek_weapon"), [],
         "goes for the knife");
    ::APR.report(t, [[null, []]]);
});
