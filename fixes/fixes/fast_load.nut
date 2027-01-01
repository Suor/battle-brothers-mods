local mod = ::HackFixes.mh;

// Each skill and item a man is given updates all his skills. While a campaign loads it's done
// once, when all are read.
mod.queue(function () {
    // The frame of the load: one broken by an error doesn't leave men without updates
    local frame = null, waiting = [];
    local function isLoading() { return frame != null && ::Time.getFrame() == frame; }
    local function wake(_skills) {
        if (_skills.m.LaterUpdate == null) return false;
        _skills.update <- _skills.m.LaterUpdate;
        _skills.m.LaterUpdate = null;
        return true;
    }

    mod.hook("scripts/states/world_state", function (q) {
        q.loadCampaign = @(__original) function (_campaignFileName) {
            frame = ::Time.getFrame();
            waiting = [];
            __original(_campaignFileName);
            frame = null;
            // Men made anew, not read from the save
            foreach (skills in waiting)
                if (wake(skills) && !::MSU.isNull(skills.m.Actor)) skills.update();
            waiting = [];
        }
    });

    mod.hook("scripts/skills/skill_container", function (q) {
        q.m.LaterUpdate <- null;

        q.setActor = @(__original) function (_a) {
            __original(_a);
            if (!isLoading() || this.m.LaterUpdate != null) return;
            local skills = this;
            this.m.LaterUpdate = this.update;
            this.update <- function () {
                if (isLoading()) return;
                wake(skills);
                skills.update();
            }
            waiting.push(this);
        }

        q.onDeserialize = @(__original) function (_in) {
            wake(this);
            __original(_in);
        }
    });
}, ::Hooks.QueueBucket.VeryLate);
