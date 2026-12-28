::FunFacts.mh.hookTree("scripts/skills/skill", function (q) {
    local function getFunFacts(skill) {
        local actor = skill.getContainer().getActor();
         return "FunFacts" in actor.m ? actor.m.FunFacts : null;
    }

    q.onAdded = @(__original) function () {
        local ff = getFunFacts(this);
        if (ff) ff.onSkillAdded(this);
        return __original();
    }
})
