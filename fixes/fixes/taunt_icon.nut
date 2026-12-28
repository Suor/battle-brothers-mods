// A taunted one shows it over his head, longer and bigger than the taunter does.
// It's instead of vanilla's, gone upwards in half a second, while all look at the taunter.
::HackFixes.mh.hook("scripts/skills/effects/taunted_effect", function (q) {
    q.create = @(__original) function () {
        __original();
        m.Overlay = "";
    }
    q.onAdded = @(__original) function () {
        __original();
        local actor = getContainer().getActor();
        if (!actor.isPlacedOnMap() || !actor.getTile().IsVisibleForPlayer) return;
        local s = ::Const.Tactical.Settings, aboveBars = s.SkillOverlayOffsetY + 60;
        ::Tactical.spawnSpriteEffect("perk_38", ::createColor("#ffffff"), actor.getTile(),
            s.SkillOverlayOffsetX, aboveBars, 1.5, 1.2, 1500, 100, s.SkillOverlayFadeDuration);
    }
})
