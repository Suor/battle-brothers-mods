local mod = ::HackFixes.mh, isVanilla = ::HackFixes.isVanilla;

// Icons over a man are gathered anew at each change in him. Vanilla asks each effect whether it is
// hidden, a long story for some, then drops those with no icon to show, which are the most.
mod.queue(function () {
    mod.hook("scripts/entity/tactical/actor", function (q) {
        if (!isVanilla(q.updateOverlay, "scripts/entity/tactical/actor.nut")) {
            ::logWarning("mod_fixes: updateOverlay() is not vanilla's, left as it is");
            return;
        }
        local plain = null;
        q.updateOverlay = @(__original) function () {
            if (!this.isAlive()) return;
            local skills = this.getSkills();
            // Another mod may choose what is shown by the query passed by here
            if (plain == null)
                plain = isVanilla(skills.query, "scripts/skills/skill_container.nut");
            if (!plain) return __original();

            local Part = ::Const.BodyPart, head = 0.0, body = 0.0;
            if (this.getArmorMax(Part.Head) > 0)
                head = this.getArmor(Part.Head) / this.getArmorMax(Part.Head);
            if (this.getArmorMax(Part.Body) > 0)
                body = this.getArmor(Part.Body) / this.getArmorMax(Part.Body);
            this.setOverlayValues(head, body,
                ::Math.minf(1.0, this.getHitpoints() / this.getHitpointsMax()));

            local type = ::Const.SkillType.StatusEffect | ::Const.SkillType.Terrain, icons = [];
            foreach (skill in skills.m.Skills) {
                if (skill.isGarbage() || !skill.isType(type)) continue;
                local icon = skill.getIconMini();
                if (icon.len() != 0 && !skill.isHidden()) icons.push(icon);
            }
            this.setOverlayIcons(icons);
        }
    });
}, ::Hooks.QueueBucket.First);
