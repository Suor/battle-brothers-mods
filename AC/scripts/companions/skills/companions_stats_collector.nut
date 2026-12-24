// An unleashed companion's battle stats for the combat results screen, as stats_collector counts a
// brother's
this.companions_stats_collector <- this.inherit("scripts/skills/skill", {
	m = {
		Record = null
	},
	function create()
	{
		this.m.ID = "special.companions_stats_collector";
		this.m.Name = "";
		this.m.Icon = "";
		this.m.Type = this.Const.SkillType.Special;
		this.m.Order = this.Const.SkillOrder.Last;
		this.m.IsActive = false;
		this.m.IsHidden = true;
		this.m.IsSerialized = false;
	}

	function onTargetKilled(_targetEntity, _skill)
	{
		if (_targetEntity.getXPValue() > 0)
		{
			++this.m.Record.Kills;
		}
	}

	function onTargetHit(_skill, _targetEntity, _bodyPart, _damageHitpoints, _damageArmor)
	{
		this.m.Record.DealtHitpoints += _damageHitpoints;
		this.m.Record.DealtArmor += _damageArmor;
	}

	function onDamageReceived(_attacker, _damageHitpoints, _damageArmor)
	{
		this.m.Record.ReceivedHitpoints += _damageHitpoints;
		this.m.Record.ReceivedArmor += _damageArmor;
		if (_attacker != null)
		{
			this.m.Record.Killer = _attacker.getKilledName();
		}
	}

	function onDeath(_fatalityType)
	{
		local actor = this.getContainer().getActor();
		this.Const.Companions.Results.onDeath(this.m.Record, actor, _fatalityType);
	}
});
