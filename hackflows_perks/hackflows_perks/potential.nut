local Text = ::std.Text, Str = ::std.Str;
local reforged = ::Hooks.hasMod("mod_reforged");

local realizedReforged = [
    "Refund all spent Perk Points."
    "Gain " + Text.positive("+1") + " Perk Point."
    "Gain " + Text.positive("1") + " random Shared Perk Group."
    "Gain " + Text.positive("2") + " random Weapon Perk Groups."
];
local realizedVanilla = [
    "Gain " + Text.positive("+1") + " Perk Point."
];
local stages = [
    {
        Name = "Promised Potential"
        Fluff = "The Captain said he\'d take a gamble on you, but you\'d better not disappoint!"
        Next = [
            "Upon reaching level 5, this perk has a " + Text.positive("80%") + " chance of being replaced with [b]Promising Potential[/b] which will increase all attributes by " + Text.positive(reforged ? "+3" : "+2") + ", and can be upgraded further at levels 8 and 11.",
            reforged ? "If unsuccessful, this perk is replaced by [Failed Potential|Perk+perk_rf_failed_potential] which does nothing."
                     : "If unsuccessful, this perk does nothing."
        ]
        Footer = Text.negative(reforged ? "This perk cannot be picked after you have spent a perk point elsewhere. This perk cannot be refunded."
                                        : "This perk cannot be picked after you have spent a perk point elsewhere.")
    }
    {
        Name = "Promising Potential"
        Fluff = "You turned out to be promising, but you\'d better not disappoint!"
        Passive = ["Increase all attributes by " + Text.positive(reforged ? "+3" : "+2") + "."]
        Next = [
            "Upon reaching level 8, this perk has a " + Text.positive("60%") + " chance of being replaced with [b]Rising Potential[/b] which will increase this character\'s salary by " + Text.negative("50%") + ", increase all attributes by " + Text.positive(reforged ? "+4" : "+3")
                + (reforged ? ", cure a permanent injury or, if none, unlock a new weapon perk group,"
                              + " and can be upgraded further at lvl 11"
                            : ", cure a permanent injury or remove a bad trait, and can be upgraded further at level 11."),
            "If unsuccessful, this perk stops progressing."
        ]
    }
    {
        Name = "Rising Potential"
        Fluff = "Your potential is rising, but you\'d better not disappoint!"
        Passive = ["Increase all attributes by " + Text.positive(reforged ? "+7" : "+5") + "."]
        Wage = ["Require " + Text.negative("50%") + " more daily wage."]
        OneTime = [
            reforged ? "Cure a random permanent injury or, if none, gain " + Text.positive("1")
                           + " random Weapon Perk Group."
                     : "Cure a random permanent injury or lose a random bad trait."
        ]
        Next = [
            "Upon reaching level 11, this perk has a " + Text.positive("50%") + " chance of being replaced with [b]Realized Potential[/b] which will increase this character\'s salary by " + Text.negative("50%") + ", increase all attributes by " + Text.positive("+5")
                + (reforged ? ", unlock new perk groups and refund all perk points, including the one spent on this perk."
                            : " and grant a perk point."),
            "If unsuccessful, this perk stops progressing."
        ]
    }
    {
        Name = "Realized Potential"
        Fluff = "From bones to brawn! This character has truly come a long way. Who was once a dreg of society is now a full-fledged mercenary."
        Passive = ["Increase all attributes by " + Text.positive(reforged ? "+12" : "+10") + "."]
        Wage = ["Require " + Text.negative("100%") + " more daily wage."]
        OneTime = reforged ? realizedReforged : realizedVanilla
    }
]
local failFluff = "This character looked promising, but either due to bad luck or simply lack of talent, they have not fulfilled the potential you thought they had.";
// Vanilla doesn't speak of refunds, not even for Student, which the potion keeps too
local refundFooter = reforged ? Text.negative("This perk cannot be refunded.") : null;

// A failed stage keeps its passive bonus only
local function describe(_stage, _failed) {
    local stage = stages[_stage];
    local ret = {
        Fluff = _failed ? failFluff : stage.Fluff
        Footer = !_failed && "Footer" in stage ? stage.Footer : refundFooter
    }
    if ("Passive" in stage) ret.Passive <- stage.Passive;
    if ("Wage" in stage) ret.Wage <- stage.Wage;
    if (!_failed && "OneTime" in stage) ret.OneTime <- stage.OneTime;
    if (!_failed && "Next" in stage) ret.Next <- stage.Next;
    return ret;
}

local function vanillaDesc(_info, _extra = []) {
    local _ = "Rosetta" in getroottable() ? ::Rosetta._ : @(s) s;
    local parts = [_(_info.Fluff)];
    local items = [];
    if ("Passive" in _info) items.extend(_info.Passive);
    if ("OneTime" in _info) items.extend(_info.OneTime);
    items.extend(_extra);
    if ("Wage" in _info) items.extend(_info.Wage);
    if (items.len() > 0) parts.push(Str.join("\n", items.map(@(l) "• " + _(l))));
    if ("Next" in _info) parts.push(Str.join(" ", _info.Next.map(_)));
    if (_info.Footer != null) parts.push(_(_info.Footer));
    return Str.join("\n\n", parts);
}

local setDescription = "UPD" in getroottable() ? ::UPD.setDescription
    : function (_perkID, _stringsKey, _description) {
        ::Const.Perks.findById(_perkID).Tooltip = _description;
    }

local function reforgedDesc(_info) {
    local effects = [];
    local passive = [];
    if ("Passive" in _info) passive.extend(_info.Passive);
    if ("Wage" in _info) passive.extend(_info.Wage);
    if (passive.len() > 0) effects.push({Type = ::UPD.EffectType.Passive, Description = passive});
    local oneTime = [];
    if ("OneTime" in _info) oneTime.extend(_info.OneTime);
    if ("Next" in _info) oneTime.extend(_info.Next);
    if (oneTime.len() > 0) effects.push({Type = ::UPD.EffectType.OneTimeEffect, Description = oneTime});
    return ::Reforged.Mod.Tooltips.parseString(::UPD.getDescription({
        Fluff = _info.Fluff
        Effects = effects
        Footer = _info.Footer
    }));
}

foreach (stage, def in stages) {
    foreach (failed in [false true]) {
        if (stage == 3 && failed) continue; // no such thing
        local suffix = failed ? "_fail" : "";
        local info = describe(stage, failed);
        local perk = {
            ID = "perk.hackflows.potential_" + stage + suffix
            Script = "scripts/skills/perks/perk_hackflows_potential"
            Name = def.Name + (failed ? " (Failed)" : "")
            Tooltip = reforged ? "..." : vanillaDesc(info)
            Icon = "hackflows_perks/potential_" + stage + suffix + ".png"
            IconDisabled = "hackflows_perks/potential_sw.png"
        }
        if (!reforged) {
            perk.Row <- 0;
            perk.Unlocks <- 0;
        }
        ::Const.Perks.LookupMap[perk.ID] <- perk;
        perk.Fluff <- info.Fluff;

        if (reforged) {
            setDescription(perk.ID, null, stage == 0 && failed
                ? ::Const.Strings.PerkDescription.RF_FailedPotential : reforgedDesc(info));
        }
    }
}
if (!reforged) {
    // A bro's own description, with what his Potential did for him in the list
    ::HackflowsPerks.potentialDesc <- function (_id, _extra) {
        local suffix = _id.slice("perk.hackflows.potential_".len());
        return vanillaDesc(describe(suffix.slice(0, 1).tointeger(), suffix.len() > 1), _extra);
    }
    return;
}

local pp = ::Const.Perks.LookupMap["perk.rf_promised_potential"];
pp.Icon = "hackflows_perks/potential_0.png"
pp.IconDisabled = "hackflows_perks/potential_sw.png"
pp.Fluff <- stages[0].Fluff;
// TODO: update perk refs
setDescription(pp.ID, "RF_PromisedPotential", reforgedDesc(describe(0, false)));

// Replace Promised Potential with our thing
// NOTE: we keep failed and realised potentials as well as graded stuff as is to not mess
//       with proper migration
::HackflowsPerks.mh.hook("scripts/skills/perks/perk_rf_promised_potential", function (q) {
    q.onAdded = @() function () {
        local actor = getContainer().getActor();
        local skills = actor.getSkills();

        local hackflows_pot = ::new("scripts/skills/perks/perk_hackflows_potential");
        // Need to add perk to tree before adding to bro so that if perk is upgraded
        // it could be replaced correctly
        actor.getPerkTree().addPerk(hackflows_pot.getID());
        skills.add(hackflows_pot);

        actor.getPerkTree().removePerk(getID());
        removeSelf();

        // When loading game player's level will be always 1, so will need to sync it later
        ::Time.scheduleEvent(::TimeUnit.Real, 200, function (_tag) {
            hackflows_pot._syncLevel();
        }, null);
    }
})
