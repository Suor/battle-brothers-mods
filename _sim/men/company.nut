// A company of a battle. A grown one is twelve by role: ::Men and ::Trees are what ::Grow made of
// recruits.
// One of the first weeks is ::StartMen, what careers of 40 days came to, in worn loot
local Attributes = ["Hitpoints" "Bravery" "Stamina" "Initiative" "MeleeSkill"
    "RangedSkill" "MeleeDefense" "RangedDefense"];
local Levels = {[7] = 0, [11] = 1, [15] = 2}, Days = {[3] = 0, [10] = 1, [20] = 2, [40] = 3};
::SimMen <- {
    // [man of the company, his place]: seven in front, two polearms and three who
    // shoot or throw behind
    Line = [["shield1", 1], ["twohand2", 2], ["shield3", 3], ["dodge4", 4], ["twohand5", 5],
        ["nimble6", 6], ["nimble7", 7], ["back11", 11], ["back12", 12], ["thrower10", 13],
        ["bow14", 14], ["xbow17", 15]],
    // Men with shields instead of those behind: 1 polearms and the thrower, 2 archers too.
    // Two shields of a company fight already, so others come from the next ones of this level
    Shields = 0, Spare = [[0, "shield8"], [1, "shield1"], [1, "shield3"], [1, "shield8"],
        [2, "shield1"]],
    function man(_m, _tree, _level, _place) {
        local b = ::World.getPlayerRoster().create("scripts/entity/tactical/player"), r = _tree;
        b.setStartValuesEx([_m.bg], false);
        // His own tree and stars: perks that count them work as they did when he was grown
        local tree = ::new(::DynamicPerks.Class.PerkTree);
        b.m.PerkTree = tree;
        tree.setActor(b);
        foreach (i, row in r.rows) foreach (k in row)
            tree.addPerk("perk." + k, i + 1, true);
        tree.m.PerkGroupIDs = clone r.groups;
        b.m.Talents = clone r.stars;
        b.setPlaceInFormation(_place);
        b.setName(_m.role + " " + _place); b.setTitle("");
        b.m.Level = _level;
        foreach (t in _m.traits) if (!b.getSkills().hasSkill("trait." + t.slice(0, t.len() - 6)))
            b.getSkills().add(::new("scripts/skills/traits/" + t));
        foreach (i, a in Attributes) b.getBaseProperties()[a] = _m.stats[i];
        foreach (k in _m.perks) if (!b.getSkills().hasSkill("perk." + k))
            b.getSkills().add(::new(::Const.Perks.findById("perk." + k).Script));
        if ("items" in _m) this.wear(b, _m.items);
        else {
            local pole = _place % 2 ? "pike" : "billhook";
            ::Grow.gear(b, _m.role, _m.w == "polearm" ? pole : _m.w, _level);
        }
        b.getSkills().update();
        b.setHitpoints(b.getHitpointsMax());
    }
    // A "+" before what is in the bag, "@45" after what is worn down to 45 % of its condition
    function wear(_bro, _items) {
        ::Grow.strip(_bro);
        foreach (i in _items) {
            if (i[0] == '+') _bro.getItems().addToBag(::new("scripts/items/" + i.slice(1)));
            else {
                local at = i.find("@"), path = at == null ? i : i.slice(0, at);
                local item = ::Tales.equip(_bro, "scripts/items/" + path);
                if (at != null) item.setCondition(
                    ::Math.round(item.getConditionMax() * i.slice(at + 1).tointeger() / 100.0));
            }
        }
    }
    function company(_b) {
        local roster = ::World.getPlayerRoster();
        foreach (b in clone roster.getAll()) roster.remove(b);
        if (_b.level in Days) {
            local men = ::StartMen[_b.company % ::StartMen.len()][Days[_b.level]];
            foreach (m in "men" in _b ? men.slice(0, ::Math.min(_b.men, men.len())) : men)
                this.man(m, m, m.level, m.place);
            return;
        }
        local spare = [0, 3, 5][this.Shields];
        foreach (i, d in this.Line) {
            local s = i >= 7 && i < 7 + spare ? this.Spare[i - 7] : [0, d[0]];
            local n = (_b.company + s[0]) % ::Men.len();
            this.man(::Men[n][Levels[_b.level]][s[1]], ::Trees[n + "|" + s[1]], _b.level, d[1]);
        }
    }
};
