::VAP <- {
    ID = "mod_vap"
    Name = "Veteran Attrs and Perks"
    Version = "2.1.0"
};

local mod = ::VAP.mh <- ::Hooks.register(::VAP.ID, ::VAP.Version, ::VAP.Name);
mod.require("mod_msu >= 1.2.6");
mod.queue(">mod_msu", function() {
    ::VAP.Mod <- ::MSU.Class.Mod(::VAP.ID, ::VAP.Version, ::VAP.Name);

    // pages
    local page = ::VAP.Mod.ModSettings.addPage("General");

    // helpers
    local function add(elem) {
        page.addElement(elem);
        elem.Data.NewCampaign <- true;
        return elem;
    }
    local function safeToInteger(n) {
        try {
            return n.tointeger();
        } catch (err) {
            this.logWarning("vap: ERROR failed to convert to number: " + n);
            return 0;
        }
    }

    local talentDiv = add(::MSU.Class.RangeSetting("TalentDiv", 3, 2, 5, 1, "Talent Divisor"));
    talentDiv.setDescription("Non-veterans get 0.5 per level per star on average. "
                           + "Veterans will get this times less.");
    ::VAP.getTalentValue <- function () {
        return 0.5 / talentDiv.getValue();
    }

    add(::MSU.Class.SettingsDivider("Div1"));

    // perks
    local perksMode = add(::MSU.Class.EnumSetting(
        "PerksMode", "preset", ["none" "preset" "every nth"], "Perks Mode"));
    add(::MSU.Class.SettingsSpacer("PerksSpacer", "35rem", "8rem"));
    local perksPreset = add(::MSU.Class.StringSetting("PerksPreset", "13, 16, 20, 25, 31",
        "Give a perk on these levels", "Level numbers separated by space or comma"));
    local perksNth = add(::MSU.Class.RangeSetting("PerksNth", 2, 1, 10, 1, "Every Nth Level",
        "Starting from but not including 11"));

    if (::Hooks.hasMod("mod_ultrabros")) {
        foreach(setting in [perksMode, perksPreset, perksNth])
            setting.lock("This is overtaken by Ultra Bros");
    }

    ::VAP.getGivePerk <- function () {
        local mode = perksMode.getValue();
        if (mode == "none") {
            this.logInfo("vap: perks " + mode);
            return @(l) false;
        }
        if (mode == "preset") {
            local preset = perksPreset.getValue();
            this.logInfo("vap: perks " + mode + " " + preset);
            local levels_ = split(preset, ", ");
            local levels = levels_.map(safeToInteger);
            return @(l) levels.find(l) != null;
        }
        if (mode == "every nth") {
            local n = safeToInteger(perksNth.getValue());
            this.logInfo("vap: perks " + mode + " " + n);
            local afterLevel = 11;
            return @(l) l > afterLevel && (l - afterLevel) % n == 0;
        }
        this.logWarning("vap: ERROR unknown perk mode: " + mode);
        return @(l) false;
    }

  // Older code or The Meat of it
  mod.hook("scripts/entity/tactical/player", function(q) {
    // Give rolls of 2 on veteran levels to attrs with talents sometimes
    q.getAttributeLevelUpValues = @(__original) function() {
      // only do this once, also filled in already for non-veteran levels
      if(m.Attributes[0].len() == 0) {
          // this.logInfo("vap: extra attrs values " + obj.getName());

          local talentValue = ::VAP.getTalentValue();
          local extra = function(t, bonus = 0) {
            local chance = talentValue * 2 * t * (1 + bonus) * 100;
            return Math.rand(0, chance + 99) / 100;
          }
          for (local i = 0; i < Const.Attributes.COUNT; i++) {
            local bonus = i == Const.Attributes.Initiative ? 0.5 : 0;
            this.m.Attributes[i].insert(0, 1 + extra(m.Talents[i], bonus));
          }
      }
      return __original()
    }

    // Add an extra perk point for each odd level
    q.updateLevel = @(__original) function() {
      // this.logInfo("vap: update level for " + this.getName());
      local level = m.Level;
      __original();
      this.addExtraPerks(level);
    }

    // Perks are added manually there, breaking the abstraction
    q.onHired = @(__original) function() {
      // this.logInfo("vap: hired " + this.getName());
      __original();
      this.addExtraPerks(1);
    }

    q.addExtraPerks <- function(level) {
      if (level >= m.Level) return;

      // this.logInfo("vap: Leveling up " + this.getName() + " from " + level + " to " + m.Level);
      // give a perk point for certain levels
      local givePerk = ::VAP.getGivePerk();
      for (; ++level <= m.Level;) {
        // this.logInfo("vap: givePerk(" + level + ") = " + givePerk(level));
        if (givePerk(level)) m.PerkPoints++;
      }
    }
  });

  // Need to hook this too since perks are added there too,
  // breaking updateLevel() abstraction
  mod.hookTree("scripts/scenarios/world/starting_scenario", function(q) {
    // this.logInfo("vap: hook starting_scenario");

    q.onSpawnAssets = @(__original) function () {
      __original();
      local roster = World.getPlayerRoster().getAll();
      foreach (bro in roster) bro.addExtraPerks(1);
    }
  });
});
