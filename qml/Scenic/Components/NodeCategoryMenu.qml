pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.Basic
import Scenic

// One category submenu of + Sources / + Destinations.
//
// `group` is { title, items: [{ recipe, devices, nested }] }. An entry with
// devices (an array, possibly empty) becomes a submenu listing them; `nested`
// means the devices are themselves groups, [{ title, items }], as for cameras
// and their capture modes.
//
// Submenus are created with Instantiator and insertMenu: a Repeater can only
// add items, and a Menu is not an item.
ScenicMenu {
    id: root

    required property var group
    signal picked(var recipe)
    signal pickedDevice(var recipe, var dev)

    title: Translations.t(group.title)

    readonly property var deviceEntries: (group.items ?? []).filter(e => !!e.devices)
    readonly property var plainEntries: (group.items ?? []).filter(e => !e.devices)

    Instantiator {
        model: root.deviceEntries
        delegate: ScenicMenu {
            id: entryMenu
            required property var modelData
            title: modelData.recipe.label

            Instantiator {
                model: entryMenu.modelData.nested ? entryMenu.modelData.devices : []
                delegate: Menu {
                    id: devGroup
                    required property var modelData
                    title: modelData.title
                    Repeater {
                        model: devGroup.modelData.items
                        MenuItem {
                            required property var modelData
                            text: modelData.name
                            onTriggered: root.pickedDevice(
                                entryMenu.modelData.recipe, modelData)
                        }
                    }
                }
                onObjectAdded: (index, object) => entryMenu.insertMenu(index, object)
                onObjectRemoved: (index, object) => entryMenu.removeMenu(object)
            }

            // The rows after the submenus: the devices of a flat entry, then
            // "None found" when there is nothing to pick, or "Enter a name…"
            // when the name can be typed. One Repeater, so they keep this
            // order; and a row that does not apply is left out, not hidden,
            // as a hidden item would still take its row in the menu.
            // A source that is not broadcasting yet cannot be discovered, and
            // discovery can fail outright: naming one by hand must stay possible.
            readonly property var rows: {
                const e = entryMenu.modelData
                const rows = e.nested ? [] : e.devices.map(dev => ({ kind: "device", dev }))
                if (e.typable)
                    rows.push({ kind: "type" })
                else if (e.devices.length === 0)
                    rows.push({ kind: "none" })
                return rows
            }

            Repeater {
                model: entryMenu.rows
                MenuItem {
                    required property var modelData
                    enabled: modelData.kind !== "none"
                    text: modelData.kind === "device" ? modelData.dev.name
                        : modelData.kind === "type" ? Translations.t("Enter a name…")
                        : Translations.t("None found")
                    onTriggered: {
                        if (modelData.kind === "device")
                            root.pickedDevice(entryMenu.modelData.recipe, modelData.dev)
                        else
                            root.picked(entryMenu.modelData.recipe)
                    }
                }
            }
        }
        onObjectAdded: (index, object) => root.insertMenu(index, object)
        onObjectRemoved: (index, object) => root.removeMenu(object)
    }

    Repeater {
        model: root.plainEntries
        MenuItem {
            required property var modelData
            text: modelData.recipe.label
            onTriggered: root.picked(modelData.recipe)
        }
    }
}
