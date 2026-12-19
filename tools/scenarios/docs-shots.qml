import QtQuick
import Scenic

// Takes the screenshots of the user guide (docs/src/getting-started.md and
// docs/src/connecting.md). Run it with tools/docs-screenshots.sh, which shows
// the window on a virtual display, moves the mouse and clicks where this
// scenario asks, takes the pictures, and plays the signalling server and the
// remote computer of the telepresence steps.
//
// SCENIC_SHOT_DIR: where the pictures go; SCENIC_DOCS_LANG=fr takes them in
// French; SCENIC_DOCS_SIGNALLER: the server the Peers steps connect to.
Item {
    id: root
    property var shell
    readonly property string dir: Util.environmentVariable("SCENIC_SHOT_DIR")
    readonly property string signaller: Util.environmentVariable("SCENIC_DOCS_SIGNALLER")
                                        || "ws://127.0.0.1:8443"
    readonly property bool fr: Util.environmentVariable("SCENIC_DOCS_LANG") === "fr"
    // what the newcomer of the guide types
    readonly property var names: fr
        ? { rehearsal: "Répétition", show: "Spectacle", session: "ma-premiere-session" }
        : { rehearsal: "Rehearsal", show: "Show", session: "my-first-session" }
    property var ids: ({})

    function t(s) { return Translations.t(s) }

    //! The window's root item: the content, and the overlay that holds menus,
    //! dialogs and drawers.
    function windowRoot() { return shell.contentItem.parent }

    //! The first item under `item`, depth first, for which `pred` holds.
    function find(item, pred) {
        if (!item)
            return null
        if (pred(item))
            return item
        for (const c of item.children) {
            const r = find(c, pred)
            if (r)
                return r
        }
        return null
    }

    //! The visible control showing `text`: in the window, or in an open
    //! menu or dialog, which Qt shows in windows of their own.
    function control(text) {
        const pred = i => i.visible && i.text === text && typeof i.clicked === "function"
        const inMenu = m => {
            for (let i = 0; i < m.count; ++i) {
                const it = m.itemAt(i)
                if (!it)
                    continue
                if (pred(it))
                    return it
                if (it.subMenu && it.subMenu.opened) {
                    const r = inMenu(it.subMenu)
                    if (r)
                        return r
                }
            }
            return null
        }
        for (const o of popups()) {
            if (!o.opened)
                continue
            const r = (typeof o.itemAt === "function" && "count" in o)
                ? inMenu(o)
                : find(o.contentItem, pred) || find(o.footer, pred) || find(o.header, pred)
            if (r)
                return r
        }
        // or a label drawn over a control, as in the page list
        return find(windowRoot(), pred)
            || find(windowRoot(), i => i.visible && i.text === text)
    }

    //! The menus, dialogs and drawers the window declares.
    function popups() {
        const out = []
        for (const o of shell.contentItem.data)
            if (o && ("opened" in o))
                out.push(o)
        return out
    }

    //! Close the menus, dialogs and drawers the window declares.
    function closePopups() {
        for (const o of popups())
            o.close()
    }

    function previewOverlay() {
        return find(windowRoot(), i => i.z === 100 && ("nodeId" in i))
    }

    // ---- requests to tools/docs-screenshots.sh ----
    // One line in .request: "click x y", "move x y" or "shot name"; the script
    // removes the file once done.
    property var pending: null
    function request(line, done) {
        Util.writeFile(root.dir + "/.request", line)
        pending = done
        waiter.start()
    }
    Timer {
        id: waiter
        interval: 100
        repeat: true
        onTriggered: {
            if (Util.fileExists(root.dir + "/.request"))
                return
            stop()
            const done = root.pending
            root.pending = null
            done()
        }
    }

    //! Request `verb` at the centre of the control showing `text`.
    function pointAt(verb, text, done) {
        const c = control(text)
        if (!c) {
            console.warn("[docs] no control", text)
            done()
            return
        }
        const p = c.mapToGlobal(c.width / 2, c.height / 2)
        request(verb + " " + Math.round(p.x) + " " + Math.round(p.y), done)
    }

    // ---- the steps: each op takes a callback to call when done ----
    function run(fn) { return done => { fn(); done() } }
    function wait(ms) { return done => { delay.callback = done; delay.interval = ms; delay.start() } }
    function click(text) { return done => pointAt("click", text, done) }
    //! Click a button that opens a menu, again if the first click went to
    //! the window closing the previous menu.
    function openMenu(text) {
        return done => pointAt("click", text, () => {
            delay.callback = () => {
                if (popups().some(o => o.opened))
                    done()
                else
                    pointAt("click", text, () => wait(600)(done))
            }
            delay.interval = 600
            delay.start()
        })
    }
    function hover(text) { return done => pointAt("move", text, done) }
    function shot(name) { return done => request("shot " + name, () => {
        console.log("[docs] saved", name)
        done()
    }) }
    Timer {
        id: delay
        property var callback
        onTriggered: {
            const done = callback
            done()
        }
    }

    // built once the language is set, as the labels it looks for depend on it
    property var ops: []
    function buildOps() { return [
        run(() => {
            SettingsStore.peerName = "studio-a"
            SettingsStore.signallerUri = "ws://192.168.1.20:8443"
            // the notifications would cover the pictures
            find(windowRoot(), i => i.z === 200).visible = false
        }),
        wait(2000),
        shot("main-window"),

        // + Sources, then the Utility category
        openMenu("+ " + t("Sources")),
        hover(t("Utility")), wait(800),
        hover(t("Video Test Pattern")), wait(400),
        shot("sources-menu"),
        click(t("Video Test Pattern")), wait(500),

        // a type that asks for settings first
        openMenu("+ " + t("Destinations")),
        hover(t("Video Out")), wait(800),
        hover(t("Video Monitor")), wait(300),
        click(t("Video Monitor")), wait(1500),
        openMenu("+ " + t("Destinations")),
        hover(t("Media")), wait(800),
        click(t("Record to File")), wait(800),
        shot("create-dialog"),
        click(t("Cancel")), wait(500),

        run(() => {
            ids.pattern = NodeStore.sources.get(0).nodeId
            ids.monitor = NodeStore.destinations.get(0).nodeId
            ids.tone = NodeStore.create(NodeCatalog.recipe("audiotest"))
            ids.speakers = NodeStore.create(NodeCatalog.recipe("audioout"))
            MatrixStore.connect(ids.tone, ids.speakers)
            MatrixStore.connect(ids.pattern, ids.monitor)
        }),
        wait(3000),
        shot("first-connection"),

        run(() => NodeStore.selectedNodeId = ids.pattern), wait(1200),
        shot("inspector"),
        run(() => NodeStore.selectedNodeId = ""), wait(600),

        run(() => previewOverlay().nodeId = ids.pattern), wait(1500),
        shot("preview"),
        run(() => previewOverlay().nodeId = ""),

        // scenes: the tone alone in the second one
        run(() => {
            SceneStore.renameScene(SceneStore.activeSceneId, names.rehearsal)
            SceneStore.addScene(names.show)
        }),
        wait(300),
        run(() => SceneStore.activate(SceneStore.scenes.get(1).sceneId)),
        wait(300),
        run(() => MatrixStore.connect(ids.tone, ids.speakers)),
        wait(1500),
        shot("scenes"),
        run(() => SceneStore.activate(SceneStore.scenes.get(0).sceneId)),

        run(() => SessionStore.save(names.session)),
        openMenu(t("Session")),
        hover(t("Load")), wait(800),
        hover(names.session), wait(300),
        shot("session-menu"),
        run(() => closePopups()), wait(300),

        click(t("Settings")), wait(800),
        shot("settings"),
        click(t("Matrix")), wait(500),

        // telepresence, against the local server and studio-b
        run(() => {
            SettingsStore.signallerUri = root.signaller
            WebRtcStore.connect()
        }),
        wait(1500),
        click(t("Peers")), wait(500),
        run(() => WebRtcStore.publish("video")),
        wait(500),
        run(() => {
            ids.publish = NodeStore.destinations.get(NodeStore.destinations.count - 1).nodeId
            MatrixStore.connect(ids.pattern, ids.publish)
        }),
        wait(7000),
        shot("peers-panel"),

        run(() => {
            for (let i = 0; i < WebRtcStore.producers.count; ++i) {
                const p = WebRtcStore.producers.get(i)
                if (p.peerName !== "studio-b")
                    continue
                const id = WebRtcStore.subscribe(p.producerId, p.name, p.peerName, p.mediaType)
                if (p.mediaType === "audio")
                    MatrixStore.connect(id, ids.speakers)
                else
                    ids.remote = id
            }
            MatrixStore.disconnect(ids.tone, ids.speakers)
            MatrixStore.disconnect(ids.pattern, ids.monitor)
        }),
        wait(1500),
        run(() => MatrixStore.connect(ids.remote, ids.monitor)),
        run(() => closePopups()),
        wait(6000),
        shot("remote-in-matrix")
    ] }

    property int index: 0
    function next() {
        if (index >= ops.length) {
            console.log("[docs] DONE")
            Qt.exit(0)
            return
        }
        ops[index++](() => Qt.callLater(next))
    }

    Component.onCompleted: {
        shell.x = 0
        shell.y = 0
        shell.width = 1280
        shell.height = 800
        SettingsStore.language = root.fr ? "fr" : "en"
        Translations.language = SettingsStore.language
        ops = buildOps()
        delay.callback = next
        delay.interval = 1000
        delay.start()
    }
}
