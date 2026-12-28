// The taunted shows the same icon as the taunter, right after him: vanilla's own one is gone
// in a moment, while all look at the taunter.
local Delay = 400;

::HackFixes.mh.hook("scripts/skills/effects/taunted_effect", function (q) {
    q.create = @(__original) function () {
        __original();
        m.Overlay = "";
    }
    q.onAdded = @(__original) function () {
        __original();
        m.Overlay = "perk_38_active";
        local show = function (_actor) {
            if (_actor.isAlive() && _actor.isPlacedOnMap()) spawnOverlay(_actor, _actor.getTile());
        }
        local actor = getContainer().getActor().get();
        ::Time.scheduleEvent(::TimeUnit.Virtual, Delay, show.bindenv(this), actor);
    }
})
