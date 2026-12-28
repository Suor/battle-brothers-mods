// Keeps an ally from resting by two drums at once
this.bard_drum_effect <- this.inherit("scripts/skills/skill", {
    m = {
        Relief = 0
    },
    function create() {
        this.m.ID = "effects.bard_drum";
        this.m.Name = "Drumbeat";
        this.m.Icon = "skills/status_effect_105.png";
        this.m.Overlay = "status_effect_105";
        this.m.Type = ::Const.SkillType.StatusEffect;
        this.m.IsActive = false;
        this.m.IsStacking = false;
        this.m.IsHidden = true;
        this.m.IsRemovedAfterBattle = true;
    }

    function onAdded() {
        local actor = this.getContainer().getActor();
        actor.setFatigue(::Math.max(0, actor.getFatigue() - this.m.Relief));
        // The game shows no icon for a hidden one
        this.spawnIcon(this.m.Overlay, actor.getTile());
    }

    function onTurnEnd() {
        this.removeSelf();
    }
});
