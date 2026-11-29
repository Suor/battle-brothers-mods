local def = ::EventsFix <- {
    ID = "mod_events_delayed_fix"
    Name = "Events and Ambitions Delayed Fix"
    Version = "0.8.0"
}
local mod = def.mh <- ::Hooks.register(def.ID, def.Version, def.Name);
mod.queue(function () {
    // In pre 1.5.1 game events are not evaluated and fired under certain conditions, see README.
    // Modern Hooks registers vanilla 1.5.1.x as "1.5.1-x", a prerelease of 1.5.1
    if (::Hooks.getMod("vanilla").getVersion() < ::Hooks.SQClass.ModVersion("1.5.1-0")) {
        mod.hook("scripts/states/world_state", function (q) {
            local function doUpdates() {
                this.m.Events.update();
                this.m.Ambitions.update();

                if (this.Time.getRealTimeF() - this.m.LastMusicUpdate > 60.0)
                {
                    this.setWorldmapMusic(true);
                }
            }

            q.onUpdate = @(__original) function() {
                __original();

                // If pause, in a menu or a loading screen then don't bother
                if (this.m.IsGamePaused || this.m.IsGameAutoPaused) return;
                if (this.m.MenuStack.hasBacksteps()) return;
                if (LoadingScreen != null && (LoadingScreen.isAnimating() || LoadingScreen.isVisible()))
                    return;

                if (this.m.AutoEnterLocation != null && !this.m.AutoEnterLocation.isNull())
                {
                    if (!(this.m.Player.getTile().isSameTileAs(this.m.AutoEnterLocation.getTile())
                          && this.m.Player.getDistanceTo(this.m.AutoEnterLocation.get())
                             <= this.Const.World.CombatSettings.CombatPlayerDistance))
                    {
                        doUpdates();
                    }
                }
                else if (this.m.AutoAttack != null && !this.m.AutoAttack.isNull()
                         && this.m.AutoAttack.isAlive() && !this.m.AutoAttack.isHiddenToPlayer())
                {
                    if (!(this.m.Player.getDistanceTo(this.m.AutoAttack.get())
                          <= this.Const.World.CombatSettings.CombatPlayerDistance))
                    {
                        doUpdates();
                    }
                }
            }
        })
    }

    // selectEvent() may fail or just drop its work for a number of reasons:
    //  - enemies nearby
    //  - battle occured
    //  - special event interfering, i.e. a reminder to look at retinue
    //  - crysis news: start, progress, end
    // All of these still require selectEvent() to finish, i.e. calculate scores for all events,
    // then they are rolled with an error - sum of scores should be updated to exclude events that
    // won't pass because of any of the above, but it's not so roll might simply miss everything.
    mod.hook("scripts/events/event_manager", function (q) {
        q.create = @(__original) function () {
            __original();
            this.m.EDF_RetryAt <- null;
        }

        q.selectEvent = @(__original) function () {
            this.m.EDF_RetryAt = null;
            local lastEventTime = this.m.LastEventTime;

            local gen = __original();
            while (resume gen != true) yield false;

            // The chance roll was won but no event came out: retry without a new roll, though not at once
            local retry = this.m.ActiveEvent == null;
            // A retinue slot reminder is not a real event :), it shouldn't take one's place nor restart the delay
            if (!retry && this.m.ActiveEvent.getID() == "event.retinue_slot") {
                this.m.LastEventTime = lastEventTime;
                retry = true;
            }
            if (retry) this.m.EDF_RetryAt = this.Time.getVirtualTimeF() + this.World.getTime().SecondsPerHour;

            return true;
        }

        q.update = @(__original) function () {
            // canFireEvent() keeps vanilla's post-battle pause and enemies nearby check
            if (this.m.EDF_RetryAt != null && this.Time.getVirtualTimeF() >= this.m.EDF_RetryAt
                    && this.canFireEvent()) {
                this.m.Thread = this.selectEvent();
            }
            __original();
        }

        q.onDeserialize = @(__original) function (_in) {
            __original(_in);
            // The manager outlives a load in game while LastCheckTime isn't saved: a later one blocks checks
            this.m.LastCheckTime = -9000.0;
            this.m.EDF_RetryAt = null;
        }
    })
})
