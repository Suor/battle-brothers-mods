::FunFacts.mh.hook("scripts/states/tactical_state", function (q) {
    // local gatherBrothers = o.gatherBrothers;
    // // _isVictory
    // o.gatherBrothers = function( ... )
    // {
    //     vargv.insert(0, this);
    //     local ret = gatherBrothers.acall(vargv);
    //     ::FunFacts.evaluateRanks();
    //     return ret;
    // }

    q.onBattleEnded = @(__original) function() {
        local playerRoster = this.World.getPlayerRoster().getAll();
        foreach (bro in playerRoster) {
            if (!this.m.StrategicProperties.IsUsingSetPlayers && bro.getPlaceInFormation() > 17) {
                bro.m.FunFacts.onCombatSkipped(bro);
            }
        }
        __original();
        ::FunFacts.incrBattleId();
    }
})
