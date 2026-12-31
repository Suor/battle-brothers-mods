// mode: campaign
// matrix: vanilla, reforged, legends, own_id, own_order
// mods: mod_fixes@dev mod_hooks mod_msu
//       reforged: mod_reforged
//       legends: mod_legends
//       own_id: mod_fx_own_id
//       own_order: mod_fx_own_order

// Skills are searched by ID and reached through weak references all the time, mostly in vain

local own = ::Tales.factor("own_id");

local function search(_skills, _id) {
    foreach (s in _skills.m.Skills) if (!s.isGarbage() && s.getID() == _id) return s;
    return null;
}

// IDs from `_ids` found otherwise than by going through all the skills
local function wrong(_skills, _ids) {
    return _ids.filter(function (_, _id) {
        local s = search(_skills, _id);
        return _skills.getSkillByID(_id) != s || _skills.hasSkill(_id) != (s != null);
    });
}

local function skill(_id, _stacking = false) {
    local s = ::new("scripts/skills/traits/bright_trait");
    s.m.ID = _id;
    s.m.IsStacking = _stacking;
    return s;
}

test("each skill is found as by going through them", function (t) {
    foreach (bro in t.roster()) {
        local skills = bro.getSkills(), ids = skills.m.Skills.map(@(s) s.getID());
        ids.extend(["effects.no_such", "", null]);
        t.eq(wrong(skills, ids), []);
        foreach (s in skills.m.Skills) t.eq(skills.hasSkill(s), !s.isGarbage());
    }
});

if (!own) test("garbage and doubles", function (t) {
    local skills = t.roster()[0].getSkills();
    local a = skill("trait.fx", true), b = skill("trait.fx", true);
    skills.add(a);
    skills.add(b);
    local first = search(skills, "trait.fx"), second = first == a ? b : a;
    t.eq(skills.getSkillByID("trait.fx") == first, true, "the first one");
    first.m.IsGarbage = true;
    t.eq(skills.getSkillByID("trait.fx") == second, true, "the first is garbage");
    second.m.IsGarbage = true;
    t.eq(skills.getSkillByID("trait.fx"), null, "both are");
    t.eq(skills.hasSkill("trait.fx"), false);
});

if (!own) test("the list and an ID changed past the container", function (t) {
    local skills = t.roster()[0].getSkills(), list = skills.m.Skills, s = skill("trait.fx");
    t.eq(skills.hasSkill("trait.fx"), false);
    local last = list.pop();
    list.push(s);
    t.eq(skills.getSkillByID("trait.fx") == s, true, "put in place of another");
    s.m.ID = "trait.fx_other";
    t.eq(skills.hasSkill("trait.fx"), false, "renamed");
    t.eq(skills.hasSkill("trait.fx_other"), true, "by the new name");
    list.pop();
    list.push(last);
    t.eq(skills.hasSkill("trait.fx_other"), false, "taken back");
});

if (own) test("a skill with a getID() of its own", function (t) {
    local skills = t.roster()[0].getSkills();
    skills.m.Skills.push(::new("scripts/skills/traits/bright_trait"));
    t.eq(skills.hasSkill("trait.own_id"), true);
    t.eq(skills.getSkillByID("trait.own_id") == skills.m.Skills.top(), true);
});

test("skills are kept in the order they give, then by ID", function (t) {
    local skills = t.roster()[0].getSkills();
    skills.add(::new("scripts/skills/traits/bright_trait"));
    local list = skills.m.Skills, wrong = [], byGetters = function (a, b) {
        local ret = a.getOrder() <=> b.getOrder() || a.getID() <=> b.getID();
        return ret <=> 0;
    }
    foreach (a in list) foreach (b in list) {
        local got = skills.compareSkillsByOrder(a, b);
        if (got != byGetters(a, b)) wrong.push([a.getID(), b.getID()]);
    }
    t.eq(wrong, []);
    local sorted = clone list;
    sorted.sort(byGetters);
    t.eq(list.map(@(s) s.getID()), sorted.map(@(s) s.getID()));
});

test("a weak reference", function (t) {
    local target = {A = 1, None = null, function getA() { return this.A; }};
    local ref = ::WeakTableRef(target);
    t.eq([ref.A, ref.None, ref.getA()], [1, null, 1]);
    t.eq([ref.isNull(), ref.get() == target], [false, true]);
    local getA = ref.getA;
    t.eq(getA.call({A = 2}), 1, "a method keeps its object");
    t.throws(@() ref.NoSuch);
    target = null;
    getA = null;
    t.eq(ref.isNull(), true);
    t.throws(@() ref.A);
});
