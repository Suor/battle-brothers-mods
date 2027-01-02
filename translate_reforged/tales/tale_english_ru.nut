// mode: campaign seed=bbtest-battle fresh=0
// mods: mod_translate_reforged@dev mod_hackflows_translations@dev mod_rosetta@dev stdlib@dev
//       mod_reforged[default]==0.10.1
// langs: ru

// What's left of English in a text after tags, links' digits, %vars%, names of keys and of code,
// and the game's own placeholder
local markup = regexp("\\[img\\][^\\[]*|\\[[^\\]]*\\]|<[^>]*>|%[A-Za-z_0-9]+%"
    + "|Reforged|Battle Brothers|CTRL|TODO|AIAgentFixes|onAnySkillExecutedFully|SPEECH_OFF%"
    + "|ctrl|rf_divider|gfx/[a-z_0-9/.]+");
local function strip(_s) {
    for (local m; (m = markup.search(_s)) != null;) _s = _s.slice(0, m.begin) + _s.slice(m.end);
    return _s;
}
// The English words left with some text around
local function english(_strs) {
    local re = regexp("[A-Za-z][A-Za-z]+"), ret = [];
    foreach (s in _strs) {
        s = strip(s);
        local m = re.search(s);
        if (m == null) continue;
        local part = s.slice(::Math.max(0, m.begin - 40), ::Math.min(s.len(), m.end + 40));
        if (ret.find(part) == null) ret.push(part);
    }
    ret.sort();
    return ret;
}
local function texts(_tooltip, _into) {
    if (_tooltip == null) return;
    foreach (e in _tooltip) {
        if ("text" in e) _into.push(e.text);
        if ("children" in e) texts(e.children, _into);
    }
}

test("names and descriptions of the perks are Russian", function (t) {
    local strs = [];
    foreach (id, def in ::Const.Perks.LookupMap) {
        local perk = ::Const.Perks.findById(id);
        strs.extend([perk.Name, perk.Tooltip]);
    }
    t.eq(english(strs), []);
});

// Scripts Reforged has added in a dir or hooks there
local function scripts(_dir) {
    local all = ::IO.enumerateFiles("scripts/" + _dir), hooks = "mod_reforged/hooks/";
    local hooked = ::IO.enumerateFiles(hooks + _dir).map(@(f) "scripts/" + f.slice(hooks.len()));
    return all.filter(@(_, f) f.find("abstract") == null
        // Needs a settlement on a map
        && f.find("raze_attached_location_contract") == null
        && (f.find("/rf_") != null || hooked.find(f) != null));
}
// What `_texts` gives for each script; many need a battle, a contract, a target for that
local function scan(t, _dir, _texts) {
    local strs = [], skipped = [];
    foreach (file in scripts(_dir)) {
        try { strs.extend(_texts(::new(file)).filter(@(_, s) typeof s == "string")); }
        catch (e) skipped.push(split(file, "/").top() + ": " + e);
    }
    ::logInfo("SCAN " + _dir + " texts=" + strs.len() + " skipped=" + skipped.len() + " "
        + ::std.Str.join("; ", skipped));
    t.eq(english(strs), []);
}
local function tooltip(_tooltip, _more = []) {
    local ret = clone _more;
    texts(::Rosetta.translateTooltip(_tooltip), ret);
    return ret;
}

test("tooltips of skills are Russian", function (t) {
    local bro = ::World.getPlayerRoster().getAll()[0];
    scan(t, "skills", function (_skill) {
        _skill.setContainer(bro.getSkills());
        return tooltip(_skill.getTooltip(), [_skill.getName()]);
    });
});

test("tooltips of items are Russian", function (t) {
    scan(t, "items", @(_item) tooltip(_item.getTooltip(), [_item.getName()]));
});

test("ambitions are Russian", function (t) {
    scan(t, "ambitions", @(_a) tooltip(_a.getButtonTooltip(), [
        _a.getButtonText(), _a.getUIText(), ::Rosetta._(_a.m.RewardTooltip),
        ::Rosetta._(_a.m.SuccessText), ::Rosetta._(_a.m.TooltipText)]));
});

test("scenarios are Russian", function (t) {
    scan(t, "scenarios", @(_s) [_s.getName(), _s.getDescription()].map(::Rosetta._));
});

test("blueprints are Russian", function (t) {
    scan(t, "crafting", @(_b) tooltip(_b.getTooltip(), [_b.getName()]));
});

test("followers are Russian", function (t) {
    scan(t, "retinue", @(_f) tooltip(_f.getTooltip(), [_f.getName(), _f.getDescription()]));
});

test("screens of events and contracts are Russian", function (t) {
    foreach (dir in ["events", "contracts"]) scan(t, dir, function (_event) {
        if ("createScreens" in _event) _event.createScreens();
        local ret = [];
        foreach (screen in _event.m.Screens) {
            ret.push(::Rosetta._(screen.Text));
            foreach (option in screen.Options) ret.push(::Rosetta._(option.Text));
        }
        return ret;
    });
});

// The event glues its picture and one of two random texts together when opened
test("draugr locations are entered in Russian", function (t) {
    local script = "scripts/events/events/location/rf_draugr_location_enter_event", ret = [];
    foreach (place in ["barrows", "crypt", "fane"]) for (local i = 0; i < 10; i++) {
        local event = ::new(script);
        event.m.LocationID = "location.rf_draugr_" + place;
        event.setScreen(event.getScreen("A"));
        ret.push(event.getUIContent()[0].text);
    }
    t.eq(english(ret), []);
});

test("names of entities and factions are Russian", function (t) {
    local strs = [];
    foreach (key in ["EntityName", "EntityNamePlural", "FactionName"])
        if (key in ::Const.Strings) strs.extend(::Const.Strings[key].map(::Rosetta._));
    t.eq(english(strs), []);
});

// "Много древних преторианцев", the game glues them in a location's tooltip and a combat dialog
test("groups of enemies are Russian", function (t) {
    local strs = [];
    foreach (num in ::Const.Strings.EngageEnemyNumbers)
        strs.extend(::Const.Strings.EntityNamePlural.map(@(name) ::Rosetta._(num + " " + name)));
    t.eq(english(strs), []);
    t.eq(::Rosetta._("Очень много Ancient Praetorians"), "Очень много древних преторианцев");
    t.eq(::Rosetta._("Много Wiederganger Orc Young"), "Много восставших молодых орков");
});

test("locations are Russian", function (t) {
    scan(t, "entity/world", @(_l) [_l.getName(), _l.getDescription()].map(::Rosetta._));
});

test("concepts are Russian", function (t) {
    local strs = [], skipped = [];
    local walk;
    // These need an ID of something in the world or in a battle
    local needy = ["Contract.Tooltip", "HitchanceOverlay.Label", "Faction", "EventActor",
        "HireScreen.DescriptionContainer"];
    walk = function (_table, _path) {
        foreach (key, value in _table) {
            local id = _path == "" ? key : _path + "." + key;
            if (typeof value == "table") { walk(value, id); continue; }
            if (needy.find(id) != null) continue;
            try {
                texts(::TooltipScreen.m.TooltipEvents.onQueryMSUTooltipData(
                    {modId = "mod_reforged", elementId = id, ExtraData = ""}), strs);
            } catch (e) skipped.push(id + ": " + e);
        }
    }
    walk(::MSU.System.Tooltips.Mods.mod_reforged, "");
    ::logInfo("SCAN concepts texts=" + strs.len() + " skipped=" + skipped.len() + " "
        + ::std.Str.join("; ", skipped));
    t.eq(english(strs), []);
});

test("settings are Russian", function (t) {
    local strs = [];
    foreach (page in ::MSU.System.ModSettings.Panels.mod_reforged.getUIData([]).pages) {
        strs.push(page.name);
        foreach (setting in page.settings) foreach (key in ["name", "description"])
            if (key in setting) strs.push(setting[key]);
        foreach (setting in page.settings) if ("labels" in setting) strs.extend(setting.labels);
    }
    t.eq(english(strs), []);
});

test("tooltips in a battle are Russian", function (t) {
    ::__english <- {strs = []};
    yield t.battle({spawn = "BanditRaiders", resources = 120, player = ::Tales.scripted([function (t) {
        local events = ::TooltipScreen.m.TooltipEvents;
        foreach (unit in ::Tactical.Entities.getAllInstancesAsArray()) {
            texts(events.onQueryEntityTooltipData(unit.getID(), true), ::__english.strs);
            if (!unit.isPlayerControlled()) continue;
            foreach (skill in unit.getSkills().queryActives())
                texts(events.onQuerySkillTooltipData(unit.getID(), skill.getID()), ::__english.strs);
        }
    }])});
    local strs = (delete ::__english).strs;
    ::logInfo("SCAN battle texts=" + strs.len());
    t.eq(english(strs), []);
});
