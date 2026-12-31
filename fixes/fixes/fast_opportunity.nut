local mod = ::HackFixes.mh, isVanilla = ::HackFixes.isVanilla;

// Whether a man may strike one leaving is asked thousands of times a turn. Vanilla sees if a skill
// is usable, hidden and all, before if it is a melee one.
mod.queue(function () {
    mod.hook("scripts/skills/skill_container", function (q) {
        if (!isVanilla(q.getAttackOfOpportunity, "scripts/skills/skill_container.nut")) {
            ::logWarning("mod_fixes: getAttackOfOpportunity() is not vanilla's, left as it is");
            return;
        }
        q.getAttackOfOpportunity = @() function () {
            local ret = null, ap = 999;
            foreach (skill in this.m.Skills) {
                if (!skill.m.IsActive || !skill.m.IsAttack || skill.isRanged()
                    || skill.getMinRange() > 1 || !skill.isTargeted() || skill.isIgnoredAsAOO()
                    || skill.isDisabled() || !skill.isUsable()) continue;
                local cost = skill.getActionPointCost();
                if (cost <= ap) {
                    ret = skill;
                    ap = cost;
                }
            }
            return ret;
        }
    });
}, ::Hooks.QueueBucket.First);
