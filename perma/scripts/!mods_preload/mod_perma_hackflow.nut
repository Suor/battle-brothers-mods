local def = ::PermaHackflow <- {
    ID = "mod_perma_hackflow"
    Name = "Hackflows's Permanent Injuries"
    Version = "2.0.4"
    Updates = {
        nexus = "https://www.nexusmods.com/battlebrothers/mods/855"
        github = "https://github.com/Suor/battle-brothers-mods/tree/master/perma"
        tagPrefix = "perma-"
    }
}

::include("perma_hackflow/rosetta_ru");

local mod = def.mh <- ::Hooks.register(def.ID, def.Version, def.Name);
// Hardened and Legends replace asset_manager.restoreEquipment() wholesale, we wrap it on top
mod.queue(">mod_reforged", ">mod_hardened", ">mod_legends", function () {
    foreach (file in ::IO.enumerateFiles("perma_hackflow/hooks")) ::include(file);

    // Legends have this already
    if (!::Hooks.hasMod("mod_legends")) {
        ::Const.Injury.Permanent.push({
            ID = "injury.missing_hand",
            Script = "injury_permanent/missing_hand_injury"
        })
    }

    local function isNull(_obj) {
        return _obj == null || (_obj instanceof ::WeakTableRef && _obj.isNull());
    }

    mod.hook("scripts/items/item_container", function (q) {
        q.onShieldHit = @(__original) function (_attacker, _skill) {
            __original(_attacker, _skill);

            // Attacker dropping weapon
            if (!isNull(_attacker) && _attacker.getSkills().hasSkill("injury.missing_finger")) {
                local main = _attacker.getItems().getItemAtSlot(::Const.ItemSlot.Mainhand);
                if (main && main.m.Condition > 0 && main.m.BlockedSlotType == ::Const.ItemSlot.Offhand
                    && ::Math.rand(1, 10) == 1)
                {
                    ::Tactical.EventLog.logEx(
                        ::Const.UI.getColorizedEntityName(_attacker) + "'s weapon slips from his fingers");
                    main.drop();
                }
            }

            // Defender dropping shield
            local actor = getActor();
            if (isNull(actor)) return;
            foreach (item in m.Items[::Const.ItemSlot.Offhand]) {
                if (item == null || item == -1 || item.isGarbage() || item.m.Condition == 0) continue;

                if (actor.getSkills().hasSkill("injury.missing_finger") && ::Math.rand(1, 5) == 1) {
                    ::Tactical.EventLog.logEx(
                        ::Const.UI.getColorizedEntityName(actor) + "'s shield slips from his fingers");
                    item.drop();
                }
            }
        }
    })

    // A cross in place of a shield in the slot of the lost hand
    ::Hooks.registerJS("ui/mods/perma/no_hand.js");
    mod.hook("scripts/ui/global/data_helper", function (q) {
        q.convertEntityToUIData = @(__original) function (_entity, _activeEntity) {
            local result = __original(_entity, _activeEntity);
            result.perma_noHand <- _entity.getSkills().hasSkill("injury.missing_hand");
            return result;
        }
    })

    mod.hook("scripts/skills/special/double_grip", function (q) {
        q.getName = @(__original) function () {
            local actor = !isNull(getContainer()) ? getContainer().getActor() : null;
            if (isNull(actor) || !actor.getSkills().hasSkill("injury.missing_hand"))
                return __original();

            local name = __original();
            local pos = name.find(" (");
            return "Stub Bonus" + (pos ? name.slice(pos) : "");
        }
    })
})
