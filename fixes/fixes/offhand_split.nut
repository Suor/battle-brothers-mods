// Legends' enemies with an axe in each hand may put away the main one. Vanilla's AI looks up
// the shield damage in the main hand and throws each frame, the enemy's turn never ends.
::HackFixes.mh.queue(">mod_legends", function () {
    if (!::Hooks.hasMod("mod_legends")) return;

    ::HackFixes.mh.hook("scripts/ai/tactical/behaviors/ai_attack_splitshield", function (q) {
        q.onEvaluate = @(__original) function (_entity) {
            if (_entity.getItems().getItemAtSlot(::Const.ItemSlot.Mainhand) == null)
                return ::Const.AI.Behavior.Score.Zero;
            return __original(_entity);
        }
    });
});
