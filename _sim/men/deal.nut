// Vibe's level-up cards without the page: rolls of its JS and of Random Perk's, all else is done by
// the game. ::Deal.raise(bro, favor, n, pick) takes n levels, pick(cards) returns a card's index;
// a card is {perk, ups, rolls}, perk is null when none is left. Needs deal_tables.nut before it.
::Deal.UPS <- 3;
::Deal.random <- @() ::Math.rand(0, 1048575) / 1048576.0;

local D = ::Deal;
local has = @(arr, x) arr.find(x) != null;
local function any(arr, f) {
    foreach (x in arr) if (f(x)) return true;
    return false;
}
local idsOf = function (p) { local ret = [p.ID]; ret.extend(p.PerkGroupIDs); return ret; };
local function isIn(p, group) {
    if ((group == "melee" || group == "ranged") && has(D.AnyStyle, p.ID)) return false;
    local its = D.Groups[group];
    return any(idsOf(p), @(id) has(its, id));
}
local function isWeaponPerk(p) {
    local ids = idsOf(p);
    foreach (w, its in D.Wielded) if (w != "shield" && any(its, @(id) has(ids, id))) return true;
    return false;
}
// split() drops empty parts
local function halves(s) {
    local at = s.find(";");
    return at == null ? [s, ""] : [s.slice(0, at), s.slice(at + 1)];
}
local function favored(p, s) {
    if (s.Style in D.Unfavored && has(D.Unfavored[s.Style], p.ID)) return 1;
    local ids = idsOf(p), ret = null;
    foreach (id in ids) {
        local m = id in D.Favored ? D.Favored[id] : 1;
        if (ret == null || m > ret) ret = m;
    }
    foreach (id, with_ in D.FavoredWith) {
        if (!has(s.Mods, id)) continue;
        foreach (key in ["any", s.Weapon])
            if (key in with_ && p.ID in with_[key]) ret = with_[key][p.ID];
    }
    if (any(s.Wielded, @(w) w in D.Wielded && any(D.Wielded[w], @(id) has(ids, id))))
        ret += D.WieldedBonus;
    foreach (w in s.Wielded) if (w in D.FavoredWielded)
        foreach (id, m in D.FavoredWielded[w]) if (has(ids, id) && m > ret) ret = m;
    return ret;
}
local function favorOf(p, taken) {
    local ret = 0;
    foreach (f in D.Favors) {
        local from = f[0];
        if (isIn(p, f[1]) && any(taken, @(t) isIn(t, from))) ret += f[2];
    }
    return ret;
}
local function opposition(p, taken, sides) {
    local worst = 0, hybrid = any(taken, @(t) t.ID == "perk.rf_hybridization");
    foreach (row in D.Opposites) {
        if (hybrid && row[0] == "melee") continue;
        local isOn = function (x) {
            foreach (g in row) if (isIn(x, g)) return g;
            return null;
        };
        local side = isOn(p), against = 0;
        if (side == null) continue;
        foreach (t in taken) {
            local its = isOn(t);
            if (its != null && !isIn(t, "throwing")) against += its == side ? -1 : 1;
        }
        if (any(sides, @(x) x != side && has(row, x)) && against < 1) against = 1;
        if (against > worst) worst = against;
    }
    return worst;
}
local function inclination(p, favor) {
    local ids = idsOf(p), plus = 0, minus = 0;
    foreach (i, its in D.Vibe.PERKS) {
        if (!any(ids, @(id) has(its, id)) && !(i == 4 && isIn(p, "melee"))
            && !(i == 5 && isIn(p, "ranged"))) continue;
        if (favor[i] == '+') plus = 1;
        else if (favor[i] == '-') minus = 1;
    }
    return plus - minus;
}
local function styleOf(favor, style) {
    local order = "-0+", melee = order.find(favor.slice(4, 5)), ranged = order.find(favor.slice(5, 6));
    if (melee == ranged) return melee == 2 ? "" : style;
    return melee > ranged ? "melee" : "ranged";
}
local function weightOf(p, taken, s, favor) {
    local groups = p.PerkGroupIDs, id = p.ID;
    local covered = id in D.CoveredBy && any(taken, @(t) has(D.CoveredBy[id], t.ID));
    local sign = inclination(p, favor), sides = s.Wielded.filter(@(_, w) has(D.WieldedSides, w));
    sides.push(s.Style);
    local bonus = D.GroupBonus * taken.filter(
        @(_, t) any(t.PerkGroupIDs, @(g) has(groups, g))).len();
    local opposed = opposition(p, taken, sides);
    if (!covered) bonus += favorOf(p, taken) + (sign > 0 ? 1 : 0);

    local weight = 1.0 + (bonus < D.MaxBonus ? bonus : D.MaxBonus);
    weight /= 1 + (opposed < D.MaxOpposition ? opposed : D.MaxOpposition);
    if (!covered) weight *= favored(p, s);
    if (s.Special && id in D.FavoredSpecial) weight *= D.FavoredSpecial[id];
    if (id in D.FavoredBeforeWeapon && !any(taken, isWeaponPerk)) weight *= D.FavoredBeforeWeapon[id];

    local rejected = halves(s.Rejected);
    if (has(split(rejected[0], ","), id)) weight /= 3;
    else if (has(split(rejected[1], ","), id)) weight /= 2;
    return sign < 0 ? weight / 2 : weight;
}
local function share(weights, wielded, count) {
    foreach (s in D.Shares) {
        if ("Wielded" in s && !has(wielded, s.Wielded)) continue;
        local own = 0.0, total = 0.0, mine = [];
        foreach (id, w in weights) {
            total += w;
            if (any(s.Perks, @(p) id.find(p) == 0)) { own += w; mine.push(id); }
        }
        if (mine.len() == 0 || mine.len() == weights.len()) continue;
        local part = 1 - ::Math.pow(1 - s.Share, 1.0 / count);
        foreach (id in mine) weights[id] = (total - own) * part / (1 - part) / mine.len();
    }
}
// Weighted, without replacement: indexes
local function sample(weights, count) {
    local pool = weights.map(@(w) w), left = [], ret = [];
    foreach (i, _ in weights) left.push(i);
    while (ret.len() < count) {
        local total = 0.0, i = 0;
        foreach (w in pool) total += w;
        local roll = D.random() * total;
        while (i < pool.len() - 1 && (roll -= pool[i]) >= 0) i++;
        ret.push(left.remove(i));
        pool.remove(i);
    }
    return ret;
}
::Deal.cards <- function (b, favor) {
    local data = ::UIDataHelper.convertEntityToUIData(b, null), s = data.random_perk;
    local choices = data.vibe.Choices, taken = [], candidates = [], weights = {}, cards = [];
    foreach (row, perks in data.perkTree) foreach (p in perks) {
        if (b.getSkills().hasSkill(p.ID)) taken.push(p);
        else if (b.getPerkPoints() > 0 && data.perkTier >= p.Row + 1 && !has(data.lockedPerks, p.ID))
            candidates.push(p);
    }
    s.Style = styleOf(favor, s.Style);
    if (candidates.len() > 0) {
        local count = ::Math.min(choices, candidates.len());
        foreach (p in candidates) weights[p.ID] <- weightOf(p, taken, s, favor);
        share(weights, s.Wielded, count);
        local at = sample(candidates.map(@(p) weights[p.ID]), count);
        at.sort(@(x, y) x <=> y);
        foreach (i in at) cards.push({perk = candidates[i].ID});
        for (local i = 0; cards.len() < choices; i++) cards.push({perk = cards[i].perk});
    } else for (local i = 0; i < choices; i++) cards.push({perk = null});

    local v = b.getAttributeLevelUpValues(), mins = data.vibe.Mins, veteran = false;
    local rolls = [v.hitpointsIncrease, v.braveryIncrease, v.fatigueIncrease, v.initiativeIncrease,
        v.meleeSkillIncrease, v.rangeSkillIncrease, v.meleeDefenseIncrease, v.rangeDefenseIncrease];
    foreach (i, roll in rolls) if (roll < mins[i]) veteran = true;
    local chances = [];
    foreach (i, roll in rolls) chances.push((veteran ? roll : roll - mins[i] + 1)
        * (favor[i] == '+' ? D.Vibe.FAVORED : favor[i] == '-' ? D.Vibe.NEGLECTED : 1.0));
    local done = 0;
    for (local tries = 0; done < cards.len(); tries++) {
        local ups = sample(chances, D.UPS), same = false;
        ups.sort(@(x, y) x <=> y);
        for (local i = 0; i < done; i++) if (cards[i].perk == cards[done].perk
            && cards[i].ups[0] == ups[0] && cards[i].ups[1] == ups[1] && cards[i].ups[2] == ups[2])
            same = true;
        if (same && tries <= 1000) continue;
        cards[done].ups <- ups;
        cards[done++].rolls <- rolls;
    }
    this.LastWeights <- weights;
    this.Rejected <- s.Rejected;
    return cards;
};
::Deal.take <- function (b, cards, i) {
    local card = cards[i], screen = ::World.State.m.CharacterScreen, id = b.getID(), ups = array(8, 0);
    foreach (a in card.ups) ups[a] = card.rolls[a];
    // Before the perk: Gifted puts its rolls ahead of these
    screen.onCommitStatsIncreaseValues([id, ups]);
    if (card.perk == null) return;
    local others = [];
    foreach (j, c in cards) if (j != i) others.push(c.perk);
    screen.onRandomPerkSave([id, "", ::Tales.join(",", others) + ";" + halves(this.Rejected)[0]]);
    screen.onUnlockPerk([id, card.perk]);
};
::Deal.raise <- function (b, favor, n, pick) {
    b.getFlags().set("Vibe.Favor", favor);
    for (local i = 0; i < n; i++) {
        local cards = this.cards(b, favor);
        this.take(b, cards, pick(cards));
    }
};
