local rosetta = {
    mod = {id = "mod_stupid_game", version = "0.3.0"}
    author = "hackflow"
    lang = "ru"
    min_rosetta = "0.5.0"
}

if (!("Rosetta" in getroottable())) return;
if ("checkVersion" in ::Rosetta) { if (!::Rosetta.checkVersion(rosetta)) return }
else if (::Hooks.SQClass.ModVersion(::Rosetta.Version) < ::Hooks.SQClass.ModVersion(rosetta.min_rosetta)) return;

local pairs = [
    // FILE: scripts/!mods_preload/mod_stupid_game.nut
    // en = "Stupid Game"
    {
        en = "You are getting better"
        ru = "Вы исправляетесь"
    }
    // FILE: scripts/skills/traits/sg_tempered_trait.nut
    {
        en = "Tempered"
        ru = "Закалённый"
    }
    {
        en = "Things this character went through would have broken anyone else. They made him."
        ru = "То, через что прошёл этот человек, сломало бы любого другого. А его закалило."
    }
    {
        // row("ambition_tooltip", (new.find(_key) != null ? green("New! ") : "") + _reason);
        mode = "pattern"
        en = "<open:tag>New! <close:tag><reason:str>"
        ru = "<open>Новое! <close><reason:t>"
    }
    {
        // return " on day " + flags.get(sg.Flag + _key);
        mode = "pattern"
        en = " on day <day:int>"
        ru = " на <day>-й день"
    }
    // en = "bravery"
    // en = "morale"
    {
        en = "No morale check upon allies dying"
        ru = "При гибели соратников не происходит проверки боевого духа"
    }
    {
        en = "No morale check upon losing hitpoints"
        ru = "При потере здоровья не происходит проверки боевого духа"
    }
    // en = "fatigue"
    // en = "health"
    {
        en = "Not affected by fresh injuries"
        ru = "Ранения, полученные в текущем бою, на него не действуют"
    }
    {
        // local next = rank < sg.CultistMax ? format(", next rank for %d", 5 + rank) : "";
        mode = "pattern"
        en = ", next rank for <kills:int>"
        ru = ", следующий ранг — за <kills>"
    }
    // en = "Cultist"
    {
        // add("Cultist", format("Killed %d+ in a single battle%s", 4 + rank, next), cultistEffects);
        mode = "pattern"
        en = "Killed <kills:int>+ in a single battle<next:str>"
        ru = "<kills>+ убийств за один бой<next:t>"
    }
    // en = "Endurance"
    {
        // add("Endurance", "Survived with no armor left and a quarter of health" + day("Endurance"),
        mode = "pattern"
        en = "Survived with no armor left and a quarter of health<day:str>"
        ru = "Выжил без брони и с четвертью здоровья<day:t>"
    }
    {
        en = "Gains 5% damage reduction with every hit taken, up to 25%"
        ru = "Каждый полученный удар снижает урон на 5%, вплоть до 25%"
    }
    // en = "Quickness"
    {
        en = "Killed a hundred, two per battle"
        ru = "Сотня убитых, по двое за бой"
    }
    {
        en = "Regains 1 Action Point upon killing an enemy on his turn"
        ru = "Убив противника в свой ход, восстанавливает 1 ОД"
    }
    // en = "Resolve"
    {
        // add("Resolve", "Survived a battle where half the company fell" + day("Resolve"),
        mode = "pattern"
        en = "Survived a battle where half the company fell<day:str>"
        ru = "Выжил в бою, где полегла половина отряда<day:t>"
    }
    {
        en = "Re-rolls every failed morale check"
        ru = "Проваленная проверка боевого духа перебрасывается"
    }
    // en = "level"
    {
        en = "Got an extra level up"
        ru = "Получил лишний уровень"
    }
    // en = "Mad"
    {
        // add("Mad", "One of the last two standing" + day("Mad"),
        mode = "pattern"
        en = "One of the last two standing<day:str>"
        ru = "Один из двоих, кто устоял<day:t>"
    }
    // en = "special"
    {
        // [["special", green("+5") + " to all attributes"], ["morale", "Immune to mental attacks"]]);
        mode = "pattern"
        en = "<bonus:val_tag> to all attributes"
        ru = "<bonus> ко всем характеристикам"
    }
    {
        en = "Immune to mental attacks"
        ru = "Невосприимчив к умениям, воздействующим на разум"
    }
    {
        // add("TeamPlayer", "Killed two brothers in one battle" + day("TeamPlayer"),
        mode = "pattern"
        en = "Killed two brothers in one battle<day:str>"
        ru = "Убил двух своих в одном бою<day:t>"
    }
    {
        en = "50% lower chance to inflict friendly fire"
        ru = "На 50% меньше шанс попасть по своим"
    }
    // en = "Finger"
    {
        // add("Finger", "Lost a finger" + day("Finger"), [["melee_defense", green("+5") + " Melee Defense"]]);
        mode = "pattern"
        en = "Lost a finger<day:str>"
        ru = "Лишился пальца<day:t>"
    }
    // en = "Ear"
    {
        // add("Ear", "Lost an ear" + day("Ear"), [["ranged_defense", green("+5") + " Ranged Defense"]]);
        mode = "pattern"
        en = "Lost an ear<day:str>"
        ru = "Лишился уха<day:t>"
    }
    // en = "Hitpoints"
    // en = "Bravery"
    // en = "Stamina"
    // en = "Initiative"
    // FILE: stupid_game/tempered.nut
    // en = "sg."
]
::Rosetta.add(rosetta, pairs);
