import QtQuick
import Scenic

NodeType {
    id: type
    kind: "webrtcpub_video"
    label: Translations.t("WebRTC Publish (video)")
    role: "destination"; mediaType: "video"; category: "Media"; order: 280
    protocol: Uuids.gstreamer
    derivedSettings: true
    fields: [
        { key: "uri", label: Translations.t("Signalling URI"), def: "ws://127.0.0.1:8443" },
        { key: "name", label: Translations.t("Stream name"), def: "video0" },
        { key: "peer", label: Translations.t("Peer name"), def: "scenic" },
        // Adaptive: webrtcsink encodes for each viewer and adapts the bitrate
        // to their connection. Otherwise one encoding, at a fixed bitrate, is
        // sent to every viewer: with a hardware encoder, the computer's load
        // does not grow with their number.
        { key: "encoder", label: Translations.t("Video encoder"), type: "enum", def: "auto",
          options: [
            { value: "auto", label: Translations.t("Adaptive") },
            { value: "x264", label: "x264" },
            { value: "vtenc", label: "VideoToolbox", platforms: ["osx"] },
            { value: "nvenc", label: "NVIDIA NVENC", platforms: ["linux", "windows"] },
            { value: "va", label: "VA-API", platforms: ["linux"] },
            { value: "mf", label: "Media Foundation", platforms: ["windows"] }
          ] },
        { key: "bitrate", label: Translations.t("Bitrate (kbit/s)"), type: "int", def: 4000,
          min: 100, max: 100000, visibleWhen: v => type.encoderHere(v.encoder) !== "auto" }
    ]
    makeSettings: p => Pipelines.gstVideo("appsrc name=video ! videoconvert"
                  + (Pipelines.h264Encoder(type.encoderHere(p.encoder), p.bitrate) !== ""
                     ? " ! " + Pipelines.h264Encoder(type.encoderHere(p.encoder), p.bitrate) : "")
                  + " ! webrtcsink name=ws video-caps=video/x-h264"
                  + " meta=\"meta,name=(string)" + Pipelines.token(p.name)
                  + ",peer_name=(string)" + Pipelines.token(p.peer)
                  + ",media_type=(string)video\""
                  + " signaller::uri=" + Pipelines.quoted(p.uri)
                  + Pipelines.iceServers())
    addr: name => name + ":/Video"

    //! The encoder to use for `e`: "auto" when this computer does not offer it.
    //! A session saved on another computer can name one that does not exist
    //! here (VideoToolbox on Linux, Media Foundation on macOS...); the session
    //! keeps it, and uses it again when opened where it exists.
    function encoderHere(e) {
        const o = fields.find(f => f.key === "encoder").options.find(o => o.value === e)
        return o && (!o.platforms || o.platforms.indexOf(Qt.platform.os) !== -1) ? e : "auto"
    }
}
