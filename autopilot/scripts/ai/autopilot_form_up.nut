// Goes to his place in the company's order
this.autopilot_form_up <- this.inherit("scripts/ai/tactical/behavior", {
    m = {
        TargetTile = null
    },
    function create() {
        this.m.ID = ::Const.AI.Behavior.ID.AP_FormUp;
        this.m.Order = ::Const.AI.Behavior.Order.AP_FormUp;
        this.behavior.create();
    }

    function onEvaluate( _entity ) {
        this.m.TargetTile = null;
        local tile = ::Autopilot.placeOf(_entity);
        // Who steps aside for a throw or a song isn't to go back first. Nor does he walk twice:
        // with others in the way a path may lead there and back
        if (tile == null || ::Tactical.State.m.autopilot_Order.stays
            || ::std.Table.get(_entity.m._autopilot, "stepped") == ::Time.getRound()
            || tile.ID == _entity.getTile().ID
            || _entity.getCurrentProperties().IsRooted
            || _entity.getMoraleState() == ::Const.MoraleState.Fleeing) return 0;
        // Whoever stands there and has nowhere to go stays
        if (tile.IsOccupiedByActor) {
            local other = ::Autopilot.placeOf(tile.getEntity());
            if (other != null && other.ID == tile.ID) return 0;
        }
        local cost = ::Autopilot.walkCost(_entity, tile, tile.IsOccupiedByActor ? 1 : 0);
        if (cost == null || cost.Tiles == 0) return 0;
        this.m.TargetTile = tile;
        return ::Const.AI.Behavior.Score.AP_FormUp;
    }

    function onExecute( _entity ) {
        local nav = ::Tactical.getNavigator();
        if (this.m.IsFirstExecuted) {
            local range = this.m.TargetTile.IsOccupiedByActor ? 1 : 0;
            if (::Autopilot.walkCost(_entity, this.m.TargetTile, range) == null) return true;
            this.m.IsFirstExecuted = false;
            return false;
        }
        if (nav.travel(_entity, _entity.getActionPoints(),
                _entity.getFatigueMax() - _entity.getFatigue())
            || nav.isTravelling(_entity)) return false;
        this.m.TargetTile = null;
        _entity.m._autopilot.stepped <- ::Time.getRound();
        return true;
    }
})
