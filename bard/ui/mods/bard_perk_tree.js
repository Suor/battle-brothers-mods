// A bro's own perk tree in vanilla: _brother.customPerkTree, built up by any mod's convertEntityToUIData.
// Each mod using it ships this same loader, the first one loaded installs it.
(function () {
    var proto = CharacterScreenPerksModule.prototype;
    if (proto.customPerkTreeLoader) return;
    proto.customPerkTreeLoader = true;

    var stamp = function (_tree) {
        if (!_tree) return '';
        return _tree.map(function (_row) { return _row.map(function (_perk) { return _perk.ID; }).join(','); }).join('|');
    };

    var loadPerkTreesWithBrotherData = proto.loadPerkTreesWithBrotherData;
    proto.loadPerkTreesWithBrotherData = function (_brother) {
        var custom = _brother.customPerkTree;
        // Older necro and druid load their trees themselves
        var other = _brother.necro_perkTree || _brother.druid_perkTree;
        if (!other && (custom || (this.mPerkTree && this.mPerkTree.isCustom))) {
            var tree = custom || this.mDataSource.getPerkTrees();
            // Rebuilding the tree takes a frame, so only when it changes
            if (stamp(tree) !== stamp(this.mPerkTree)) {
                this.resetPerkTree(this.mPerkTree);
                this.onPerkTreeLoaded(null, tree);
                if (custom) this.mPerkTree.isCustom = true;
            }
        }
        loadPerkTreesWithBrotherData.call(this, _brother);
    };
})();
