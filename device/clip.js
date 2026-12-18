// Embedded in the Max 9 v8.codebox. qmetro calls bang() every 40 ms.
const firstTrack = "live_set tracks 0";
let song, track, clip, currentRow;

// Follow a position in the Set even if the user moves a track or clip.
function follow(path) {
    const api = new LiveAPI(null, path);
    api.mode = 1;
    return api;
}

function slot(value) {
    const row = Number(value);
    return Number.isInteger(row) && row >= 0 ? row : -1;
}

function bang() {
    if (!song) {
        song = follow("live_set");
        track = follow(firstTrack);
    }
    if (!song.id || !track.id || !Number(song.get("is_playing"))) {
        return outlet(0, [-1, -1, 0]);
    }

    const playing = slot(track.get("playing_slot_index"));
    const queued = slot(track.get("fired_slot_index"));
    if (playing < 0) return outlet(0, [-1, queued, 0]);

    // A queued launch must not change the video until playback switches.
    if (currentRow !== playing || !clip.id) {
        const path = firstTrack + " clip_slots " + playing + " clip";
        if (clip) clip.goto(path);
        else clip = follow(path);
        currentRow = playing;
    }

    // Looping is available on MIDI and warped audio clips.
    if (!clip.id || !Number(clip.get("looping"))) return outlet(0, [-1, queued, 0]);
    const start = Number(clip.get("loop_start"));
    const length = Number(clip.get("loop_end")) - start;
    const position = Number(clip.get("playing_position"));
    const cycles = (position - start) / length;
    if (!(length > 0) || !Number.isFinite(cycles)) return outlet(0, [-1, queued, 0]);

    const phase = cycles - Math.floor(cycles);
    outlet(0, [playing, queued, Math.min(999999, Math.floor(phase * 1000000))]);
}
