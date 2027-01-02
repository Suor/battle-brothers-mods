// Texts of Reforged that come to the screen past Rosetta, or are made of Russian and English parts
local mh = ::TranslateReforged.mh, _ = ::Rosetta._;
local Str = ::std.Str, Strings = ::Const.Strings;

// Reforged adds English titles to names, those of the game are already Russian
local titles = [["Al-", "Аль-"], ["Ibn ", "ибн "], ["Sir ", "Сэр "], ["Lord ", "Лорд "]];
local function retitleOne(_name) {
    foreach (pair in titles)
        if (Str.startswith(_name, pair[0])) return pair[1] + _(Str.cutprefix(_name, pair[0]));
    return _(_name);
}
local function retitle(_names) {
    return _names.map(@(name) Str.join(" ибн ", Str.split(" Ibn ", name).map(retitleOne)));
}
foreach (key in ["SouthernNamesLast", "SouthernOfficerTitles", "KnightNames"])
    Strings[key] = retitle(Strings[key]);
Strings.RF_KnightAnointedNames = Strings.KnightNames.map(@(n) Str.replace(n, "Сэр ", "Лорд "));

// Titles Reforged drops, being names of its entities and perks
::MSU.Array.removeByValue(Strings.BanditLeaderNames, "Разбойный барон");
::MSU.Array.removeByValue(Strings.SwordmasterTitles, "Фехтовальщик");

foreach (name in ["deliver_item", "escort_caravan"]) {
    mh.hook("scripts/contracts/contracts/" + name + "_contract", function (q) {
        q.RF_getOriginText = @(__original) function () {
            return "Куда: " + Str.cutprefix(__original(), "To ");
        }
    });
}

local getReachElement = ::Reforged.TacticalTooltip.getReachElement;
::Reforged.TacticalTooltip.getReachElement = function (_actor) {
    return Str.replace(getReachElement.call(this, _actor), " Unaffected<", " не влияет<");
}

mh.hook("scripts/skills/special/rf_direct_damage_limiter", function (q) {
    q.onQueryTooltip = @(__original) function (_skill, _tooltip) {
        __original(_skill, _tooltip);
        if (m.FullArmorIgnoreChance <= 0) return;
        foreach (entry in _tooltip) {
            if (entry.text.find("из которых") == null || entry.text.find("игнорирует броню") == null)
                continue;
            entry.text += " Шанс полностью проигнорировать броню: "
                + ::MSU.Text.colorPositive(m.FullArmorIgnoreChance + "%") + ".";
            return;
        }
    }
});

// It glues the text to the picture already there, pairs have the text alone
mh.hook("scripts/events/events/location/rf_draugr_location_enter_event", function (q) {
    q.create = @(__original) function () {
        __original();
        foreach (screen in m.Screens) {
            local start = screen.start;
            screen.start = function (_event) {
                local picture = Text;
                Text = "";
                start.call(this, _event);
                Text = picture + _(Text);
            }
        }
    }
});
