local mod = ::HackFixes.mh, isVanilla = ::HackFixes.isVanilla;

// Vanilla's answers for less work: a battle asks these hundreds of thousands of times

::WeakTableRef._get <- function (_index) {
    local t = this.WeakTable;
    if (t == null) throw null;
    local value = t[_index];
    return typeof value == "function" ? value.bindenv(t) : value;
}

local plain = true;  // no skill has a getter of its own, so m.ID and m.Order are what it gives

// First, for other mods' wrappers to go over ours
mod.queue(function () {
    mod.hook("scripts/skills/skill_container", function (q) {
        local file = "scripts/skills/skill_container.nut";
        foreach (name in ["getSkillByID", "hasSkill", "compareSkillsByOrder"]) {
            if (isVanilla(q[name], file)) continue;
            ::logWarning("mod_fixes: " + name + "() is not vanilla's, left as it is");
            return;
        }

        // Mostly nobody has it. One found is left to vanilla: it may be garbage or have doubles
        q.getSkillByID = @(__original) function (_id) {
            if (!plain) return __original(_id);
            foreach (skill in this.m.Skills) if (skill.m.ID == _id) return __original(_id);
            return null;
        }
        q.hasSkill = @(__original) function (_skillOrID) {
            local id = _skillOrID;
            if (!plain || typeof id != "string") return __original(id);
            foreach (skill in this.m.Skills) if (skill.m.ID == id) return __original(id);
            return false;
        }
        // Each skill added sorts them all
        q.compareSkillsByOrder = @(__original) function (_skill1, _skill2) {
            if (!plain) return __original(_skill1, _skill2);
            local a = _skill1.m, b = _skill2.m, x = a.Order, y = b.Order;
            if (x == y) {
                x = a.ID;
                y = b.ID;
            }
            return x < y ? -1 : x > y ? 1 : 0;
        }
    });
}, ::Hooks.QueueBucket.First);

mod.queue(function () {
    mod.hookTree("scripts/skills/skill", function (q) {
        foreach (name in ["getID", "getOrder"]) {
            if (!plain || !q.contains(name)) continue;
            if (isVanilla(q[name], "scripts/skills/skill.nut")) continue;
            plain = false;
            ::logWarning("mod_fixes: a skill has its own " + name + "(), all go vanilla's way");
        }
    });
}, ::Hooks.QueueBucket.Last);
