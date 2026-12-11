local mod = ::HackFixes.mh;

// On the character screen P switches to perks, I back to the stash, and closes the screen from there;
// only JS knows the open tab, so it decides
mod.queue(">mod_msu", function () {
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
})
