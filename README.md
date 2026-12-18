# Ableton Live clip sync example

A small way to drive video from Session View. Start a looping clip on the first track and its row selects a movie. The clip’s position within the loop selects the video frame. If you queue another clip, the picture changes when Live actually switches rows.

This example was written separately for teaching. It contains no concert software, set, mappings, audio or video.

## Try it without Live

Install Node.js 22 or 24. Run this from the repository root. There are no npm dependencies.

```sh
node server.mjs --demo
```

Open [the local viewer](http://127.0.0.1:58137/). The vertical and horizontal bars alternate every four seconds. During the last second, “Next” shows the queued row. Choose a short video for each row to replace the bars. The browser opens the files locally and keeps them muted. Press Ctrl+C in the terminal to stop the server.

## Connect to Live

1. Run `node server.mjs` without the demo flag. Open the same viewer in Chrome.
2. In a new Live 12 Set with Max for Live and Max 9, put two looping MIDI clips on the **first track**, in the **first two rows** of Session View. Empty MIDI clips work. You can also use warped, looping audio. Align the start markers with the loop starts.
3. Drop [ClipSync.amxd](device/ClipSync.amxd) onto the **Main** track once. It passes stereo audio through and only reads the Set.
4. Launch row 1. Set launch quantization to one bar and queue row 2. The first picture remains until the second clip begins. Stop playback to clear the screen.

## What crosses the wire

[clip.js](device/clip.js) reads [track slots](https://docs.cycling74.com/apiref/lom/track/) and the [clip position](https://docs.cycling74.com/apiref/lom/clip/) at about 25 Hz. [server.mjs](server.mjs) forwards one OSC message over server-sent events to [index.html](index.html). Both sockets bind to loopback. Check that UDP 58136 and TCP 58137 are free before starting.

```text
/clip  ,iii  0  1  250000
```

| Integer | Source | Example |
| --- | --- | --- |
| Playing | playing_slot_index | Row 1 is playing (zero-based index 0) |
| Queued | fired_slot_index | Row 2 is waiting (index 1) |
| Phase | fractional part of (playing_position − loop_start) / (loop_end − loop_start), scaled by 1,000,000 | 25% of the loop |

A negative row is sent as −1. A stopped transport or non-looping clip clears the picture. Other rows are unmapped. Losing the heartbeat clears the viewer after one second. Seeking a paused video on each update keeps the same mapping across tempo changes. Long keyframe intervals can make seeking lag, so use short, frequently keyframed clips. This is a polling example, without frame-accurate timing guarantees.

Edit [clip.js](device/clip.js) for the Live API logic and [ClipSync.maxpat](device/ClipSync.maxpat) for wiring. Run `node device/build.mjs` to embed the script and rebuild the device.

## 日本語

Ableton Live のセッションビューで、1トラック目の1行目と2行目をそれぞれ別の動画に対応させる例です。公演用システムから独立して書いたサンプルです。

Node.js 22 または 24 で `node server.mjs --demo` を実行し、[ブラウザで表示](http://127.0.0.1:58137/)します。動画を選ぶまでは白い棒が動きます。選んだ動画はブラウザ内だけで無音再生します。

Live とつなぐときは Ctrl+C でデモを終了し、`node server.mjs` を実行します。Live 12 と Max 9 を使い、新しいセットの先頭トラックにループする空の MIDI クリップを縦に2つ置きます。各クリップの開始位置をループの先頭に合わせ、Main に `device/ClipSync.amxd` を1つ置きます。起動のクオンタイズを1小節にして次の行を予約すると、実際に切り替わるまで現在の映像が続きます。動画の長さ全体がクリップの1ループに対応します。

Copyright (c) 2026 Daito Manabe
