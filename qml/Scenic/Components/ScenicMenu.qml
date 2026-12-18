import QtQuick
import QtQuick.Controls.Basic
import Scenic

// A Menu as wide as its widest entry.
//
// The Basic style's list reports no implicit width, so a menu stays at the
// 200 px of its background and a long entry (a camera's full name, a
// GStreamer pipeline) is elided. Here the list is as wide as its widest item,
// up to Style.menuMaxWidth past which items elide as before.
//
// An item hidden with `visible: false` still takes a row in a menu: the list
// lays out every item at its height whether visible or not. Leave an item
// out of the menu instead, e.g. with a Repeater whose model omits it.
Menu {
    id: control

    contentItem: ListView {
        implicitHeight: contentHeight
        implicitWidth: {
            // count and itemAt, not contentChildren: that lists the Repeaters
            // as declared, not the items they and insertMenu add.
            let w = 0
            for (let i = 0; i < control.count; ++i) {
                const item = control.itemAt(i)
                if (item)
                    w = Math.max(w, item.implicitWidth)
            }
            return Math.min(w, Style.menuMaxWidth)
        }
        model: control.contentModel
        interactive: Window.window
                     ? contentHeight + control.topPadding + control.bottomPadding > control.height
                     : false
        clip: true
        currentIndex: control.currentIndex

        ScrollIndicator.vertical: ScrollIndicator {}
    }
}
