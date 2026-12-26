local mod = ::HackFixes.mh;

// A dog let out by its owner's death amid the move to the next turn goes right after him in the
// page, so it has to be next in the queue too, or the battle hangs
mod.queue(">mod_legends", function () {
    mod.hook("scripts/ui/screens/tactical/modules/turn_sequence_bar/turn_sequence_bar",
            function (q) {
        q.insertEntity = @(__original) function (_entity) {
            local ret = __original(_entity), queue = this.m.CurrentEntities;
            // Dead of his turn's end he is still in the queue, and the first is dropped next
            if (this.m.IsLocked && queue.len() > 1 && queue[0] == _entity
                    && !queue[1].isAlive()) {
                queue.remove(0);
                queue.insert(1, _entity);
            }
            return ret;
        }
        q.initNextTurnBecauseOfWait = @(__original) function () {
            // One who waits leaves the first slot too, vanilla notes it only for the dead
            this.m.LastCurrentRemoveTime = ::Time.getRealTimeF();
            return __original();
        }
    })
})
