// Companions on the combat results screen: those unleashed or leveled up this battle, with stats
// gathered as stats_collector does for brothers.
local gt = this.getroottable();
if (!("Companions" in gt.Const))
{
	gt.Const.Companions <- {};
}

gt.Const.Companions.Results <- {
	Records = {},  // "ac.<item instance ID>" -> record, this battle's
	Order = [],
	Stubs = [],    // corpse stubs, in the tactical temporary roster

	// In AC's applyAttributeBonus order
	Attributes = [
		["Hitpoints", "Hitpoints", "ui/icons/health_ac.png"],
		["Bravery", "Resolve", "ui/icons/bravery_ac.png"],
		["Stamina", "Fatigue", "ui/icons/fatigue_ac.png"],
		["Initiative", "Initiative", "ui/icons/initiative_ac.png"],
		["MeleeSkill", "Melee Skill", "ui/icons/melee_skill_ac.png"],
		["RangedSkill", "Ranged Skill", "ui/icons/ranged_skill_ac.png"],
		["MeleeDefense", "Melee Defense", "ui/icons/melee_defense_ac.png"],
		["RangedDefense", "Ranged Defense", "ui/icons/ranged_defense_ac.png"]
	],

	// A corpse's layers, bottom up, as the actors' onDeath() lay them: a sprite's brush + "_dead",
	// or the corpse look of what it wears
	Corpse = [
		["body", null], ["tattoo_body", null], ["armor", "CorpseArmor"], ["surcoat", null],
		["armor_upgrade_back", "CorpseArmorUpgradeBack"], ["head", null], ["head_frenzy", null],
		["face", null], ["tattoo_head", null], ["beard", null], ["hair", null],
		["helmet", "HelmetCorpse"], ["beard_top", null],
		["armor_upgrade_front", "CorpseArmorUpgradeFront"]
	],

	// The dead bodies of the types whose onDeath() doesn't take the body's brush + "_dead"
	CorpseBodies = {
		companions_direwolf = @(_a) ["bust_direwolf_01_body_dead"],
		companions_direwolf_frenzied = @(_a) ["bust_direwolf_01_body_dead"],
		companions_hyena = @(_a) ["bust_hyena_01_body_dead"],
		companions_hyena_frenzied = @(_a) ["bust_hyena_01_body_dead"],
		companions_spider = @(_a) ["bust_spider_body_01_dead"],
		companions_snake = @(_a) ["bust_snake_body_0" + _a.m.Variant + "_dead",
			"bust_snake_body_0" + _a.m.Variant + "_head_dead"]
	},

	function reset()
	{
		this.Records = {};
		this.Order = [];
		this.Stubs = [];
	}

	// Counts the battle into the companions' lives, the fallen into the obituary; drops the stubs
	// while their roster still holds them
	function clear()
	{
		if (!::Tactical.State.isScenarioMode())
		{
			foreach (r in this.Records)
			{
				this.finish(r);
			}
		}

		local roster = ::Tactical.getTemporaryRoster();
		foreach (stub in this.Stubs)
		{
			roster.remove(stub);
		}
		this.reset();
	}

	// The record of _item this battle, keeping the item's state as it was before it
	function track(_item)
	{
		if (!::Tactical.isActive())
		{
			return null;
		}

		local item = typeof _item == "instance" ? _item.get() : _item;
		local key = "ac." + item.getInstanceID();
		if (key in this.Records)
		{
			return this.Records[key];
		}

		if (!item.getFlags().has("ac.Since") && !::Tactical.State.isScenarioMode())
		{
			item.getFlags().set("ac.Since", ::World.getTime().Days);
		}

		local r = {
			Item = item,
			Level = item.m.Level,
			Attributes = clone item.m.Attributes,
			Quirks = clone item.m.Quirks,
			IsUnleashed = false,
			IsDead = false,
			Kills = 0,
			XP = 0,
			DealtHitpoints = 0,
			DealtArmor = 0,
			ReceivedHitpoints = 0,
			ReceivedArmor = 0,
			Killer = null,  // the last to hit it, by name
			KilledBy = "Killed in battle",
			Actors = []  // {Actor, Stub}
		};
		this.Records[key] <- r;
		this.Order.push(key);
		return r;
	}

	function onUnleashed(_item, _actor)
	{
		local r = this.track(_item);
		if (r == null)
		{
			return;
		}

		r.IsUnleashed = true;
		r.Actors.push({Actor = ::WeakTableRef(_actor), Stub = null});
		local stats = ::new("scripts/companions/skills/companions_stats_collector");
		stats.m.Record = r;
		_actor.getSkills().add(stats);
	}

	function onDeath(_r, _actor, _fatalityType)
	{
		foreach (a in _r.Actors)
		{
			if (!a.Actor.isNull() && a.Actor.getID() == _actor.getID())
			{
				a.Stub = this.makeStub(_actor);
			}
		}

		if (_r.Item.m.Type == ::Const.Companions.TypeList.TomeReanimation)
		{
			return;
		}

		_r.IsDead = true;
		if (_fatalityType == ::Const.FatalityType.Devoured)
		{
			_r.KilledBy = "Devoured by a Nachzehrer";
		}
		else if (_r.Killer != null)
		{
			local how = "Killed by ";
			if (_fatalityType == ::Const.FatalityType.Decapitated)
			{
				how = "Beheaded by ";
			}
			else if (_fatalityType == ::Const.FatalityType.Disemboweled)
			{
				how = "Disemboweled by ";
			}
			_r.KilledBy = how + _r.Killer;
		}
	}

	function finish(_r)
	{
		local item = _r.Item, flags = item.getFlags();
		if (_r.IsUnleashed)
		{
			flags.set("ac.Battles", flags.getAsInt("ac.Battles") + 1);
			flags.set("ac.Kills", flags.getAsInt("ac.Kills") + _r.Kills);
		}

		// Struck down but kept, as by More Love For Dogs, it lives on
		if (!_r.IsDead || item.getContainer() != null)
		{
			return;
		}

		local days = ::World.getTime().Days;
		::World.Statistics.addFallen({
			Name = this.getName(item),
			Time = days,
			TimeWithCompany = ::Math.max(1, days - flags.getAsInt("ac.Since")),
			Kills = flags.getAsInt("ac.Kills"),
			Battles = flags.getAsInt("ac.Battles"),
			KilledBy = _r.KilledBy,
			Expendable = false
		});
	}

	// A dead entity can't be drawn: its portrait is drawn from a stub with its layers, as vanilla's
	// player_corpse_stub keeps a fallen brother's
	function makeStub(_actor)
	{
		local script = "scripts/companions/companions_corpse_stub";
		local stub = ::Tactical.getTemporaryRoster().create(script);
		local pools = ::Const.BloodPoolDecals[_actor.m.BloodType];
		if (pools.len() != 0)
		{
			stub.addSprite("blood").setBrush(pools[0]);
			stub.setSpriteOffset("blood", ::createVec(0, -15));
		}

		local appearance = _actor.getItems().getAppearance();
		foreach (layer in this.Corpse)
		{
			local name = layer[0];
			if (!_actor.hasSprite(name))
			{
				continue;
			}

			local from = _actor.getSprite(name);
			if (!from.HasBrush || !from.Visible)
			{
				continue;
			}

			local brushes = [from.getBrush().Name + "_dead"];
			if (layer[1] != null)
			{
				brushes = [appearance[layer[1]]];
			}
			else if (name == "body" && _actor.ClassName in this.CorpseBodies)
			{
				brushes = this.CorpseBodies[_actor.ClassName](_actor);
			}

			foreach (i, brush in brushes)
			{
				if (brush == "")
				{
					continue;
				}

				local to = stub.addSprite(name + i);
				to.setBrush(brush);
				to.Color = from.Color;
				to.Saturation = from.Saturation;
			}
		}

		this.Stubs.push(stub);
		return stub;
	}

	// An unleashed companion's item is named after its collar: the row takes its own name
	function getName(_item)
	{
		local name = _item.m.Name;
		return "Rosetta" in getroottable() ? ::Rosetta.translate(name) : name;
	}

	function getAttributeGains(_r)
	{
		local ret = [];
		foreach (a in this.Attributes)
		{
			local gain = _r.Item.m.Attributes[a[0]] - _r.Attributes[a[0]];
			if (gain != 0)
			{
				ret.push({Name = a[1], Icon = a[2], Gain = gain});
			}
		}
		return ret;
	}

	function getNewQuirks(_r)
	{
		local ret = [];
		foreach (q in _r.Item.m.Quirks)
		{
			if (_r.Quirks.find(q) == null)
			{
				ret.push(q);
			}
		}
		return ret;
	}

	function toUIData()
	{
		local ret = [];
		foreach (key in this.Order)
		{
			local r = this.Records[key];
			local item = r.Item;
			local leveledUp = item.m.Level > r.Level;
			if (!r.IsUnleashed && !leveledUp)
			{
				continue;
			}

			local images = [];
			foreach (a in r.Actors)
			{
				if (a.Stub != null)
				{
					images.push(a.Stub.getImagePath());
				}
				else if (!a.Actor.isNull() && a.Actor.isAlive())
				{
					images.push(a.Actor.getImagePath());
				}
			}

			local quirks = [];
			foreach (q in this.getNewQuirks(r))
			{
				// An active skill's getIcon() needs an owner
				quirks.push(::new(q).getIconColored());
			}

			// A beast struck down but kept by its owner, as by More Love For Dogs
			local isKept = r.IsDead && item.getContainer() != null;
			ret.push({
				id = key,
				name = this.getName(item),
				title = "",
				imagePath = images.len() != 0 ? images[0] : "ui/items/" + item.getIcon(),
				imageOffsetX = 0,
				imageOffsetY = 0,
				killsMade = r.Kills,
				xpReceived = r.XP,
				damageDealt = r.DealtHitpoints + r.DealtArmor,
				damageReceived = r.ReceivedHitpoints + r.ReceivedArmor,
				daysWounded = 0,
				leveledUp = leveledUp,
				isDead = r.IsDead && !isKept,
				isSurvivor = isKept,
				injuries = null,
				acImages = images,
				acQuirks = quirks,
				acAttributes = leveledUp && this.getAttributeGains(r).len() != 0
			});
		}
		return ret;
	}

	// Vanilla's tooltip of a damage number, with the split it adds for a brother
	function getDamageTooltip(_element, _hitpoints, _armor)
	{
		local ret = ::TooltipEvents.general_queryUIElementTooltipData(null,
			"tactical-combat-result-screen.statistics-panel." + _element, null);
		ret.push({id = 1, type = "text", icon = "ui/icons/regular_damage.png", text = _hitpoints});
		ret.push({id = 2, type = "text", icon = "ui/icons/shield_damage.png", text = _armor});
		return ret;
	}

	function getTooltip(_key, _element)
	{
		if (!(_key in this.Records))
		{
			return null;
		}

		local r = this.Records[_key];
		if (_element == "portrait")
		{
			return r.Item.getTooltip();
		}

		if (_element == "level")
		{
			return [
				{id = 1, type = "title", text = "Leveled Up"},
				{id = 2, type = "description",
					text = "This companion has reached level " + r.Item.m.Level + "."}
			];
		}

		if (_element == "attributes")
		{
			local ret = [{id = 1, type = "title", text = "Attributes Raised"}];
			foreach (i, a in this.getAttributeGains(r))
			{
				local gain = "[color=" + ::Const.UI.Color.PositiveValue + "]+" + a.Gain
					+ "[/color] ";
				ret.push({id = 10 + i, type = "text", icon = a.Icon, text = gain + a.Name});
			}
			return ret;
		}

		if (_element == "dealt")
		{
			return this.getDamageTooltip("DamageDealtValue",
				"Dealt [color=" + ::Const.UI.Color.PositiveValue + "]"
					+ r.DealtHitpoints + "[/color] damage to hitpoints",
				"Dealt [color=" + ::Const.UI.Color.PositiveValue + "]"
					+ r.DealtArmor + "[/color] damage to armor");
		}

		if (_element == "received")
		{
			return this.getDamageTooltip("DamageReceivedValue",
				"Received [color=" + ::Const.UI.Color.NegativeValue + "]"
					+ r.ReceivedHitpoints + "[/color] hitpoint damage",
				"Received [color=" + ::Const.UI.Color.NegativeValue + "]"
					+ r.ReceivedArmor + "[/color] armor damage");
		}

		local quirks = this.getNewQuirks(r);
		local isQuirk = _element.len() > 6 && _element.slice(0, 6) == "quirk.";
		local i = isQuirk ? _element.slice(6).tointeger() : -1;
		if (i < 0 || i >= quirks.len())
		{
			return null;
		}

		local quirk = ::new(quirks[i]);
		return [
			{id = 1, type = "title", text = quirk.getName()},
			{id = 2, type = "description", text = quirk.getDescription()}
		];
	}
};
