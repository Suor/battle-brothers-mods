local mod = ::CampsAndArtifacts <- {
    ID = "mod_camps_and_artifacts"
    Name = "Camps and Artifacts (Reworked)"
    Version = "3.6.2"
    Mods = {}
};
// TODO: add missing artifact versions of named stuff"
//    - named_khopesh.nut
//    - named_polemace.nut
//    - named_warbrand.nut (buff base)
// TODO: add extra:
//    - artifact bolo
//    - artifact sling?
//    - artifact 2h orc axe
//    - artifact 2h orc chain
//    - artifact goblin impaler?
//    - artifact goblin bow?
// TODO: weapon perks?
local _ = "Rosetta" in getroottable() ? Rosetta._ : @(s) s;
mod.choice <- function(options) {
    return options[::Math.rand(0, options.len() - 1)];
}

// If an artifact is created before the World we will need this. Item Spawner does this shit.
local NoopFlags = {
    function has(key) {return false}
    function add(key, bool) {}
}

mod.createRandomName <- function () {
    local flags = "Flags" in ::World ? ::World.Flags : NoopFlags;
    // Try to find a unique name first
    local names = this.m.NameList.filter(@(_, n) !flags.has("camps:artifact_name:" + n));
    if (names.len() > 0) {
        local name = mod.choice(names);
        flags.add("camps:artifact_name:" + name, true);
        return name;
    }
    // Use prefix if failed
    return _(mod.choice(this.m.PrefixList)) + " " + _(mod.choice(this.m.NameList))
}


foreach (file in ::IO.enumerateFiles("camps_and_artifacts/config")) ::include(file);

mod.mh <- ::Hooks.register(mod.ID, mod.Version, mod.Name);
mod.mh.require("mod_msu >= 1.6.0");
mod.mh.queue(">mod_msu", ">mod_legends", function () {
    mod.Mod <- ::MSU.Class.Mod(mod.ID, mod.Version, mod.Name);
    mod.Mod.Registry.addModSource(::MSU.System.Registry.ModSourceDomain.NexusMods,
      "https://www.nexusmods.com/battlebrothers/mods/678");
    mod.Mod.Registry.addModSource(::MSU.System.Registry.ModSourceDomain.GitHubTags,
      "https://github.com/Suor/battle-brothers-mods/tree/master/camps_and_artifacts",
      {Prefix = "camps-"}
    );
    mod.Mod.Registry.setUpdateSource(::MSU.System.Registry.ModSourceDomain.GitHubTags);

    mod.Mods.SatoBalance <- ::Hooks.hasMod("sato_balance_mod");
    mod.Mods.Reforged <- ::Hooks.hasMod("mod_reforged");
    mod.Mods.Legends <- ::Hooks.hasMod("mod_legends");

    // Add Artifact type and hack the func to show Artifact, not "Famed Item, Artifact"
    ::Const.Items.addNewItemType("Artifact", "Artifact");
    mod.mh.hook("scripts/items/item", function (q) {
            q.getDescription = @(__original) function () {
                if (!(this.m.ItemType & ::Const.Items.ItemType.Artifact)) return __original();

                local named = this.m.ItemType & ::Const.Items.ItemType.Named;
                this.m.ItemType -= named;
                local ret = __original();
                this.m.ItemType += named;
                return ret;
            }
    })

    ::include("camps_and_artifacts/factions/faction");
    foreach (file in ::IO.enumerateFiles("camps_and_artifacts/factions/actions")) ::include(file);
    ::include("camps_and_artifacts/entity/world/locations/orc_fortress_location");
    ::include("camps_and_artifacts/rosetta_ru");

    mod.mh.hook("scripts/entity/world/location", function(q) {
        q.onSpawned = @(__original) function () {
            logWarning("Spawned " + this.ClassName + " resources " + this.m.Resources);
            local nearestSettlement = 9000;
            local myTile = this.getTile();
            foreach (s in this.World.EntityManager.getSettlements()) {
                local d = myTile.getDistanceTo(s.getTile());
                if (d < nearestSettlement) nearestSettlement = d;
            }

            local scale = ((this.m.Resources + nearestSettlement * 4) / 5.0 - 37.0);
            if (scale > 0 && !this.isLocationType(this.Const.World.LocationType.Unique)) {
                local artifact_chance = scale * scale / 2;
                logWarning("camps: artifact chance " + (artifact_chance/100.0) + " scale " + scale
                     + " nearestSettlement " + nearestSettlement + " resources " + this.m.Resources);
                if (::Math.rand(1, 10000) <= artifact_chance) {
                    local artifacts = ::Const.Items.Artifacts;
                    local artifact = artifacts[::Math.rand(0, artifacts.len() - 1)];
                    this.m.Loot.add(this.new("scripts/items/" + artifact));
                    this.logWarning("Spawned an Artifact!");
                    return // no more loot
                }
            }
            __original()
        }
    })

    // Make it do auto time reset
    mod.mh.hook("scripts/skills/effects/chilled_effect", function (q) {
        q.onRefresh = @(__original) function () {
            __original();
            this.resetTime();
        }
    })
})

// Reforged's shields are several times more durable. It's a hook after its own ones, so mods
// undoing them see our vanilla values before it.
mod.mh.queue(">mod_reforged", function () {
    if (!::Hooks.hasMod("mod_reforged")) return;
    foreach (name, value in {golden_round = 300.0 / 50, orc_heavy = 300.0 / 72,
            schract = 180.0 / 48, sipar = 300.0 / 60}) {
        local mult = value;
        mod.mh.hook("scripts/items/shields/artifact/artifact_" + name + "_shield", function (q) {
            q.create = @(__original) function () {
                __original();
                local max = ::Math.round(this.m.ConditionMax * mult) * 1.0;
                this.m.Condition = this.m.ConditionMax = max;
            }
        });
    }
});
