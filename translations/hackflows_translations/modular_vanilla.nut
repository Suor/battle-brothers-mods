// It writes the game's battle log lines anew, in English over the русификатор's, worded as there
local rosetta = {
    mod = {id = "mod_modular_vanilla", version = "0.9.5"}
    author = "hackflow"
    lang = "ru"
    min_rosetta = "0.6.0"
}

if (!("Rosetta" in getroottable())) return;
if ("checkVersion" in ::Rosetta) { if (!::Rosetta.checkVersion(rosetta)) return }
else if (::Hooks.SQClass.ModVersion(::Rosetta.Version) < ::Hooks.SQClass.ModVersion(rosetta.min_rosetta)) return;

local pairs = [
    // FILE: mod_modular_vanilla/hooks/entity/tactical/actor.nut
    {
        en = "Suffered an injury"
        ru = "Получил травму"
    }
    {
        // this.Tactical.EventLog.logEx(this.Const.UI.getColorizedEntityName(this) + " is reborn by the power of the Lorekeeper!");
        mode = "pattern"
        en = "<actor:str_tag> is reborn by the power of the Lorekeeper!"
        ru = "<actor> возрождается благодаря силе 'Хранителя знаний'!"
    }
    {
        // this.Tactical.EventLog.logEx(this.Const.UI.getColorizedEntityName(this) + " has nine lives!");
        mode = "pattern"
        en = "<actor:str_tag> has nine lives!"
        ru = "<actor> выживает, благодаря навыку 'Девять жизней'!"
    }
    {
        // this.Tactical.EventLog.logEx(this.Const.UI.getColorizedEntityName(this) + "\'s armor is hit for [b]" + this.Math.floor(_hitInfo.DamageArmor) + "[/b] damage");
        mode = "pattern"
        en = "<actor:str_tag>'s armor is hit for [b]<damage:int>[/b] damage"
        ru = "[color=#333333]Броня[/color] персонажа <actor> получает [color=#333333]<damage>[/color] урона."
    }
    {
        // this.Tactical.EventLog.logEx(this.Const.UI.getColorizedEntityName(this) + "\'s " + this.Const.Strings.BodyPartName[_hitInfo.BodyPart] + " is hit for [b]" + this.Math.floor(damage) + "[/b] damage");
        mode = "pattern"
        en = "<actor:str_tag>'s <part:str> is hit for [b]<damage:int>[/b] damage"
        ru = "[color=#333333]<part>[/color] персонажа <actor> получает [color=#333333]<damage>[/color] урона."
    }
    {
        // this.Tactical.EventLog.logEx(this.Const.UI.getColorizedEntityName(this) + "\'s " + this.Const.Strings.BodyPartName[_hitInfo.BodyPart] + " is hit for [b]" + this.Math.floor(damage) + "[/b] damage and suffers " + injury.getNameOnly() + "!");
        mode = "pattern"
        en = "<actor:str_tag>'s <part:str> is hit for [b]<damage:int>[/b] damage and suffers <injury:str>!"
        ru = "[color=#333333]<part>[/color] персонажа <actor> получает [color=#333333]<damage>[/color] урона.\n\r<actor> получает травму [color=#333333]<injury>[/color]!"
    }
    {
        // this.Tactical.EventLog.logEx(this.Const.UI.getColorizedEntityName(this) + " has rallied");
        mode = "pattern"
        en = "<actor:str_tag> has rallied"
        ru = "<actor> был воодушевлён"
    }
    // FILE: mod_modular_vanilla/hooks/items/armor/named/named_armor.nut
    // en = "Condition"
    // FILE: mod_modular_vanilla/hooks/items/helmets/named/named_helmet.nut
    // en = "Armor"
    // en = "Vision"
    // FILE: mod_modular_vanilla/hooks/items/weapons/named/named_weapon.nut
    // en = "Ammo"
    // FILE: mod_modular_vanilla/hooks/skills/actives/fire_mortar_skill.nut
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + " fires a shell high in the air");
        mode = "pattern"
        en = "<actor:str_tag> fires a shell high in the air"
        ru = "<actor> выстреливает снаряд высоко в небеса"
    }
    // FILE: mod_modular_vanilla/hooks/skills/actives/lightning_storm_skill.nut
    {
        en = "Lightning strikes the battlefield"
        ru = "Молния сотрясает поле боя"
    }
    // FILE: mod_modular_vanilla/hooks/skills/skill.nut
    {
        // this.Tactical.EventLog.logEx(this.Const.UI.getColorizedEntityName(_attackInfo.User) + " uses " + this.getName() + " and the shot goes astray and hits " + this.Const.UI.getColorizedEntityName(_attackInfo.Target) + " (Chance: " + _attackInfo.ChanceToHit + ", Rolled: " + _attackInfo.Roll + ")");
        mode = "pattern"
        en = "<actor:str_tag> uses <skill:str> and the shot goes astray and hits <target:str_tag> (Chance: <chance:int>, Rolled: <roll:int>)"
        ru = "<actor> использует умение '<skill>', но промахивается мимо цели, и ненароком попадает по персонажу <target> (шанс: <chance>, выпало: <roll>)."
    }
    {
        // this.Tactical.EventLog.logEx(this.Const.UI.getColorizedEntityName(_attackInfo.User) + " uses " + this.getName() + " and the shot goes astray and misses " + this.Const.UI.getColorizedEntityName(_attackInfo.Target) + " (Chance: " + _attackInfo.ChanceToHit + ", Rolled: " + _attackInfo.Roll + ")");
        mode = "pattern"
        en = "<actor:str_tag> uses <skill:str> and the shot goes astray and misses <target:str_tag> (Chance: <chance:int>, Rolled: <roll:int>)"
        ru = "<actor> использует умение '<skill>', но промахивается и мимо цели, и мимо персонажа <target> (шанс: <chance>, выпало: <roll>)."
    }
    {
        // this.Tactical.EventLog.logEx(this.Const.UI.getColorizedEntityName(_attackInfo.User) + " uses " + this.getName() + " and the shot goes astray and hits " + this.Const.UI.getColorizedEntityName(_attackInfo.Target));
        mode = "pattern"
        en = "<actor:str_tag> uses <skill:str> and the shot goes astray and hits <target:str_tag>"
        ru = "<actor> использует умение '<skill>', но промахивается мимо цели, и ненароком попадает по персонажу <target>."
    }
    {
        // this.Tactical.EventLog.logEx(this.Const.UI.getColorizedEntityName(_attackInfo.User) + " uses " + this.getName() + " and hits " + this.Const.UI.getColorizedEntityName(_attackInfo.Target) + " (Chance: " + _attackInfo.ChanceToHit + ", Rolled: " + _attackInfo.Roll + ")");
        mode = "pattern"
        en = "<actor:str_tag> uses <skill:str> and hits <target:str_tag> (Chance: <chance:int>, Rolled: <roll:int>)"
        ru = "<actor>, используя умение '<skill>', попадает по персонажу <target> (шанс: <chance>, выпало: <roll>)."
    }
    {
        // this.Tactical.EventLog.logEx(this.Const.UI.getColorizedEntityName(_attackInfo.User) + " uses " + this.getName() + " and misses " + this.Const.UI.getColorizedEntityName(_attackInfo.Target) + " (Chance: " + _attackInfo.ChanceToHit + ", Rolled: " + _attackInfo.Roll + ")");
        mode = "pattern"
        en = "<actor:str_tag> uses <skill:str> and misses <target:str_tag> (Chance: <chance:int>, Rolled: <roll:int>)"
        ru = "<actor>, используя умение '<skill>', промахивается по персонажу <target> (шанс: <chance>, выпало: <roll>)."
    }
    {
        // this.Tactical.EventLog.logEx(this.Const.UI.getColorizedEntityName(_attackInfo.User) + " uses " + this.getName() + " and hits " + this.Const.UI.getColorizedEntityName(_attackInfo.Target));
        mode = "pattern"
        en = "<actor:str_tag> uses <skill:str> and hits <target:str_tag>"
        ru = "<actor>, используя умение '<skill>', попадает по персонажу <target>."
    }
    // FILE: mod_modular_vanilla/hooks/ui/screens/character/character_screen.nut
    {
        en = "Source Item is not changable in battle."
        ru = "Предмет, который вы берёте, нельзя сменить в бою."
    }
    {
        en = "Destination Item is not changable in battle."
        ru = "Предмет, на место которого вы кладёте, нельзя сменить в бою."
    }
    // FILE: mod_modular_vanilla/hooks/skills/actives/assault_skill.nut
    // en = "Name"
    // FILE: mod_modular_vanilla/mod_conflicts.nut
    // Shown as the game quits, before any translation is loaded
    // en = "Better Combat Log is incompatible with Modular Vanilla as it overwrites actor.checkMorale and breaks Modular Vanilla functionality. For a compatible mod that shows morale checks in the combat log use MoraleCheck Log by UnauthorizedShell from https://www.nexusmods.com/battlebrothers/mods/663"
    // FILE: scripts/!mods_preload/mod_modular_vanilla.nut
    // en = "Modular Vanilla"
]
::Rosetta.add(rosetta, pairs);
// Later versions leave it to the game
::Rosetta.add(rosetta, "<0.9.4", [
    // FILE: mod_modular_vanilla/hooks/skills/actives/explode_skill.nut
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + " explodes into shrapnel of bone!");
        mode = "pattern"
        en = "<actor:str_tag> explodes into shrapnel of bone!"
        ru = "<actor> разорван в клочья!"
    }
]);
