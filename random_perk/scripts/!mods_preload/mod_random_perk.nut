local mod = ::RandomPerk <- {
    ID = "mod_random_perk"
    Name = "Random Perk"
    Version = "0.6.0"
    // The roll animation's tuning panel, a dev tool
    // Stays true in development, false only for a release build: not an issue to report
    Debug = false
}

local mh = ::Hooks.register(mod.ID, mod.Version, mod.Name);
mh.require("mod_msu >= 1.2.0");
mh.queue(">mod_msu", function () {
    ::include("random_perk/rosetta_ru");
    mod.Mod <- ::MSU.Class.Mod(mod.ID, mod.Version, mod.Name);
    mod.Mod.Keybinds.addJSKeybind("roll", "p", "Roll a perk",
        "On the perks screen, offers random perks to choose one from.");
    local page = mod.Mod.ModSettings.addPage("General");
    page.addRangeSetting("choices", 3, 1, 4, 1, "Perks to Choose From", "How many perks a roll offers.");
    page.addBooleanSetting("special", true, "Special Weights",
        "Some perks come up more often. Some just do, like armor ones, "
      + "some come from your equipment or build so far.");
    page.addBooleanSetting("groups", true, "Favor Groups",
        "Each perk a brother has makes the rest of its group likelier.");
    mod.Mod.Tooltips.setTooltips({
        RollButton = ::MSU.Class.BasicTooltip("Roll a Perk",
            "Fate offers perks this brother could learn now, pick one of them.")
    });

    // The current offer and the perks passed over in the last two picks, as JS formats them;
    // kept in the save, so a reload neither rerolls nor forgets.
    local Flags = ["RandomPerk.Offer", "RandomPerk.Rejected"];
    // Melee or ranged by base skills 10 apart, mixed ones are neither
    local function styleOf(_entity) {
        local p = _entity.getBaseProperties();
        local diff = p.RangedSkill - p.MeleeSkill;
        return diff >= 10 ? "ranged" : diff <= -10 ? "melee" : "";
    }

    local mods = [];
    foreach (id, _ in ::Hooks.getMods()) mods.push(id);
    local function weaponOf(_entity) {
        local weapon = _entity.getItems().getItemAtSlot(::Const.ItemSlot.Mainhand);
        if (weapon == null || !weapon.isItemType(::Const.Items.ItemType.Weapon)) return "";
        return weapon.isItemType(::Const.Items.ItemType.RangedWeapon) ? "ranged" : weapon.getRangeMax() >= 2 ? "backrow" : "";
    }
    // Weapon types of the weapon at hand, "two_handed" for a melee one, "free_hand" by a one-handed
    // one, "banner" and "shield"; "throwing", "bag_weapon" and "heavy_bag_weapon" by the bag
    local function wieldedOf(_entity) {
        local items = _entity.getItems(), result = [];
        local weapon = items.getItemAtSlot(::Const.ItemSlot.Mainhand);
        if (weapon != null && weapon.isItemType(::Const.Items.ItemType.Weapon)) {
            foreach (name, type in ::Const.Items.WeaponType)
                if (type != 0 && weapon.isWeaponType(type)) result.push(name.tolower());
            if (weapon.getID() == "weapon.player_banner") result.push("banner");
        }
        local offhand = items.getItemAtSlot(::Const.ItemSlot.Offhand);
        if (weapon != null && weapon.isItemType(::Const.Items.ItemType.TwoHanded)) {
            if (weapon.isItemType(::Const.Items.ItemType.MeleeWeapon)) result.push("two_handed");
        } else if (weapon != null && offhand == null) result.push("free_hand");
        if (offhand != null && offhand.isItemType(::Const.Items.ItemType.Shield)) result.push("shield");
        foreach (item in items.getAllItemsAtSlot(::Const.ItemSlot.Bag)) {
            if (!item.isItemType(::Const.Items.ItemType.Weapon)) continue;
            result.push("bag_weapon");
            if (item.isWeaponType(::Const.Items.WeaponType.Throwing)) result.push("throwing");
            // Bags and Belts drops the fatigue penalty of a bag item, but not of a two-handed one
            if (-item.getStaminaModifier() > 5 && item.getBlockedSlotType() == null) result.push("heavy_bag_weapon");
        }
        return result;
    }

    mh.hook("scripts/ui/global/data_helper", function (q) {
        q.convertEntityToUIData = @(__original) function (_entity, _activeEntity) {
            local result = __original(_entity, _activeEntity);
            if (_entity != null) {
                local flags = _entity.getFlags();
                result.random_perk <- {
                    Offer = flags.has(Flags[0]) ? flags.get(Flags[0]) : ""
                    Rejected = flags.has(Flags[1]) ? flags.get(Flags[1]) : ""
                    Special = flags.get("IsPlayerCharacter") || _entity.getSkills().hasSkill("trait.player")
                        || _entity.getSkills().hasSkill("trait.immortal_warrior")
                    Style = styleOf(_entity)
                    Mods = mods
                    Weapon = weaponOf(_entity)
                    Wielded = wieldedOf(_entity)
                };
            }
            return result;
        }
    });
    mh.hook("scripts/ui/screens/character/character_screen", function (q) {
        q.onRandomPerkSave <- function (_data) {
            local flags = ::Tactical.getEntityByID(_data[0]).getFlags();
            foreach (i, key in Flags) {
                if (_data[i + 1] == "") flags.remove(key);
                else flags.set(key, _data[i + 1]);
            }
        }
        q.onRandomPerkSound <- function (_file) {
            ::Sound.play(_file, ::Const.Sound.Volume.Inventory);
        }
    });

    ::Hooks.registerJS("ui/mods/random_perk.js");
    if (mod.Debug) ::Hooks.registerJS("ui/mods/random_perk_tuning.js");
    ::Hooks.registerCSS("ui/mods/random_perk.css");
});
