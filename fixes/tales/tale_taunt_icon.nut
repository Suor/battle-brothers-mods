// mode: campaign seed=bbtest-battle fresh=1
// matrix: vanilla, reforged, legends
// mods: mod_fixes@dev mod_hooks stdlib@dev
//       reforged: mod_reforged
//       legends: mod_legends

// Keeps the icons shown from now on in t.state.icons: [how, brush, tile, when]
local function catchIcons(t) {
    local icons = t.state.icons = [], start = ::Time.getVirtualTimeF();
    ::Tactical.spawnSpriteEffect = function (_brush, _color, _tile, ...) {
        icons.push(["still", _brush, _tile.ID, ::Time.getVirtualTimeF() - start]);
    }
    ::Tactical.spawnIconEffect = function (_brush, _tile, ...) {
        icons.push(["falling", _brush, _tile.ID, ::Time.getVirtualTimeF() - start]);
    }
}

test("a taunt shows on the taunter, then falls on the taunted, once", function (t) {
    t.state.icons <- null;
    t.state.at <- null;
    t.state.want <- null;
    yield t.battle({entities = ::Tales.thugs(2), fight = false, maxFrames = 6000,
            player = function (t) {
        if (t.state.at != null) {
            if (::Time.getVirtualTimeF() - t.state.at > 1) ::Tales.killAll();
            return;
        }
        local me = ::Tactical.TurnSequenceBar.getActiveEntity();
        if (me == null || !me.isPlayerControlled()) return;
        local near = [], foe = ::Tales.hostiles()[0];
        ::Tactical.queryTilesInRange(me.getTile(), 1, 3, false, [],
            @(_t, _tag) _tag.push(_t), near);
        near = near.filter(@(_, x) x.IsEmpty && x.IsVisibleForPlayer);
        ::Tactical.getNavigator().teleport(foe, near[0], null, null, false, 0.0);
        me.setActionPoints(9);
        me.getSkills().add(::new("scripts/skills/actives/taunt"));

        catchIcons(t);
        t.state.at = ::Time.getVirtualTimeF();
        t.state.want = [["still", "perk_38_active", me.getTile().ID],
            ["falling", "perk_38_active", foe.getTile().ID]];
        t.ok(me.getSkills().getSkillByID("actives.taunt").use(foe.getTile()), "taunted");
    }});
    local icons = t.state.icons.slice(0, 2);
    t.eq(icons.map(@(i) i.slice(0, 3)), t.state.want);
    // The difference of the clock's floats falls a bit short of 0.4
    t.ok(icons[1][3] - icons[0][3] >= 0.399, "the second one after the first");
    t.eq(t.state.icons.filter(@(_, i) i[1].find("perk_38") == 0).len(), 2, "no more of them");
});
