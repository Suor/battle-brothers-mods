::FunFacts.mh.hook("scripts/entity/tactical/player_corpse_stub", function (q)
{
	q.m.FunFacts <- null;

	q.getRosterTooltip = @(__original) function( ... )
	{
		vargv.insert(0, this);
		local ret = __original.acall(vargv);
		// TODO: decide on index, used to be 4
		if (this.m.FunFacts != null) this.m.FunFacts.extendTooltip(ret, 4);
		return ret;
	}
});
