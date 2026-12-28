// The taunted shows his icon right after the taunter: at once with his it's gone while all look
// at the taunter.
local Delay = 400;

::HackFixes.mh.hook("scripts/skills/effects/taunted_effect", function (q) {
    q.create = @(__original) function () {
        __original();
        m.Overlay = "";
    }
    q.onAdded = @(__original) function () {
        __original();
        local show = function (_actor) {
            if (!_actor.isAlive() || !_actor.isPlacedOnMap()) return;
            spawnIcon("perk_38_active", _actor.getTile());
        }
        local actor = getContainer().getActor().get();
        ::Time.scheduleEvent(::TimeUnit.Virtual, Delay, show.bindenv(this), actor);
    }
})
