local mod = ::EventsFix <- {
    ID = "mod_events_delayed_fix"
    Name = "Events and Ambitions Delayed Fix"
    Version = 0.8
}
local Debug = ::std.Debug.with({prefix = "ed_fix: "}) // TODO: move inside queue
::mods_registerMod(mod.ID, mod.Version, mod.Name);
::mods_queue(mod.ID, "mod_hooks(>=20)", function () {
    // TODO: update:
    //       - [x] adapt to 1.5.1
    //       - [?] may fix selectEvent properly
    //       - [ ] undo save/load game disruption ???
    //       - [ ] compensate for extra events

    // In pre 1.5.1 game events are not evaluated and fired under certain conditions, see README
    if (::Hooks.getMod("vanilla").Version < ::Hooks.SQClass.ModVersion("1.5.1")) {
        ::mods_hookExactClass("states/world_state", function (o) {
            local function doUpdates() {
                this.m.Events.update();
                this.m.Ambitions.update();

                if (this.Time.getRealTimeF() - this.m.LastMusicUpdate > 60.0)
                {
                    this.setWorldmapMusic(true);
                }
            }

            local onUpdate = o.onUpdate;
            o.onUpdate = function() {
                onUpdate();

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
    ::mods_hookNewObject("events/event_manager", function (o) {
        local selectEvent = o.selectEvent;
        o.selectEvent = function() {
            local mult = this.m.ED_Mult;
            this.m.ED_Mult = 1;

            local gen = selectEvent();
            for (local i = 0;; i++) {
                if (resume gen == true) break;
                if (i % mult == 0) yield false;
            }

            // If we finished but didn't get an event we need to restart quick
            if (!this.m.ActiveEvent) {
                this.m.ED_ForceStart = true;
                this.m.ED_Mult = 10;

            // A retinue slot reminder is not a real event :)
            } else if (this.m.ActiveEvent.getID() == "event.retinue_slot") {
                this.m.ED_ForceStart = true;
                this.m.ED_Mult = 3;
                // Make it 100% chance to fire an event next time we get to roll that
                this.m.LastEventTime = -99999;
                // // I won't override checks for last battle to keep things nice.
                // // There are two checks for that, one of them goes after we roll
                // // a chance to fire event and update LastCheckTime. WTF.
                // // Anyway we don't want to update LastCheckTime in vain and postpone stuff.
                // this.m.LastCheckTime = this.m.LastBattleTime
                //     + 5.0 - this.World.getTime().SecondsPerHour * 2;
            }

            if (m.ActiveEvent) {
                Debug.logRepr("selected event", m.ActiveEvent, 2)
            } else {
                Debug.log("selected no event")
            }

            return true;
        }
    })
})

local mh = ::Hooks.getMod(mod.ID);
mh.queue(function () {
    logInfo("ed: tracking events")
    mh.hook("scripts/events/event", function (q) {
        logInfo("ed: tracking events for sure")
        q.update = @(__original) function () {
            __original();
            if (m.Score > 0) {
                Debug.logRepr("event " + ClassName + " score=" + m.Score + ", props", m, 1)
            } else {
                // Debug.log("event " + ClassName + " score=0")
            }
        }
    })

    mh.hook("scripts/events/event_manager", function (q) {
        q.create = @(__original) function () {
            __original();
            m.ED_ForceStart <- false;
            m.ED_Mult <- 1;
        }
        q.onDeserialize = @(__original) function (_in) {
            __original(_in);
            m.LastCheckTime = -9000.0; // Q: is it really needed?
            Debug.log("events num", m.Events.len());
        }
        q.update = @(__original) function () {
            // Debug.log("em vtime", Time.getVirtualTimeF())
            // Debug.log("em BEFOR", m, 1)

            if (m.ED_ForceStart && m.Thread == null) m.Thread = selectEvent();
            m.ED_ForceStart = false;

            __original()
            // Debug.log("em AFTER", m, 1)
        }
    })
})
