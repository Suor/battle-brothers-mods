// mode: campaign seed=bbtest-battle fresh=1
// matrix: std, nostd
// mods: mod_fixes@dev mod_hooks mod_msu
//       std: stdlib@dev

local neg = @(_v) ::Const.UI.getColorized(_v + "", ::Const.UI.Color.NegativeValue);

test("the Ammunition tooltip tells how much ammo is short", function (t) {
    local bro = t.roster()[0];
    local quiver = ::new("scripts/items/ammo/quiver_of_arrows");
    local old = bro.getItems().getItemAtSlot(::Const.ItemSlot.Ammo);
    if (old != null) bro.getItems().unequip(old);
    bro.getItems().equip(quiver);
    foreach (b in t.roster())
        foreach (item in b.getItems().getAllItems())
            if (::isKindOf(item, "ammo") || ::isKindOf(item, "weapon")) item.setAmmo(item.getAmmoMax());
    quiver.setAmmo(2);
    local short = (quiver.getAmmoMax() - 2) * quiver.getAmmoCost();
    local tip = ::new("scripts/ui/screens/tooltip/tooltip_events").general_queryUIElementTooltipData(null, "assets.Ammo", null);
    local text = tip.top().text;
    t.eq(text.slice(text.find("\n\n")), "\n\nShort of " + neg(short) + " ammo to refill.", "the added line");
});

test("Nimble's tooltip shows the armor's total fatigue", function (t) {
    local bro = t.roster()[0];
    local perk = ::new("scripts/skills/perks/perk_nimble");
    bro.getSkills().add(perk);
    local items = bro.getItems(), fat = 0;
    foreach (slot in [::Const.ItemSlot.Body, ::Const.ItemSlot.Head]) {
        local it = items.getItemAtSlot(slot);
        if (it != null) fat += it.getStaminaModifier();
    }
    local lines = perk.getTooltip().filter(@(_, e) e.id == 108).map(@(e) e.text);
    t.eq(lines, fat == 0 ? [] : ["Total fatigue of armor weared is " + neg(::Math.abs(fat))], "the line");
    t.ok(fat != 0, "the bro wears armor with fatigue");
});

test("the roster tooltip tells when sickness passes, as for an injury", function (t) {
    local bro = t.roster()[0];
    bro.getSkills().add(::new("scripts/skills/injury/sickness_injury"));
    local lines = bro.getRosterTooltip().filter(@(_, l) l.id == 90).map(@(l) l.text);
    t.eq(lines, ["Sick (1-3 days)"]);
});

test("a hook pull completes without a script error", function (t) {
    ::Tales.toughen();
    local bro = t.roster()[0];
    ::Tales.equip(bro, ::new("scripts/items/weapons/billhook"));
    local id = t.state.id <- bro.getID(), out = t.state.out <- {};
    yield t.battle({entities = ::Tales.thugs(1), player = ::Tales.scripted([function (t) {
        local bro = ::Tactical.getEntityByID(t.state.id), tile = bro.getTile(), out = t.state.out;
        for (local d = 0; d < 6 && !("target" in out); d++) {
            if (!tile.hasNextTile(d)) continue;
            local mid = tile.getNextTile(d);
            if (!mid.IsEmpty || !mid.hasNextTile(d) || !mid.getNextTile(d).IsEmpty) continue;
            local far = mid.getNextTile(d);
            out.target <- ::Tales.spawn("scripts/entity/tactical/enemies/bandit_thug", far, ::Tales.hostiles()[0].getFaction());
            out.mid <- mid.ID;
            t.rolls([1], {range = [1, 100]});
            out.success <- bro.getSkills().getSkillByID("actives.hook").onUse(bro, far);
        }
    }, ::Tales.wait(60), function (t) {
        local out = t.state.out;
        out.pulledTo <- out.target.getTile().ID;
        delete out.target;
    }], @(t) ::Tactical.getEntityByID(t.state.id))});
    t.eq([out.success, out.pulledTo], [true, out.mid], "[hit, pulled next to the hooker]");
});
