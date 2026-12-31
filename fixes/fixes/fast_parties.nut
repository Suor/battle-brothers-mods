local mod = ::HackFixes.mh, isVanilla = ::HackFixes.isVanilla;

// Each party on the map weighs an attack and a flight each frame, while most see nobody to attack
// or flee from: both are of no worth then.
mod.queue(function () {
    mod.hook("scripts/ai/world/world_controller", function (q) {
        local plain = null, dir = "scripts/ai/world/";
        // Another mod may give a behavior its own reasons
        local isPlain = function (_controller) {
            local ID = ::Const.World.AI.Behavior.ID, files = {};
            files[ID.Idle] <- "ai_world_idle";
            files[ID.Attack] <- "ai_world_attack";
            files[ID.Flee] <- "ai_world_flee";
            foreach (b in _controller.m.Behaviors)
                if (!(b.m.ID in files) || !isVanilla(b.evaluate, dir + "world_behavior.nut")
                    || !isVanilla(b.onReset, dir + "world_behavior.nut")
                    || !isVanilla(b.onEvaluate, dir + "behaviors/" + files[b.m.ID] + ".nut"))
                    return false;
            return isVanilla(_controller.onUpdate, dir + "world_controller.nut");
        }
        q.evaluate = @(__original) function (_entity) {
            if (this.m.KnownOpponents.len() != 0 || this.m.NextBehaviorToEvaluate != 0
                || this.m.Behaviors.len() != 3)
                return __original(_entity);
            if (plain == null) plain = isPlain(this);
            if (!plain) return __original(_entity);

            local AI = ::Const.World.AI.Behavior;
            foreach (b in this.m.Behaviors) {
                b.m.IsFirstExecuted = true;
                b.m.Score = b.m.ID == AI.ID.Idle ? AI.Score.Idle : AI.Score.Zero;
                if (b.m.ID == AI.ID.Attack) b.m.Target = null;
            }
            this.m.IsEvaluationInProgress = true;
            this.m.IsEvaluating = false;
            this.m.ActiveBehavior = this.pickBehavior();
        }
    });
}, ::Hooks.QueueBucket.First);
