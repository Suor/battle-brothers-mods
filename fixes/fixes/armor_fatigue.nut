local mod = ::HackFixes.mh;

// Nimble and Poise show the total fatigue of armor worn
mod.queue(">mod_reforged", function () {
    local function getTotalArmorFat(_actor) {
        local items = _actor.getItems();
        local body = items.getItemAtSlot(::Const.ItemSlot.Body);
        local head = items.getItemAtSlot(::Const.ItemSlot.Head);

        local fat = 0;
        if (body != null) fat += body.getStaminaModifier();
        if (head != null) fat += head.getStaminaModifier();

        return ::Math.abs(fat);
    }
    local pushArmorFatLine = @(__original) function () {
        local ret = __original();
        local totalArmorFat = getTotalArmorFat(this.getContainer().getActor());
        if (totalArmorFat > 0) {
            ret.push({
                id = 108,
                type = "text",
                icon = "ui/icons/fatigue.png",
                text = format("Total fatigue of armor weared is %s",
                              ::HackFixes.Text.negative(totalArmorFat))
            })
        }
        return ret;
    }
    // Reforged shows the armor's weight itself since 0.9.3
    if (::Hooks.hasMod("mod_reforged") && ::MSU.SemVer.compareVersionWithOperator(::Reforged.Version, ">=", "0.9.3"))
        return;

    mod.hook("scripts/skills/perks/perk_nimble", function (q) {
        q.getTooltip = pushArmorFatLine;
    })

    if (!::Hooks.hasMod("mod_reforged")) return;

    mod.hook("scripts/skills/perks/perk_rf_poise", function (q) {
        q.getTooltip = pushArmorFatLine;
    })
})
