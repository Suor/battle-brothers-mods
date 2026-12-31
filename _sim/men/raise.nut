// n levels up by the cards without the page, _each(i, taken, offers, alts) is called after each
local Typical = [3.0, 3.0, 3.0, 4.0, 2.0, 3.0, 2.0, 3.0];  // middle rolls
local name = @(_perk) _perk == null ? "-" : _perk.slice(5);
::Grow.raise <- function (_, b, r, w, n, _each) {
    b.m.LevelUps = n; b.setPerkPoints(n);
    b.m.Attributes = []; b.fillAttributeLevelUpValues(n);
    b.getFlags().set("Vibe.Favor", r.favor);
    b.getSkills().update();
    local taken = [], offers = [], alts = [];
    for (local i = 0; i < n; i++) {
        local cards = ::Deal.cards(b, r.favor), best = 0, top = null, alt = null, altTop = null;
        foreach (j, c in cards) {
            local value = c.perk == null ? 0.0 : ::Grow.perkValue(c.perk, r, w), s = value;
            if (altTop == null || value > altTop) { altTop = value; alt = c.perk; }
            foreach (a in c.ups) s += c.rolls[a] / Typical[a]
                * (r.favor[a] == '+' ? 1.0 : r.favor[a] == '-' ? 0.1 : 0.4);
            if (top == null || s > top) { top = s; best = j; }
        }
        ::Deal.take(b, cards, best);
        taken.push(name(cards[best].perk));
        offers.push(::Tales.join("/", cards.map(@(c) name(c.perk))) + "=" + best);
        alts.push(name(alt));
        if (_each != null) _each(i, taken, offers, alts);
    }
};
