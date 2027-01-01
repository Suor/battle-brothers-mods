local mod = ::HackFixes.mh;

// Each skill and item a man is given updates all his skills. While a campaign loads it's done
// once, when all are read.
mod.queue(function () {
    // The frame of the load, so that one broken by an error doesn't leave men without updates
    local frame = null, waiting = [];

    mod.hook("scripts/states/world_state", function (q) {
        q.loadCampaign = @(__original) function (_campaignFileName) {
            frame = ::Time.getFrame();
            __original(_campaignFileName);
            frame = null;
            // Men made anew, not read from the save
            local left = waiting;
            waiting = [];
            foreach (skills in left) {
                if (skills.m.IsRead || ::MSU.isNull(skills.m.Actor)) continue;
                skills.m.IsRead = true;
                skills.update();
            }
        }
    });

    mod.hook("scripts/skills/skill_container", function (q) {
        q.m.IsRead <- false;

        q.onDeserialize = @(__original) function (_in) {
            this.m.IsRead = true;
            __original(_in);
        }

        q.update = @(__original) function () {
            if (frame == null || this.m.IsRead || ::Time.getFrame() != frame) return __original();
            if (waiting.len() == 0 || waiting.top() != this) waiting.push(this);
        }
    });
}, ::Hooks.QueueBucket.VeryLate);
