// A dead companion's portrait for the combat results screen, as player_corpse_stub is a brother's
this.companions_corpse_stub <- {
	m = {},
	function create()
	{
	}

	function onInit()
	{
		this.setAlwaysApplySpriteOffset(true);
	}

	function getImagePath()
	{
		return "tacticalentity(" + this.getID() + "," + this.getID() + ")";
	}
};
