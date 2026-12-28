dofile(getenv("STDLIB_DIR") + "load.nut", true); // Also have some mocks, like Math

Math.rand <- @(a, b) ::std.rng.next(a, b);

::IO <- {
    function enumerateFiles(_prefix) {
        return []
        // if (this._files == null) this._files = dofile("tests/_files.nut");

        // foreach (name in this._files) {
        //     if (!Str.startswith(name, _prefix) || !Str.endswith(name, ".nut")) continue;
        //     yield name.slice(0, -4)
        // }
    }
}

// Game stuff
::Const.XP <- {
    MaxLevelWithPerkpoints = 11
}
// Game stuff
World <- {
    function getTime() {
        return {Days = 10}
    }
}

// Modern Hooks mocks
local mod = {
    function require(...) {}
    function conflictWith(...) {}
    function queue(...) {
        local func = vargv.pop();
        if (typeof func == "integer") func = vargv.pop();
        func();
    }
    function hook(_filename, _func) {
        _func({m = {PossibleSkills = []}}.setdelegate({_set = @(k,v) null}))
    }
    function hookTree(_filename, _func) {
        _func({m = {PossibleSkills = []}}.setdelegate({_set = @(k,v) null}))
    }
}
::Hooks <- {
    JSFiles = []
    QueueBucket = {VeryLate = 4}
    function register(_id, _version, _name) {return mod}
    function getMod(_id) {return mod}
    function hasMod(_id) {return true}
    function registerJS(_filename) {}
    function registerLateJS(_filename) {}
    function registerCSS(_filename) {}
}

// Mod hooks mocks
::mods_registerMod <- function (_id, _version, _name = null) {::Hooks.register(_id, _version, _name)}
::mods_getRegisteredMod <- function (name) {return false}
::mods_queue <- function (x, y, func) {
    func()
}
::mods_hookClass <- function (x, func) {
    func({});
}
::mods_hookExactClass <- function (x, func) {
    func({
        onShow = @() null
    })
}
::mods_hookChildren <- function (x, func) {
    func({})
}
::mods_hookBaseClass <- function (x, func) {
    func({})
}
::mods_hookDescendants <- function (x, func) {
    func({})
}
::mods_hookNewObject <- function (x, func) {
    func({})
}
::mods_addHook <- function(name, func) {
    func("some/parent", "some/parent/child", {})
}
::mods_registerCSS <- function(path) {}
::mods_registerJS <- function(path) {}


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
            Tooltips = {
                function setTooltips(_data) {}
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
    CustomTooltip = function (_func) {}
}
::MSU.System <- {
    Registry = {
        ModSourceDomain = {NexusMods = "NexusMods", GitHubTags = "GithubTags"}
    }
}

// AI behavior registry, mirrors MSU.AI.addBehavior: extends the Const.AI.Behavior tables.
::Const.AI <- {
    Behavior = {
        ID = {COUNT = 100}
        Name = []
        Order = {AttackDefault = 60, BoostStamina = 66, EngageMelee = 10,
            KeepSafe = 100, Recover = 48, Shieldwall = 30, ThrowBomb = 50}
        Score = {Attack = 100, Engage = 100, Rally = 130, Recover = 150, Shieldwall = 50, ThrowBomb = 100, Zero = 0}
    }
}
::MSU.AI <- {
    function addBehavior(_id, _name, _order, _score) {
        ::Const.AI.Behavior.ID[_id] <- ::Const.AI.Behavior.ID.COUNT;
        ::Const.AI.Behavior.ID.COUNT += 1;
        ::Const.AI.Behavior.Name.push(_name);
        ::Const.AI.Behavior.Order[_id] <- _order;
        ::Const.AI.Behavior.Score[_id] <- _score;
    }
}
