local rosetta = {
    mod = {id = ::EliteFew.ID, version = ::EliteFew.Version}
    author = "hackflow"
    lang = "ru"
    min_rosetta = "0.6.0"
}

if (!("Rosetta" in getroottable())) return;
if ("checkVersion" in ::Rosetta) { if (!::Rosetta.checkVersion(rosetta)) return }
else if (::Hooks.SQClass.ModVersion(::Rosetta.Version) < ::Hooks.SQClass.ModVersion(rosetta.min_rosetta)) return;

local pairs = [
    // FILE: scripts/!mods_preload/z_elite_few.nut
    {
        en = "Elite Few - Master Bros"
        ru = "Отборные бойцы"
    }
    {
        en = "General"
        ru = "Общее"
    }
    {
        en = "none"
        ru = "нет"
    }
    {
        en = "all"
        ru = "все"
    }
    {
        en = "Master chance"
        ru = "Шанс на мастера"
    }
    {
        // "Usual bro has a chance of N in 100 to become a master, " +
        //     "somewhat more for better backgrounds." +
        // "\n\n[color=#222222]none[/color] - no new masters," +
        // "\n[color=#1e861e]1[/color] is for a normal game," +
        // "\n[color=#1e468f]2-5[/color] is skewing into fun > balance," +
        // "\n[color=#8f1e1e]10-20[/color] is close to cheating, also makes normal bros barely useful," +
        en = "Usual bro has a chance of N in 100 to become a master, somewhat more for better backgrounds.\n\n[color=#222222]none[/color] - no new masters,\n[color=#1e861e]1[/color] is for a normal game,\n[color=#1e468f]2-5[/color] is skewing into fun > balance,\n[color=#8f1e1e]10-20[/color] is close to cheating, also makes normal bros barely useful,\n[color=#8f1e1e]all[/color] - all bros are masters, for testing or cheating."
        ru = "Обычный боец окажется мастером с шансом N из 100, с хорошей предысторией шанс немного выше.\n\n[color=#222222]нет[/color] - новых мастеров не будет,\n[color=#1e861e]1[/color] - для обычной игры,\n[color=#1e468f]2-5[/color] - веселье важнее баланса,\n[color=#8f1e1e]10-20[/color] - почти жульничество, к тому же от обычных бойцов не будет толку,\n[color=#8f1e1e]все[/color] - мастерами будут все, для проверки или жульничества."
    }
    {
        en = "Event/contract chance"
        ru = "Шанс в событиях и контрактах"
    }
    {
        // "Same as the master chance, but for bros got from an event or a contract." +
        en = "Same as the master chance, but for bros got from an event or a contract.\n\n[color=#8f1e1e]all[/color] makes all event bros masters."
        ru = "То же, что шанс на мастера, но для бойцов из событий и контрактов.\n\n[color=#8f1e1e]все[/color] - все бойцы из событий будут мастерами."
    }
    {
        en = "Allow slaves"
        ru = "Мастера среди рабов"
    }
    {
        en = "Slaves will never be masters unless this is set"
        ru = "Пока это выключено, непрощённые никогда не становятся мастерами"
    }
    // en = "div1"
    {
        en = "Gameplay effects"
        ru = "Влияние на игру"
    }
    {
        en = "Adjust party strength"
        ru = "Учитывать в силе отряда"
    }
    {
        // "Increase party strength if you have master bros." +
        en = "Increase party strength if you have master bros. This affects enemy scaling, sending larger groups of enemies at you"
        ru = "Мастера увеличивают силу отряда. От неё зависят враги: они будут приходить большим числом"
    }
    {
        en = "Exclude dubious traits"
        ru = "Без сомнительных черт"
    }
    {
        en = "I.e. ones that not entirely negative like fat or impatient"
        ru = "То есть таких, что плохи не во всём, как 'Толстяк' или 'Непоседа'"
    }
    // en = "<info.locals[>this<]>"
    // FILE: scripts/skills/traits/master_trait.nut
    {
        en = "Master"
        ru = "Мастер"
    }
    {
        en = "This person is one of a kind, skilled in virtually everything."
        ru = "Второго такого не сыскать: почти любое дело спорится в руках."
    }
]
::Rosetta.add(rosetta, pairs);
