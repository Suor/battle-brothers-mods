::FunFacts.mh.hook("scripts/skills/special/stats_collector", function (q) {
// 	local onTargetHit = o.onTargetHit;
// 	o.onTargetHit = function(...) {
// 		vargv.insert(0, this);
// 		local ret = onTargetHit.acall(vargv);

// 		local funFacts = this.getContainer().getActor().m.FunFacts;
// 		vargv[0] = funFacts;
// 		funFacts.onTargetHit.acall(vargv);

// 		return ret;
// 	}
    q.onNewDay = @(__original) function () {
        __original();
        ::FunFacts.s2ff(this).onNewDay();
    }
});
