::FunFacts.mh.hook("scripts/skills/perks/perk_nine_lives", function (q) {
    local function getFunFacts(skill) {
        local actor = skill.getContainer().getActor();
         return "FunFacts" in actor.m ? actor.m.FunFacts : null;
    }

    q.setSpent = @(__original) function (_f) {
        local wasSpent = this.m.IsSpent;
        __original(_f);
        if (!wasSpent && this.m.IsSpent) {
            local ff = getFunFacts(this);
            if (ff) ff.onNineLivesUse();
        }
    }

    q.onDeath = @(__original) function (_fatalityType) {
        // Might be triggered out of combat, say by an event
        if ("ff_Died" in this.m && getFunFacts(this)) this.m.ff_Died = true;
        __original(_fatalityType);
    }

    q.onCombatStarted = @(__original) function () {
        if (getFunFacts(this)) this.m.ff_Died <- false;
        return __original()
    }

    q.onCombatFinished = @(__original) function () {
        local ff = getFunFacts(this);
        if (this.m.IsSpent && ff && !this.m.ff_Died) if (ff) ff.onNineLivesSave();

        return __original()
    }
});
