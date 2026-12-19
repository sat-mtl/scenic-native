# Connecting computers

This chapter connects two computers running Scenic, so that each can send
images and sound to the other. The computers are called *studio-a* and
*studio-b* here. The same steps work for three computers or more: every
computer sees the streams of all the others.

Start with [Getting started](getting-started.md) if you have not used Scenic
yet.

## How it works

![studio-a and studio-b find each other through a signalling server, then exchange images and sound directly](images/guide/en/connecting.svg)

1. Each computer connects to a **signalling server**, which tells it which
   streams the other computers offer. It only carries these introductions:
   very little data, and none of the images or sound.
2. The images and sound then go directly from one computer to the other,
   over WebRTC, the technology of video calls in web browsers.

So you need one signalling server, which all the computers can reach. It can
run on one of them, or on any other computer of the network.

## Before you start

- **Scenic** on each computer; see [Installation](installation.md).
- **A network between them.** For a first try, put the computers on the same
  network, for instance the same Wi-Fi or the same switch. Across the
  internet, see [Over the internet](#over-the-internet) below.
- **The address of the computer running the server**, its IP address on the
  network, for instance `192.168.1.20`:
  - **Windows:** run `ipconfig` in a terminal and read the *IPv4 Address*;
  - **macOS:** **System Settings** › **Network**, then the connection in use;
  - **Linux:** run `hostname -I`, or `ip address`, in a terminal.

## 1. Start the signalling server

The signalling server is `gst-webrtc-signalling-server`, from the GStreamer
project. It does not come with Scenic. To install it:

- **On any system,** with [Rust](https://rustup.rs) installed:

  ```sh
  cargo install gst-plugin-webrtc-signalling
  ```

- **On Arch Linux:** the `gst-webrtc-signalling-server` package.

Then start it on the computer you chose, and leave it running:

```sh
gst-webrtc-signalling-server --host 0.0.0.0 --port 8443
```

`--host 0.0.0.0` lets the other computers reach it; port `8443` is the one
Scenic expects by default.

> If the computer asks whether to let the program accept incoming
> connections, answer yes. Otherwise allow TCP port `8443` in its firewall.

## 2. Set up each computer

On each computer, open the **Settings** page and fill in, under
**Telepresence**:

- **Peer name:** a name for this computer, which the others see, for
  instance `studio-a` on one and `studio-b` on the other;
- **Signalling server:** `ws://` followed by the server's address and port,
  for instance `ws://192.168.1.20:8443`. The computer running the server can
  use its own address too.

![The Settings page, with the peer name and the signalling server filled in](images/guide/en/settings.png)

Changes are kept as soon as you leave a field.

## 3. Connect, publish and subscribe

Do this on each computer.

![The Peers panel, connected, with numbered callouts](images/guide/en/peers-panel.png)

1. Click **Peers** at the top right, then **Connect**. The dot turns green,
   and the dot on the **Peers** button too.
2. To send images to the others, click **Video** under **Publish**. A
   destination named **Publish video0** appears in the matrix: connect a
   source to it, such as your camera, as in
   [Getting started](getting-started.md#4-connect). Click **Audio** to send
   sound the same way.
3. Under **Subscribe**, every stream offered on the server is listed, with
   the name of the computer that offers it. Click **+** on a stream of the
   other computer: it becomes a source of your matrix, named after the
   computer and the stream, such as **studio-b / video0**. Your own streams
   are listed too.

Close the panel with **✕**. The streams of the other computer are now
sources like any other: connect them to a Video Monitor, to the speakers, to
a recording or to a live stream.

![The matrix of studio-a: the image and sound of studio-b are sources, connected to the monitor and the speakers, and the test pattern goes to studio-b](images/guide/en/remote-in-matrix.png)

Here studio-a shows studio-b's image in its Video Monitor and plays its sound,
while sending its own test pattern to studio-b.

## Over the internet

Between distant sites, the computers are usually behind routers that keep
them from reaching each other directly. Two more servers help:

- **STUN** lets each computer learn its address as seen from the internet.
  Scenic uses a public one by default.
- **TURN** relays the images and sound when no direct path exists. You need
  one of your own, such as [coturn](https://github.com/coturn/coturn).

The signalling server must also be reachable from every site, for instance on
a server on the internet. Set the addresses in **Settings**; see
[Telepresence](telepresence.md#stun-and-turn).

> The signalling server lets anyone who reaches it see and receive the
> streams. Run it on a network you trust.

## When it does not work

| What you see | What to check |
|---|---|
| A message *cannot reach* the server when you click **Connect** | The address in **Settings**: `ws://`, the right IP address, the port. The server must be running, and the firewall of its computer must let port `8443` through. |
| *the peer list needs a ws://host:port address* | The address must have the form `ws://192.168.1.20:8443`, without `wss://` or a path. |
| **Connect** works, but the other computer's streams are not listed | Both computers must use the same signalling server, and the other one must have clicked **Video** or **Audio** under **Publish**. |
| The stream is listed and added, but stays black or silent | Something must be connected to the other computer's **Publish** destination. Across networks, see [Over the internet](#over-the-internet). |
| The image is late or jerky | The network or the computer is too slow. With the **Automatic** video encoder, the default, Scenic lowers the quality to fit the connection by itself. With another encoder, lower the **Bitrate** of the Publish destination in its inspector; see [Telepresence](telepresence.md#publishing). |

To watch the streams in a web browser instead, see
[Streaming to a browser](browser.md).
