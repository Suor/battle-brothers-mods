local rosetta = {
    mod = {id = ::Bard.ID, version = ::Bard.Version}
    author = "hackflow"
    lang = "ru"
    min_rosetta = "0.6.0"
}

if (!("Rosetta" in getroottable())) return;
if ("checkVersion" in ::Rosetta) { if (!::Rosetta.checkVersion(rosetta)) return }
else if (::Hooks.SQClass.ModVersion(::Rosetta.Version)
    < ::Hooks.SQClass.ModVersion(rosetta.min_rosetta)) return;

local pairs = [
    // FILE: bard/hooks.nut
    {
        en = "Bard"
        ru = "Бард"
    }
    // FILE: scripts/!mods_preload/mod_bard.nut
    {
        en = "Proper Bard"
        ru = "Настоящий бард"
    }
    // FILE: scripts/skills/actives/bard_play_skill.nut
    // en = "[color=<::Const.UI.Color[_kind>Value<]>]<_text>[/color]"
    // en = "Positive"
    // en = "Negative"
    {
        en = "Play Lute"
        ru = "Игра на лютне"
    }
    {
        // this.m.Description = "Strike up a tune, easing the weariness of nearby allies"
        //     + " and lifting their spirits.";
        en = "Strike up a tune, easing the weariness of nearby allies and lifting their spirits."
        ru = "Затянуть мотив, который снимет усталость с ближайших союзников"
           + " и поднимет им настроение."
    }
    {
        // text = "Allies within " + p.Range + " tiles lose "
        //     + color(p.FatigueRelief, "Positive") + " Fatigue and gain "
        //     + color("+" + p.Resolve, "Positive") + " Resolve for " + p.Turns + " turns"});
        plural = "turns"
        en = "Allies within <range:int> tiles lose <fatigue:int_tag> Fatigue and gain <resolve:int_tag> Resolve for <turns:int> turns"
        n1 = "Союзники в радиусе <range> клеток теряют <fatigue> усталости"
           + " и получают <resolve> к решимости на <turns> ход"
        n2 = "Союзники в радиусе <range> клеток теряют <fatigue> усталости"
           + " и получают <resolve> к решимости на <turns> хода"
        n5 = "Союзники в радиусе <range> клеток теряют <fatigue> усталости"
           + " и получают <resolve> к решимости на <turns> ходов"
    }
    {
        en = "Can be used once a round"
        ru = "Можно использовать раз в раунд"
    }
    {
        // text = color("Can not be used because this character is engaged in melee",
        //     "Negative")});
        mode = "pattern"
        en = "<open:tag>Can not be used because this character is engaged in melee<close:tag>"
        ru = "<open>Нельзя использовать, пока персонаж вовлечён в ближний бой<close>"
    }
    // FILE: scripts/skills/effects/bard_song_effect.nut
    {
        en = "Bard's Song"
        ru = "Песня барда"
    }
    {
        // return "A tune still rings in this character's ears, lifting their spirits."
        //     + " It will last for "
        //     + this.m.TurnsLeft + " more turn(s).";
        plural = "turns"
        en = "A tune still rings in this character's ears, lifting their spirits. It will last for <turns:int> more turn(s)."
        n1 = "В ушах этого персонажа всё ещё звучит мелодия, и на душе у него веселее."
           + " Эффект спадёт через <turns> ход."
        n2 = "В ушах этого персонажа всё ещё звучит мелодия, и на душе у него веселее."
           + " Эффект спадёт через <turns> хода."
        n5 = "В ушах этого персонажа всё ещё звучит мелодия, и на душе у него веселее."
           + " Эффект спадёт через <turns> ходов."
    }
]
::Rosetta.add(rosetta, pairs);
