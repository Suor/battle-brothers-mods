local mod = ::Hooks.register("mod_stupid_game", "0.3.0", "Stupid Game");
mod.queue(">mod_rosetta", ">mod_reforged", ">mod_backgrounds_reforged", "<mod_useful", function () {
    this.logInfo("sg: loading");
    ::include("stupid_game/tempered");
    ::include("stupid_game/rosetta_ru");

    local discoveredTalent = ::Const.Perks.findById("perk.rf_discovered_talent");
    if (discoveredTalent != null) {
        discoveredTalent.verifyPrerequisites = function ( _player, _tooltip ) {
            return true;
        }
    }
    // It should be the first perk, Discovered Talent before it doesn't count
    local promised = ::Const.Perks.findById("perk.rf_promised_potential");
    if (promised != null) {
        local verify = promised.verifyPrerequisites;
        promised.verifyPrerequisites = function (_player, _tooltip) {
            return _player.getPerkPointsSpent() == 1
                && _player.getSkills().hasSkill("perk.rf_discovered_talent")
                || verify(_player, _tooltip);
        }
    }

    // More Promised Potentials! Mostly for Reforged
    local function isCheap(_background) {
        // Non-Human Recruits' DailyCost is 0, their real wage is set later and is always high
        if (_background.getID().find("background.nhr_") == 0) return false;
        return _background.m.DailyCost <= 10; // Already get +1 at this stage
    }
    if (::Hooks.hasMod("mod_reforged")) {
        mod.hookTree("scripts/skills/backgrounds/character_background", function (q) {
            q.onBuildPerkTree = @(__original) function () {
                __original();
                ::logInfo("sg: fixing " + this.getName() + " DailyCost=" + this.m.DailyCost);
                if (isCheap(this)) {
                    local perkTree = this.getContainer().getActor().getPerkTree();
                    perkTree.addPerkGroup("pg.rf_pauper");
                }
            }
        })
    } else if ("HackflowsPerks" in getroottable() && "isPauper" in ::HackflowsPerks) {
        local isPauper = ::HackflowsPerks.isPauper;
        ::HackflowsPerks.isPauper = function (_bro) {
            return isPauper(_bro) || isCheap(_bro.getBackground());
        }
    }

    // A cook steward's daily cooking counts as crafted food, she barely levels up otherwise
    if (::Hooks.hasMod("mod_pandoras_hobby")) {
        mod.hook("scripts/retinue/ph_follower_steward", function (q) {
            q.cookFood = @(__original) function (_result, _foods, _other, _amount) {
                __original(_result, _foods, _other, _amount);
                ::World.Statistics.getFlags().increment("PH_ItemsCrafted_Food");
            }
        })
    }

    mod.hook("scripts/scenarios/world/raiders_scenario", function (q) {
        q.onSpawnPlayer = @(__original) function () {
            __original();

            // Restore relations
            local nobles = this.World.FactionManager.getFactionsOfType(this.Const.FactionType.NobleHouse);
            foreach (noble in nobles) {
                local rel = noble.getPlayerRelation(), up = 50 - rel;
                if (up <= 0) continue;

                noble.addPlayerRelation(up, "You are getting better");
                foreach (s in noble.m.Settlements) {
                    if (s.getFaction() != noble.m.ID)
                    {
                        this.World.FactionManager.getFaction(s.getFaction()).addPlayerRelationEx(up * 0.5);
                    }
                }
            }
        }
    })
})
