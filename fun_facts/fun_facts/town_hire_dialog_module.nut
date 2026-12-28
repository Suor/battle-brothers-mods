::FunFacts.mh.hook("scripts/ui/screens/world/modules/world_town_screen/town_hire_dialog_module",
        function (q) {
    q.onHireRosterEntry = @(__original) function (_entityID) {
        ::FunFacts.Hiring = true
        local ret = __original(_entityID);
        ::FunFacts.Hiring = false;
        return ret;
    }
})
