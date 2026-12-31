// A company of the first weeks, made as a player makes one: the origin's three, recruits of the
// towns near by, gear from their markets, for the money of those days. Levels are taken by Vibe's
// cards.
::Start <- {
    // Men, levels of the first three and of the others, crowns come since the last stage: a
    // contract in 2-3 days for 350-550 and loot, less wages. All rough estimates; men, goods and
    // prices are the game's
    Stages = [{day = 3, size = 6, levels = [2, 1], money = 0},
        {day = 10, size = 8, levels = [3, 3], money = 1250},
        {day = 20, size = 10, levels = [5, 4], money = 2000}],
    Reserve = 300, Towns = 3, Log = ""
};
local Slots = ::Const.ItemSlot;
local function held(b, slot) {
    local i = b.getItems().getItemAtSlot(Slots[slot]);
    return i == null || i == -1 ? null : i;
}
local function shoots(b) {
    local w = held(b, "Mainhand");
    return w != null && w.isItemType(::Const.Items.ItemType.RangedWeapon)
        && w.getID().find("net") == null;
}
local function weaponWorth(i) {
    if (i == null) return 10.0;
    // What a hit does on the average, a bit more for reach
    return (i.m.RegularDamage + i.m.RegularDamageMax) / 2.0 * (1 + i.m.ArmorDamageMult) / 2
        * (i.m.RangeMax > 1 ? 1.15 : 1.0)
        * (i.isItemType(::Const.Items.ItemType.TwoHanded) ? 0.75 : 1.0);
}
// How much better a man gets by an item, in points of armor; 0 if it isn't for him
::Start.gain <- function (b, item) {
    local T = ::Const.Items.ItemType, main = held(b, "Mainhand");
    if (item.isItemType(T.Armor) || item.isItemType(T.Helmet)) {
        local old = held(b, item.isItemType(T.Armor) ? "Body" : "Head"), slots = b.getFatigueMax();
        local heavy = item.getStaminaModifier() < (item.isItemType(T.Armor) ? -18 : -8);
        if (heavy || b.getFatigueMax() + item.getStaminaModifier() < 60) return 0;
        return (item.getArmorMax() - (old == null ? 0 : old.getArmorMax()))
            * (item.isItemType(T.Helmet) ? 0.6 : 1.0);
    }
    if (item.isItemType(T.Shield)) {
        local free = main != null && !main.isItemType(T.TwoHanded) && held(b, "Offhand") == null;
        return free && !shoots(b) ? 60 : 0;
    }
    if (!item.isItemType(T.Weapon) || item.isItemType(T.RangedWeapon) != shoots(b)) return 0;
    if (shoots(b)) return 0;  // his quiver goes with his weapon
    if (item.isItemType(T.TwoHanded) && held(b, "Offhand") != null) return 0;
    return ::Math.maxf(0, weaponWorth(item) - weaponWorth(main)) * 2.5;
};
::Start.near <- function (n) {
    local at = ::World.State.getPlayer().getTile();
    local towns = ::World.EntityManager.getSettlements()
        .filter(@(_, s) !s.isMilitary() && !s.isSouthern());
    towns.sort(@(a, b) a.getTile().getDistanceTo(at) <=> b.getTile().getDistanceTo(at));
    return towns.slice(0, n);
};
// Hires men till there are _size, buys them gear; returns the money left
::Start.shop <- function (_size, _money) {
    local roster = ::World.getPlayerRoster(), goods = [], offers = [];
    foreach (s in this.near(this.Towns)) {
        s.updateRoster(true); s.updateShop(true);
        foreach (b in ::World.getRoster(s.getID()).getAll()) offers.push({b = b, from = s.getID()});
        foreach (x in s.m.Buildings) if (x != null && x.getStash() != null)
            foreach (i in x.getStash().getItems()) if (i != null) goods.push(i);
    }
    local places = _size - roster.getSize();
    while (places > 0) {
        // Half of the money is for gear; a player sees the background, hopes on the rest
        local limit = (_money - this.Reserve) * 0.6 / places, best = null, top = null;
        foreach (o in offers) {
            local cost = o.b.getHiringCost(), p = o.b.getBaseProperties();
            if (o.from == null || cost > ::Math.maxf(limit, 150)) continue;
            local score = (shoots(o.b) ? p.RangedSkill : p.MeleeSkill) + p.MeleeDefense
                + p.Hitpoints / 4.0 + p.Stamina / 6.0 - cost / 50.0;
            if (best == null || score > top) { best = o; top = score; }
        }
        if (best == null) break;
        local from = best.from;
        _money -= best.b.getHiringCost();
        roster.add(best.b);
        ::World.getRoster(from).remove(best.b);
        best.from = null;
        places--;
    }
    // The best gain for a crown, again and again
    while (true) {
        local best = null, who = null, top = 0.05;
        foreach (i in goods) {
            local cost = i.getBuyPrice();
            if (cost > _money - this.Reserve) continue;
            foreach (b in roster.getAll()) {
                local g = this.gain(b, i) / ::Math.maxf(20, cost);
                if (g > top) { best = i; who = b; top = g; }
            }
        }
        if (best == null) break;
        _money -= best.getBuyPrice();
        this.Log += " " + best.ClassName + ":" + best.getBuyPrice();
        goods.remove(goods.find(best));
        ::Tales.equip(who, ::IO.scriptFilenameByHash(best.ClassNameHash));
    }
    return _money;
};
// His role by what he holds, as a player sees it: [role, weapon]
local Kinds = ["sword", "mace", "axe", "cleaver", "flail", "hammer", "spear", "dagger",
    "polearm", "bow", "crossbow", "throwing"];
::Start.role <- function (b) {
    local w = held(b, "Mainhand"), type = null;
    if (w != null) foreach (k in Kinds)
        if (w.isWeaponType(::Const.Items.WeaponType[k.slice(0, 1).toupper() + k.slice(1)]))
            type = k;
    if (shoots(b))
        return [type == "throwing" ? "thrower" : type == "crossbow" ? "xbow" : "bow", type];
    if (w != null && w.m.RangeMax > 1) return ["back", "polearm"];
    if (w != null && w.isItemType(::Const.Items.ItemType.TwoHanded)) return ["twohand", type];
    return [held(b, "Offhand") != null ? "shield" : "nimble", type];
};
// Who hits at a distance stands behind, the best armored in the middle of the front
::Start.arrange <- function () {
    local front = [4, 3, 5, 2, 6, 1, 7, 0, 8], back = [13, 12, 14, 11, 15, 10, 16, 9, 17];
    local men = clone ::World.getPlayerRoster().getAll();
    men.sort(@(a, b) b.getArmorMax(::Const.BodyPart.Body) <=> a.getArmorMax(::Const.BodyPart.Body));
    foreach (b in men) {
        local behind = ["back", "bow", "xbow", "thrower"].find(this.role(b)[0]) != null;
        b.setPlaceInFormation(behind ? back.remove(0) : front.remove(0));
    }
};
::Start.dump <- function (_company, _stage) {
    foreach (b in ::World.getPlayerRoster().getAll()) {
        local p = b.getBaseProperties(), items = [], traits = [], perks = [];
        foreach (slot in ["Body", "Head", "Mainhand", "Offhand", "Ammo", "Accessory", "Bag"])
            foreach (i in b.getItems().getAllItemsAtSlot(Slots[slot]))
                items.push((slot == "Bag" ? "+" : "")
                    + ::IO.scriptFilenameByHash(i.ClassNameHash).slice("scripts/items/".len()));
        foreach (s in b.getSkills().m.Skills) {
            if (s.getID().find("trait.") == 0) traits.push(s.ClassName);
            if (s.isType(::Const.SkillType.Perk) && s.getID().find("perk.") == 0)
                perks.push(s.getID().slice(5));
        }
        ::logInfo("START|" + ::Tales.join("|", [_company, _stage, this.role(b)[0],
            b.getPlaceInFormation(), b.getLevel(), b.getBackground().ClassName, 
            ::Tales.join(",", ::Grow.Attributes.map(@(a) p[a])),
            ::Tales.join(",", traits), ::Tales.join(",", perks), ::Tales.join(",", b.getTalents()),
            ::Tales.join("/", b.getPerkTree().getTree().map(
                @(row) ::Tales.join(",", row.map(@(p) p.ID.slice(5))))),
            ::Tales.join(",", b.getPerkTree().m.PerkGroupIDs), ::Tales.join(",", items)]) + "|END");
    }
};
// The best card: its perk's worth for the role and its rolls over middle ones
local Typical = [3.0, 3.0, 3.0, 4.0, 2.0, 3.0, 2.0, 3.0];
local choose = @(_r, _weapon) function (_cards) {
    local best = 0, top = null;
    foreach (j, c in _cards) {
        local value = c.perk == null ? 0.0 : ::Grow.perkValue(c.perk, _r, _weapon);
        foreach (a in c.ups) value += c.rolls[a] / Typical[a]
            * (_r.favor[a] == '+' ? 1.0 : _r.favor[a] == '-' ? 0.1 : 0.4);
        if (top == null || value > top) { top = value; best = j; }
    }
    return best;
};
// A company from the first day to the last stage
::Start.grow <- function (_company) {
    local money = ::World.Assets.getMoney();
    // Vibe rolls traits and talents by it, seeded by the clock
    ::std.rng.reset(_company * 1009 + 4);
    foreach (n, stage in ::Start.Stages) {
        money = ::Start.shop(stage.size, money + stage.money);
        ::logInfo("START|" + _company + "|" + n + "|left " + money + ", bought"
            + ::Start.Log + "|END");
        ::Start.Log = "";
        local men = clone ::World.getPlayerRoster().getAll();
        foreach (i, b in men) b.setPlaceInFormation(i + 1);
        foreach (i, b in men) {
            local own = b.getBackground().getID().find("companion") != null;
            // A recruit of a level above the first comes with his level-ups unspent
            local level = ::Math.max(b.getLevel(), stage.levels[own ? 0 : 1]);
            local ups = level - b.getLevel() + b.m.LevelUps;
            if (ups == 0) continue;
            local role = ::Start.role(b);
            local r = ::Grow.Roles[role[0]];
            b.m.Level = level;
            b.m.LevelUps = ups; b.setPerkPoints(ups);
            b.m.Attributes = []; b.fillAttributeLevelUpValues(ups);
            b.getSkills().update();
            ::Deal.raise(b, r.favor, ups, choose(r, role[1]));
        }
        ::Start.arrange();
        ::Start.dump(_company, n);
    }
};
