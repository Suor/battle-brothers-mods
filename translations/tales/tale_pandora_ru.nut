// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_pandoras_hobby mod_hackflows_translations@dev mod_rosetta@dev stdlib@dev
// langs: ru

// A named shield is its prefix, English, and a name from the game's list, Russian
test("a craftable named shield's name is translated", function (t) {
    foreach (kind, names in {
        lindwurm = ["Золотой Щит", "Линдвурмов Щит", "Чешуйчатый Щит", "Драконий Щит"],
        schrat = ["Живой Щит", "Вечнорастущий Щит", "Древесный Щит", "Лешачий Щит"]
    }) {
        local shield = ::new("scripts/items/shields/named/ph_named_craftable_" + kind + "_shield");
        t.eq(shield.m.PrefixList.map(function (p) {
            shield.setName(p + " Щит");
            return shield.getName();
        }), names, kind);
    }
});

test("a prefix is not translated by itself", function (t) {
    t.eq(["Lindwurm", "Schrat", "Lindwurm blood"].map(@(s) ::Rosetta.translate(s)),
         ["Lindwurm", "Schrat", "Lindwurm blood"]);
});

test("trainings unlocking a recipe are translated along with their roles", function (t) {
    local got = [], want = [], roles = ::PandorasHobby.Follower.ArchetypeStrings;
    foreach (tr in ::World.Retinue.m.PH_Trainers) {
        local name = tr.getName(), role = roles[tr.getArchetype()];
        got.push(::Rosetta.translate(name + " (" + role + "):"));
        want.push(::Rosetta.translate(name) + " (" + ::Rosetta.translate(role) + "):");
    }
    t.eq(got, want);
    t.eq(roles.map(@(r) ::Rosetta.translate("Advanced Potions (" + r + "):")), [
        "Сложные зелья (Посредник):", "Сложные зелья (Офицер):", "Сложные зелья (Лекарь):",
        "Сложные зелья (Обозный):", "Сложные зелья (Следопыт):"
    ]);
});
