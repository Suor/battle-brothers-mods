local def = ::HackFixes <- {
    ID = "mod_fixes"
    Name = "Hackflow's Fixes"
    Version = "0.5.0"
    Updates = {
        nexus = "https://www.nexusmods.com/battlebrothers/mods/..."
        github = "https://github.com/Suor/battle-brothers-mods/tree/master/fixes"
        tagPrefix = "fixes-"
    }

    Corpses = []
    Items = []
}
local mod = def.mh <- ::Hooks.register(def.ID, def.Version, def.Name);
mod.queue(">mod_msu", function () {
    ::include("fixes/rosetta_ru");

    if (::Hooks.hasMod("mod_msu")) {
        def.msu <- ::MSU.Class.Mod(def.ID, def.Version, def.Name);

        local msd = ::MSU.System.Registry.ModSourceDomain, upd = def.Updates;
        // def.msu.Registry.addModSource(msd.NexusMods, upd.nexus);
        if ("GitHubTags" in msd) {
            def.msu.Registry.addModSource(msd.GitHubTags, upd.github, {Prefix = upd.tagPrefix});
            def.msu.Registry.setUpdateSource(msd.GitHubTags);
        }
    }

    // Includes
    // TODO: include heal_repair fixes

    local function isNull(_obj) {
        return _obj == null || (_obj instanceof ::WeakTableRef && _obj.isNull());
    }

    // Show how much ammo we are short of
    local function getAmmoRequired() {
        local roster = ::World.getPlayerRoster().getAll();
        local ammo = 0, d;
        foreach (bro in roster) {
            local items = bro.getItems().getAllItems();
            foreach (item in items) {
                if (!isKindOf(item, "ammo") && !isKindOf(item, "weapon")) continue;

                local d = item.getAmmoMax() - item.getAmmo();
                if (d <= 0) continue;
                ammo += d * item.getAmmoCost()
            }
        }
        return ammo.tointeger();
    }
    mod.hook("scripts/ui/screens/tooltip/tooltip_events", function (q) {
        q.general_queryUIElementTooltipData = @(__original)
            function (_entityId, _elementId, _elementOwner)
        {
            local ret = __original(_entityId, _elementId, _elementOwner);
            if (_elementId == "assets.Ammo") {
                local ammoReq = getAmmoRequired();
                if (ammoReq >= 1) {
                    ret.top().text += format("\n\nShort of %s ammo to refill.",
                                             ::std.Text.negative(ammoReq));
                }
            }
            return ret;
        }
    })

    // Show enemies immediately after game load.
    // Contributed by Darxo, refined by Enduriel.
    mod.hook("scripts/states/world_state", function (q) {
        q.onShow = @(__original) function () {
            __original();
            ::World.setPlayerPos(this.getPlayer().getPos())
            ::World.setPlayerVisionRadius(this.getPlayer().getVisionRadius())
        }
    })

    // The New Campaign screen remembers its settings across game restarts
    if ("msu" in def) {
        ::Hooks.registerJS("ui/mods/fixes/new_campaign.js");
        local keys = ["combatDifficulty", "economicDifficulty", "budgetDifficulty", "ironman", "explorationDifficulty",
            "lateGameCrisis", "permanentDestruction"];
        local restored = false;  // once a run: later shows keep what the player picked meanwhile
        mod.hook("scripts/ui/screens/menu/main_menu_screen", function (q) {
            q.showNewCampaignMenu = @(__original) function () {
                if (!restored && def.msu.PersistentData.hasFile("new_campaign")) {
                    restored = true;
                    getNewCampaignMenuModule().m.JSHandle.asyncCall("fixesRestoreSettings",
                        def.msu.PersistentData.readFile("new_campaign"));
                }
                __original();
            }
        })
        mod.hook("scripts/ui/screens/menu/modules/new_campaign_menu_module", function (q) {
            q.onStartButtonPressed = @(__original) function (_settings) {
                local saved = {};
                foreach (k in keys) if (k in _settings) saved[k] <- _settings[k];
                def.msu.PersistentData.createFile("new_campaign", saved);
                __original(_settings);
            }
        })
    }

    // Esc in a character screen popup closes only the popup
    ::Hooks.registerJS("ui/mods/fixes/character_screen.js");

    // A refused repair in a shop doesn't throw in the page
    ::Hooks.registerJS("ui/mods/fixes/town_shop.js");

    // A tall tooltip is placed again once its images load, to fit the window
    if (::Hooks.hasMod("mod_nested_tooltips")) ::Hooks.registerJS("ui/mods/fixes/tooltip.js");

    // On the character screen P switches to perks, I back to the stash, and closes the screen from there;
    // only JS knows the open tab, so it decides
    foreach (state in ["world_state", "tactical_state"]) {
        mod.hook("scripts/states/" + state, function (q) {
            q.onKeyInput = @(__original) function (_key) {
                local key = _key.getKey();
                if (key != 19 && key != 26 || _key.getState() != 0 || !this.isInCharacterScreen())
                    return __original(_key);
                this.m.CharacterScreen.m.JSHandle.asyncCall("fixesSwitchTab", key == 26);
                return false;
            }
        });
    }
    mod.hook("scripts/ui/screens/character/character_screen", function (q) {
        q.fixesClose <- function () {
            if (::Tactical.isActive()) ::Tactical.State.hideCharacterScreen();
            else ::World.State.toggleCharacterScreen();
        }
    });

    // Despawn units, with no location of their faction
    mod.hook("scripts/factions/faction", function (q) {
        q.update = @(__original) function (_ignoreDelay = false, _isNewCampaign = false) {
            foreach (u in this.m.Units) {
                if (u.getTroops().len() == 0) continue;

                if (!_ignoreDelay && this.m.Settlements.len() != 0)
                {
                    if (u.getFlags().has("IsMercenaries")) continue;

                    if (u.isAlive() && !u.getController().hasOrders())
                    {
                        local home = this.getNearestSettlement(u.getTile());
                        if (isNull(home)) {
                            ::logWarning("fixes: bad unit: " + u.getName() + ", despawning...")
                            local despawn = ::new("scripts/ai/world/orders/despawn_order");
                            u.getController().addOrder(despawn);
                        }
                    }
                }
            }

            __original(_ignoreDelay, _isNewCampaign);
        }
    })

    // A movement callback scheduled by handleInvoluntaryMovement gets only the tag
    mod.hook("scripts/skills/actives/hook", function (q) {
        q.onHookingComplete = @(__original) function (_entity, _tag = null) {
            if (_tag == null) _entity.Actor.setDirty(true);
            else __original(_entity, _tag);
        }
    })
})

// Fix gaps and dups in ::Const.ProjectileType, could be done by say Fantasy Brotthers 4.2b
// This fixes how Reforged adds new projectile types and hence say Flaming Arrows
local pairs = [];
foreach (type, index in ::Const.ProjectileType) {
    if (type != "COUNT") pairs.push([type, index]);
}
pairs.sort(@(a, b) a[1] <=> b[1]);

// Restore it
::Const.ProjectileType.clear();
foreach (i, p in pairs) ::Const.ProjectileType[p[0]] <- i;
::Const.ProjectileType.COUNT <- ::Const.ProjectileType.len() - 1;

// Fix huge Reforged shields
local conds = {};

mod.queue("<mod_reforged", function () {
    if (!::Hooks.hasMod("mod_reforged")) return;

    ::mods_hookDescendants("items/shields/shield", function (cls) {
        local create = cls.create;
        cls.create = function () {
            create();
            if (!(ClassName in conds) && m.Condition > 1) {
                conds[ClassName] <- {cond = m.Condition, condMax = m.ConditionMax}
            }
        }
    })
})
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
                              ::std.Text.negative(totalArmorFat))
            })
        }
        return ret;
    }
    mod.hook("scripts/skills/perks/perk_nimble", function (q) {
        q.getTooltip = pushArmorFatLine;
    })

    if (!::Hooks.hasMod("mod_reforged")) return;

    mod.hook("scripts/skills/perks/perk_rf_poise", function (q) {
        q.getTooltip = pushArmorFatLine;
    })

    mod.hookTree("scripts/items/shields/shield", function (q) {
        q.create = @(__original) function () {
            __original();
            if (ClassName in conds) {
                m.Condition = conds[ClassName].cond;
                m.ConditionMax = conds[ClassName].condMax;
            }
        }
    })
    // Shield Expert will reduce shield damage again
    mod.hook("scripts/items/shields/shield", function (q) {
        q.applyShieldDamage = @(__original) function(_damage, _playHitSound = true) {
            if (getContainer().getActor().getCurrentProperties().IsSpecializedInShields)
                _damage /= 2;

            __original(_damage, _playHitSound);
        }
    })
    mod.hook("scripts/items/shields/special/craftable_schrat_shield", function(q) {
        q.m.SpawnSaplingConditionThreshold = 30;
        q.m.SpawnSaplingConditionLoss = 15;
    })
})

// The accessory an arena collar replaced goes back on once the collar is off. Legends keeps the collar in a bag.
// Wraps Hardened's restore, which picks the accessory by ID: the wrong one of two dogs.
mod.queue(">mod_hardened", function () {
    if (::Hooks.hasMod("mod_legends")) return;

    local Collar = "accessory.arena_collar", Key = "fx_ArenaReplaced";
    local replaced = null;  // the accessory just taken off, a collar may be going on in its place

    // entity IDs don't survive a load
    local function broUID(_bro) {
        local flags = _bro.getFlags();
        if (!flags.has("fx_UID")) {
            ::World.Statistics.getFlags().increment("fx_LastUID");
            flags.set("fx_UID", ::World.Statistics.getFlags().getAsInt("fx_LastUID"));
        }
        return flags.get("fx_UID");
    }

    local function restore(_bro) {
        local uid = _bro.getFlags().get("fx_UID"), stash = ::World.Assets.getStash();
        if (uid == false) return;
        foreach (i, item in stash.getItems()) {
            if (item == null || item.getFlags().get(Key) != uid) continue;
            item.getFlags().remove(Key);
            if (_bro.getItems().getItemAtSlot(::Const.ItemSlot.Accessory) != null) return;
            stash.removeByIndex(i);
            if (!_bro.getItems().equip(item)) stash.insert(item, i);
            return;
        }
    }

    mod.hook("scripts/items/item_container", function (q) {
        q.unequip = @(__original) function (_item) {
            local ret = __original(_item);
            if (ret == true && _item.getSlotType() == ::Const.ItemSlot.Accessory && _item.getID() != Collar)
                replaced = {items = this, item = _item};
            return ret;
        }
        q.equip = @(__original) function (_item) {
            local prev = replaced;
            replaced = null;
            local ret = __original(_item);
            if (ret == true && _item.getID() == Collar && prev != null && prev.items == this)
                prev.item.getFlags().set(Key, broUID(getActor()));
            return ret;
        }
    });

    mod.hook("scripts/ui/screens/character/character_screen", function (q) {
        q.general_onDropItemIntoStash = @(__original) function (_data) {
            local bro = ::Tactical.getEntityByID(_data[0]);
            local item = bro == null ? null : bro.getItems().getItemByInstanceID(_data[1]);
            local ret = __original(_data);
            if (item == null || item.getID() != Collar || ::Tactical.isActive() || "error" in ret
                || bro.getItems().getItemAtSlot(::Const.ItemSlot.Accessory) != null) return ret;
            restore(bro);
            return ::UIDataHelper.convertStashAndEntityToUIData(bro, null, false, m.InventoryFilter);
        }
    });

    foreach (contract in ["arena_contract", "arena_tournament_contract"]) {
        mod.hook("scripts/contracts/contracts/" + contract, function (q) {
            q.onClear = @(__original) function () {
                if (m.IsActive) foreach (bro in ::World.getPlayerRoster().getAll()) {
                    local item = bro.getItems().getItemAtSlot(::Const.ItemSlot.Accessory);
                    if (item != null && item.getID() == Collar) bro.getItems().unequip(item);
                    restore(bro);
                }
                __original();
            }
        });
    }
});

// Perks given to a bro being made are free, whoever gives them: The Shorn spent the point Background Bonuses added.
// The latest bucket wraps the other mods' setStartValuesEx hooks, The Shorn's is in it too.
mod.queue(">mod_the_shorn", function () {
    local making = 0;
    mod.hook("scripts/entity/tactical/player", function (q) {
        q.setStartValuesEx = @(__original) function (...) {
            local args = [this];
            args.extend(vargv);
            making++;
            try {
                __original.acall(args);
            } catch (err) {
                making--;
                throw err;
            }
            making--;
        }
        q.unlockPerk = @(__original) function (_id) {
            if (making == 0) return __original(_id);

            local points = m.PerkPoints, spent = m.PerkPointsSpent;
            local tier = ::Hooks.hasMod("mod_dynamic_perks") ? getPerkTier() : null;
            local ret = __original(_id);
            m.PerkPoints = points;
            m.PerkPointsSpent = spent;
            if (tier != null) setPerkTier(tier);
            return ret;
        }
    });
}, ::Hooks.QueueBucket.VeryLate);
