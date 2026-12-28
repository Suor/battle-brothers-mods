// mode: campaign seed=bbtest-battle fresh=1
// matrix: vanilla, reforged, legends
// mods: mod_fixes@dev mod_hooks stdlib@dev
//       reforged: mod_reforged
//       legends: mod_legends

test("a taunted foe shows the taunt over his head, once", function (t) {
    t.state.tiles <- null;
    yield t.battle({entities = ::Tales.thugs(2), fight = false, maxFrames = 6000,
            player = function (t) {
        local me = ::Tactical.TurnSequenceBar.getActiveEntity();
        if (t.state.tiles != null || me == null || !me.isPlayerControlled()) return;
        local near = [], foe = ::Tales.hostiles()[0], tiles = t.state.tiles = [];
        ::Tactical.queryTilesInRange(me.getTile(), 1, 3, false, [],
            @(_t, _tag) _tag.push(_t), near);
        near = near.filter(@(_, x) x.IsEmpty && x.IsVisibleForPlayer);
        ::Tactical.getNavigator().teleport(foe, near[0], null, null, false, 0.0);
        me.setActionPoints(9);
        me.getSkills().add(::new("scripts/skills/actives/taunt"));

        local spawn = ::Tactical.spawnSpriteEffect, rise = ::Tactical.spawnIconEffect;
        ::Tactical.spawnIconEffect = function (_brush, _tile, ...) {
            if (_tile.ID == foe.getTile().ID) tiles.push(["rising " + _brush, _tile.ID]);
        }
        ::Tactical.spawnSpriteEffect = function (_brush, _color, _tile, ...) {
            tiles.push([_brush, _tile.ID]);
        }
        local mine = me.getTile().ID;
        t.ok(me.getSkills().getSkillByID("actives.taunt").use(foe.getTile()), "taunted");
        ::Tactical.spawnSpriteEffect = spawn;
        ::Tactical.spawnIconEffect = rise;
        t.state.want <- [["perk_38_active", mine], ["perk_38", foe.getTile().ID]];
        ::Tales.killAll();
    }});
    t.eq(t.state.tiles, t.state.want);
});
