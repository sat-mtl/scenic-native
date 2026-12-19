# Getting started

This guide takes you through a first session on one computer: you add a
test image and a test sound, send them to the screen and the speakers, adjust
them, and save your work. It takes about ten minutes. The next chapter,
[Connecting computers](connecting.md), sends them to another computer.

You need Scenic installed; see [Installation](installation.md). Nothing else is
needed: the test image and sound are made by Scenic itself.

## 1. The window

Start Scenic. The window opens on the **Matrix** page, still empty.

![The Scenic window, with numbered callouts on its parts](images/guide/en/main-window.png)

1. **The pages:** **Matrix**, where you work; **Settings**; **Help**, with a
   link to this documentation.
2. **+ Sources** and **+ Destinations** add what Scenic receives and where it
   sends it.
3. **The scenes:** sets of connections you can switch between. There is one
   to begin with, **Scene 1**.
4. **Undo** and **Redo**.
5. **Peers:** the connection to other computers.
6. **Session:** saving and opening your work.
7. **The matrix:** sources will be rows, destinations columns.
8. **The status bar:** how busy the computer is, and how many sources,
   destinations and connections there are.

## 2. Add a source

A **source** is anything that brings in images, sound or data: a camera, a
microphone, a video file, a stream from another computer…

Click **+ Sources**. The types of sources are grouped by category: point at
**Utility**, then click **Video Test Pattern**.

![The + Sources menu, open on the Utility category](images/guide/en/sources-menu.png)

The test pattern appears as the first row of the matrix, with a live
thumbnail. Add an **Audio Test Signal** the same way: it plays a steady tone.

> Your cameras are under **Video In** › **Camera**, and your microphones
> and sound cards under **Audio**. Every type is listed in
> [Node types](nodes.md).

## 3. Add destinations

A **destination** is where a source goes: a window on a screen, the
speakers, a file, a live stream on the internet, another computer…

1. Click **+ Destinations**, point at **Video Out** and click **Video
   Monitor**. A window opens to show the images it receives. Move it to a
   second screen if you have one.
2. Click **+ Destinations** again, point at **Audio** and click **System audio
   output**: your computer's speakers or headphones.

Some types need a few settings before they are created: a file name, an
address, a stream name. Scenic then asks for them, as here for **Record to
File**. You can change them later.

![The settings Scenic asks for before creating a Record to File destination](images/guide/en/create-dialog.png)

## 4. Connect

Each cell of the matrix is where a source meets a destination. Click a cell
to connect them, and click it again to disconnect them.

Click the cell where **Video Test Pattern** meets **Video Monitor**, then the
one where **Audio Test Signal** meets **System audio output**.

![The matrix with two sources connected to two destinations](images/guide/en/first-connection.png)

1. A source: its name, then **⤢** (a large preview), **✕** (remove it) and
   its thumbnail.
2. A destination.
3. A connection: the test pattern now shows in the Video Monitor window,
   and you hear the tone.

A source can go to as many destinations as you like. A destination can
receive several sources: up to eight images are combined in one picture, and
sounds are mixed. The cells where nothing can connect, such as a sound and a video
window, stay empty.

## 5. Adjust

Click the name of **Video Test Pattern**. The **inspector** opens on the
right with what can be adjusted on it: for video, its position, size, crop
and colours; for sound, its volume. Every change shows at once.

![The inspector of the video test pattern, with its controls](images/guide/en/inspector.png)

**✕** at its top closes the inspector. The red **Delete** button at its
bottom removes the source.

Every change you make, here or in the matrix, can be undone with **Ctrl+Z**
(**⌘Z** on macOS) or the **↶** button.

To look at a source closely, click its **⤢** button. Click anywhere to close
the preview.

![The preview of the test pattern, over the window](images/guide/en/preview.png)

## 6. Scenes

A **scene** is a set of connections. With several scenes, you can switch a
whole set of connections in one click: from a rehearsal to the show, or from
one part of a performance to the next.

1. Double-click the **Scene 1** tab and name it, for instance *Rehearsal*.
2. Click **+** next to it. The new scene starts with no connections: make the
   ones it needs, for instance only the tone to the speakers, and name it
   *Show*.
3. Click a tab to switch to its connections.

![Two scenes: in the Show scene, only the tone is connected](images/guide/en/scenes.png)

Scenes only change the connections. The sources and destinations stay the
same in every scene.

## 7. Save

Click **Session** › **Save…** and give your session a name. A session holds
everything: the sources and destinations with their settings, the
connections and the scenes. **Ctrl+S** (**⌘S** on macOS) saves it again
later.

**Session** › **Load** reopens a saved session, and **New session** starts
from an empty matrix.

![The Session menu, with the saved session under Load](images/guide/en/session-menu.png)

Sessions are kept in the `Documents/Scenic/sessions` folder of your home
folder: copy them there to move them to another computer.

## What next

- [Connecting computers](connecting.md): send images and sound between
  computers, in the same room or across the world.
- [Using Scenic](usage.md): every part of the interface, in detail.
- [Node types](nodes.md): all the sources and destinations.
