this.ac_foreign_pet_item <- this.inherit("scripts/items/accessory/accessory", {
	m = {
		Skill = null,
		Entity = null,
		Script = "scripts/entity/tactical/ac_foreign_pet"
	},
	function create()
	{
		this.accessory.create();
		this.m.ID = "accessory.ac_foreign_pet";
		this.m.Name = "Fang the Foreign";
		this.m.Value = 1800;
	}

	function setEntity( _e )
	{
		this.m.Entity = _e;
	}
});
