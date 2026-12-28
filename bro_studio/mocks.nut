// Provide this stubs to enable simple testing.
// Requires stdlib/tests/mocks.nut to be loaded first.

// Game stuff
logInfo <- function(s) {
    print(s + "\n")
}
logError <- function(s) {
    print("ERROR:" + s + "\n")
}
::Const.XP <- {
    MaxLevelWithPerkpoints = 11
}
::Const.Injury <- {
    Permanent = [
        {ID = "injury.missing_eye",   Script = "injury_permanent/missing_eye_injury"}
        {ID = "injury.missing_ear",   Script = "injury_permanent/missing_ear_injury"}
        {ID = "injury.broken_knee",   Script = "injury_permanent/broken_knee_injury"}
        {ID = "injury.missing_finger", Script = "injury_permanent/missing_finger_injury"}
    ]
}

// Modern Hooks mocks
local mod = {
    function require(...) {}
    function conflictWith(...) {}
    function queue(...) {
        local func = vargv.top();
        func();
    }
    function hook(_filename, _func) {
        _func({
            fillTalentValues = @() null
            setStartValuesEx = @() null
            onHired = @() null
            getHiringCost = @() null
            getDailyCost = @() null
            getAttributeLevelUpValues = @() null
            // LevelUpChanges
            updateLevel = @() null
            onSerialize = @() null
            onDeserialize = @() null
            convertEntityToUIData = @() null
            onQueryStatusEffectTooltipData = @() null
            setAttributeLevelUpValues = null
        })
    }
    function hookTree(_filename, _func) {
        _func({
            onSpawnAssets = @() null
        })
    }
}
::Hooks <- {
    JSFiles = []
    function register(_id, _version, _name) {return mod}
    function getMod(_id) {return mod}
    function hasMod(_id) {return true}
    function registerJS(_filename) {}
    function registerCSS(_filename) {}
}

// Mock MSU
local function makePage(name) {
    local settings = this;
    local page = {
        elements = []
        function addElement(elem) {
            this.elements.push(elem);
            settings.inputs[elem.Name] <- elem;
        }
    }
    this.pages.push(page);
    return page;
}
::Mocks <- {};
::Mocks.Input <- class {
    Name = null
    Value = null
    Description = ""
    Data = {}
    constructor (_id, ...) {
        this.Name = _id;
        this.Value = vargv.len() > 0 ? vargv[0] : null;
    }
    function addAfterChangeCallback(_callback) {}
    function setDescription(text) {this.Description = text}
    function lock(reason) {}
    function getValue() {return this.Value}
}
::MSU <- {};
::MSU.Class <- {
    function Mod(id, version, name) {
        return {
            ModSettings = {
                pages = []
                inputs = {}
                addPage = makePage
                function getSetting(name) {
                    return this.inputs[name];
                }
            }
            Registry = {
                function addModSource(_domain, _url, _opts = {}) {}
                function setUpdateSource(_domain) {}
            }
        }
    }
    RangeSetting = class extends ::Mocks.Input { Type = "Range" }
    BooleanSetting = class extends ::Mocks.Input { Type = "Boolean" }
    EnumSetting = class extends ::Mocks.Input { Type = "Enum" }
    StringSetting = class extends ::Mocks.Input { Type = "String" }
    SettingsTitle = class extends ::Mocks.Input { Type = "Title" }
    SettingsDivider = class extends ::Mocks.Input { Type = "Divider" }
    SettingsSpacer = class extends ::Mocks.Input { Type = "Spacer" }
}
::MSU.System <- {
    Registry = {
        ModSourceDomain = {NexusMods = "NexusMods", GitHubTags = "GithubTags"}
    }
}
