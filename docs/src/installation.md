# Installation

## Packages

Builds for Linux (AppImage), macOS and Windows are on the
[releases page](https://github.com/sat-mtl/scenic-native/releases). The
`continuous` release follows the latest development version.

## GStreamer

The packages include GStreamer, with WebRTC (gst-plugins-rs), H.264 and
Opus: there is nothing else to install. Scenic uses its own copy rather than
any GStreamer installed on the computer.

To use the computer's GStreamer instead, for instance for plugins of its
own, start Scenic with the environment variable `SCORE_SYSTEM_GSTREAMER=1`.
It then needs version 1.26 or later; WebRTC also needs the `rswebrtc` plugin
of gst-plugins-rs (`webrtcsink`, `webrtcsrc`). To check an installation:

```sh
gst-inspect-1.0 webrtcsink
```

Run from source, Scenic uses the computer's GStreamer; see
[Development](development.md).

## NDI®

The NDI® source and destination need the NDI runtime, from
[ndi.video](https://ndi.video/tools/).

## From source

See [Development](development.md).
