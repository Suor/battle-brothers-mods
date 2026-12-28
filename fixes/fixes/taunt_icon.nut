// Taunt's icon falls on the taunted as effects' do, but bigger, twice as slow and after the taunter
// has shown his: vanilla's is gone in a moment, while all look at the taunter.
local Delay = 400;

local function showTaunted(_actor) {
    if (!_actor.isAlive() || !_actor.isPlacedOnMap()) return;
    local tile = _actor.getTile(), s = ::Const.Tactical.Settings;
    if (!tile.IsVisibleForPlayer) return;
    ::Tactical.spawnIconEffect("perk_38_active", tile, s.SkillIconOffsetX, s.SkillIconOffsetY,
        s.SkillIconScale * 2, s.SkillIconFadeInDuration, s.SkillIconStayDuration * 2,
        s.SkillIconFadeOutDuration, ::createVec(0, s.SkillIconMovement.Y / 2));
}

::HackFixes.mh.hook("scripts/skills/effects/taunted_effect", function (q) {
    q.create = @(__original) function () {
        __original();
        m.Overlay = "";
    }
    q.onAdded = @(__original) function () {
        __original();
        local actor = getContainer().getActor().get();
        ::Time.scheduleEvent(::TimeUnit.Virtual, Delay, showTaunted, actor);
    }
})
