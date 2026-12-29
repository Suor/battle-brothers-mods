// A slot without an item shows its background
var PermaOnBrotherSelected = CharacterScreenPaperdollModule.prototype.onBrotherSelected;
CharacterScreenPaperdollModule.prototype.onBrotherSelected = function (_dataSource, _brother) {
    var slot = this.mRightEquipmentSlots.LeftHand;
    slot.Container.data('item').backgroundImage = _brother !== null && _brother.perma_noHand
        ? Path.GFX + 'ui/items/slots/inventory_slot_no_hand.png' : slot.BackgroundImage;
    PermaOnBrotherSelected.call(this, _dataSource, _brother);
};
