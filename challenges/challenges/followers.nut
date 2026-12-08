local def = ::Challenges, mod = def.mh;
local add = def.addPage("Followers");

// Pandora's Hobby reworks the retinue wholesale and Legends 20 hires camp upgrades instead, so we leave it alone there.
local lockReason = ::Hooks.hasMod("mod_pandoras_hobby") ? "Pandora's Hobby has a retinue of its own"
    : ::Hooks.hasMod("mod_legends") && ::Hooks.getMod("mod_legends").getVersion() >= ::Hooks.SQClass.ModVersion("20.0.0")
        ? "Legends 20 hires camp upgrades instead" : null;

// Retinue followers offered with a per-follower ban toggle. The freebie/utility followers
// (Agent, Alchemist, Brigand, Minstrel, Negotiator, Quartermaster) are left off the list - this
// is about doing without comforts, not niche bonuses. [id, short name].
def.Followers <- [
    ["follower.blacksmith", "Blacksmith"],
    ["follower.bounty_hunter", "Bounty Hunter"],
    ["follower.cartographer", "Cartographer"],
    ["follower.cook", "Cook"],
    ["follower.drill_sergeant", "Drill Sergeant"],
    ["follower.lookout", "Lookout"],
    ["follower.paymaster", "Paymaster"],
    ["follower.recruiter", "Recruiter"],
    ["follower.scavenger", "Scavenger"],
    ["follower.scout", "Scout"],
    ["follower.surgeon", "Surgeon"],
    ["follower.trader", "Trader"],
];
def.banFollowerSetting <- function (_id) { return "ban_" + _id; }

add(::MSU.Class.SettingsTitle("followersTitle", "Followers"));
local settings = [];
foreach (f in def.Followers) {
    settings.push(add(::MSU.Class.BooleanSetting(def.banFollowerSetting(f[0]), false, "No " + f[1],
        "Hides the " + f[1] + " from the retinue hire list.")));
}

if (lockReason != null) {
    // MSU keeps each setting's lock in the campaign save and restores it on load, wiping ours,
    // so put it back every time a world is deserialized. unlock() first, lock() stacks reasons.
    local function lockAll() {
        foreach (s in settings) {
            s.unlock();
            s.lock(lockReason);
        }
    }
    // Locked only once MSU has applied the persisted values: setting a locked one logs an error
    mod.hook("scripts/root_state", function (q) {
        q.onInit = @(__original) function () {
            __original();
            lockAll();
        }
    })
    mod.hook("scripts/states/world_state", function (q) {
        q.onDeserialize = @(__original) function (_in) {
            __original(_in);
            lockAll();
        }
    })
    return;
}

// Drop followers banned via their per-follower checkbox from the retinue hire list. Only known
// followers carry a setting, so modded followers are left untouched.
// Hooked at the hire dialog: Legends replaces retinue_manager.getFollowersForUI per instance, over a class hook.
mod.hook("scripts/ui/screens/world/modules/world_campfire_screen/campfire_hire_dialog_module", function (q) {
    q.queryHireInformation = @(__original) function () {
        local ret = __original();
        local banned = {};
        foreach (f in def.Followers)
            if (def.conf(def.banFollowerSetting(f[0]))) banned[f[0]] <- true;
        if (banned.len() > 0) ret.Roster = ret.Roster.filter(@(_, f) !(f.ID in banned));
        return ret;
    }
})
