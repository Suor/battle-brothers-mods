// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_necro@dev mod_autopilot_new@dev mod_ap_probe@../../autopilot/tales/mod_ap_probe mod_hooks stdlib@dev

// Does Autopilot's taunt behavior work on a zombie that got Taunt through Mind Meld? A necro with Taunt and
// Mind Meld raises a zombie, which gets autopilot_taunt; a sturdy foe with an axe stands next to it and to a bare
// bro a blow from death.
// It never taunts: threatScore counts allies of its own faction only, PlayerAnimals, not the bros.

local function emptyNear(_tile) {
    return ::Tales.freeNear({getTile = @() _tile});
}

test("zombie with Mind Meld's Taunt and autopilot_taunt", function (t) {
    ::Tales.toughen();
    local necro = ::Tales.hireTough("necro_background", 13);
    foreach (id in ["perk.necro.mind_meld", "perk.taunt"])
        necro.getSkills().add(::new(::Const.Perks.LookupMap[id].Script));
    t.state.id <- necro.getID();
    local out = t.state.out <- {};
    ::APProbe.uses = [];
    ::APProbe.behaviors = [];
    ::APProbe.on = true;

    local steps = [function (t) {
        local out = t.state.out, necro = ::Tactical.getEntityByID(t.state.id);
        local tile = ::Tales.freeNear(necro);
        local thug = ::Tales.spawn("scripts/entity/tactical/enemies/bandit_thug", tile,
            ::World.FactionManager.getFactionOfType(::Const.FactionType.Bandits).getID());
        thug.kill(necro, ::Tales.attack(necro), ::Const.FatalityType.None);
        necro.getSkills().getSkillByID("actives.raise_undead").onUse(necro, tile);
        local zombie = tile.getEntity();
        out.zombie <- zombie.getName();
        out.hasTaunt <- zombie.getSkills().hasSkill("actives.taunt");
        out.agent <- zombie.getAIAgent().ClassName;
        local b = ::new("scripts/ai/autopilot_taunt");
        zombie.getAIAgent().addBehavior(b);

        local foe = ::Tales.hostiles()[0];
        ::Tales.equip(foe, "scripts/items/weapons/hand_axe");
        foe.getBaseProperties().Hitpoints += 300;
        foe.getBaseProperties().Bravery += 300;
        foe.getSkills().update();
        foe.setHitpoints(foe.getHitpointsMax());
        local foeTile = ::Tales.freeNear(zombie);
        ::Tactical.getNavigator().teleport(foe, foeTile, null, null, false, 0.0);

        local bro = null;
        foreach (x in ::Tactical.Entities.getInstancesOfFaction(::Const.Faction.Player))
            if (x.getID() != necro.getID()) { bro = x; break; }
        foreach (slot in [::Const.ItemSlot.Body, ::Const.ItemSlot.Head]) {
            local it = bro.getItems().getItemAtSlot(slot);
            if (it != null) bro.getItems().unequip(it);
        }
        bro.setHitpoints(10);
        ::Tactical.getNavigator().teleport(bro, emptyNear(foe.getTile()), null, null, false, 0.0);
        foreach (a in ::Tactical.Entities.getAllInstancesAsArray()) a.updateVisibilityForFaction();
        out.bro <- bro.getName();
        out.foe <- foe.getName();

        out.threatOnBro <- b.threat(foe, bro);
        out.threatOnZombie <- b.threat(foe, zombie);
        out.threatScore <- b.threatScore(zombie, foe);
        out.consts <- [::Const.AI.Behavior.Score.AP_Taunt, ::Const.AI.Behavior.Score.Attack,
            zombie.getAIAgent().getProperties().OverallDefensivenessMult];
        out.factions <- [zombie.getFaction(), bro.getFaction(), ::Const.Faction.PlayerAnimals];
    }];
    yield t.battle({spawn = "BanditRaiders", resources = 40,
        player = ::Tales.scripted(steps, @(t) ::Tactical.getEntityByID(t.state.id), @() ::Time.getRound() > 2)});
    ::APProbe.on = false;

    local z = out.zombie;
    t.probe("zombie, its agent, has actives.taunt", [z, out.agent, out.hasTaunt]);
    t.probe("factions [zombie, bro, PlayerAnimals]", out.factions);
    t.probe("foe's threat [on bro, on zombie]", [out.threatOnBro, out.threatOnZombie]);
    t.probe("threatScore(zombie, foe)", out.threatScore);
    t.probe("[Score.AP_Taunt, Score.Attack, zombie's OverallDefensivenessMult]", out.consts);
    t.probe("zombie's picks", ::APProbe.behaviors.filter(@(_, b) b.who == z));
    t.probe("zombie's uses", ::APProbe.uses.filter(@(_, u) u.who == z));
});
