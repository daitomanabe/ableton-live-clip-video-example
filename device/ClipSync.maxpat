{
	"patcher": {
		"fileversion": 1,
		"appversion": {
			"major": 9,
			"minor": 1,
			"revision": 5,
			"architecture": "x64",
			"modernui": 1
		},
		"classnamespace": "box",
		"rect": [
			100,
			100,
			830,
			770
		],
		"openinpresentation": 1,
		"devicewidth": 240,
		"boxes": [
			{
				"box": {
					"id": "obj-1",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 3,
					"patching_rect": [
						30,
						25,
						100,
						22
					],
					"outlettype": [
						"bang",
						"int",
						"int"
					],
					"text": "live.thisdevice"
				}
			},
			{
				"box": {
					"id": "obj-2",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						30,
						65,
						32,
						22
					],
					"outlettype": [
						""
					],
					"text": "1"
				}
			},
			{
				"box": {
					"id": "obj-3",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						30,
						105,
						78,
						22
					],
					"outlettype": [
						"bang"
					],
					"text": "qmetro 40"
				}
			},
			{
				"box": {
					"id": "obj-4",
					"maxclass": "v8.codebox",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						30,
						150,
						675,
						390
					],
					"outlettype": [
						""
					],
					"filename": "none",
					"fontname": "Menlo",
					"fontsize": 12,
					"saved_object_attributes": {
						"parameter_enable": 0
					},
					"code": "// Embedded in the Max 9 v8.codebox. qmetro calls bang() every 40 ms.\nconst firstTrack = \"live_set tracks 0\";\nlet song, track, clip, currentRow;\n\n// Follow a position in the Set even if the user moves a track or clip.\nfunction follow(path) {\n    const api = new LiveAPI(null, path);\n    api.mode = 1;\n    return api;\n}\n\nfunction slot(value) {\n    const row = Number(value);\n    return Number.isInteger(row) && row >= 0 ? row : -1;\n}\n\nfunction bang() {\n    if (!song) {\n        song = follow(\"live_set\");\n        track = follow(firstTrack);\n    }\n    if (!song.id || !track.id || !Number(song.get(\"is_playing\"))) {\n        return outlet(0, [-1, -1, 0]);\n    }\n\n    const playing = slot(track.get(\"playing_slot_index\"));\n    const queued = slot(track.get(\"fired_slot_index\"));\n    if (playing < 0) return outlet(0, [-1, queued, 0]);\n\n    // A queued launch must not change the video until playback switches.\n    if (currentRow !== playing || !clip.id) {\n        const path = firstTrack + \" clip_slots \" + playing + \" clip\";\n        if (clip) clip.goto(path);\n        else clip = follow(path);\n        currentRow = playing;\n    }\n\n    // Looping is available on MIDI and warped audio clips.\n    if (!clip.id || !Number(clip.get(\"looping\"))) return outlet(0, [-1, queued, 0]);\n    const start = Number(clip.get(\"loop_start\"));\n    const length = Number(clip.get(\"loop_end\")) - start;\n    const position = Number(clip.get(\"playing_position\"));\n    const cycles = (position - start) / length;\n    if (!(length > 0) || !Number.isFinite(cycles)) return outlet(0, [-1, queued, 0]);\n\n    const phase = cycles - Math.floor(cycles);\n    outlet(0, [playing, queued, Math.min(999999, Math.floor(phase * 1000000))]);\n}\n"
				}
			},
			{
				"box": {
					"id": "obj-5",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 3,
					"patching_rect": [
						30,
						564,
						166,
						22
					],
					"outlettype": [
						"int",
						"int",
						"int"
					],
					"text": "unpack i i i"
				}
			},
			{
				"box": {
					"id": "obj-6",
					"maxclass": "newobj",
					"numinlets": 3,
					"numoutlets": 1,
					"patching_rect": [
						30,
						615,
						166,
						22
					],
					"outlettype": [
						""
					],
					"text": "pack i i i"
				}
			},
			{
				"box": {
					"id": "obj-7",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						30,
						655,
						95,
						22
					],
					"outlettype": [
						""
					],
					"text": "prepend /clip"
				}
			},
			{
				"box": {
					"id": "obj-8",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						30,
						695,
						173,
						22
					],
					"text": "udpsend 127.0.0.1 58136"
				}
			},
			{
				"box": {
					"id": "obj-9",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						727,
						25,
						75,
						22
					],
					"outlettype": [
						"signal",
						"signal"
					],
					"text": "plugin~"
				}
			},
			{
				"box": {
					"id": "obj-10",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						727,
						695,
						75,
						22
					],
					"outlettype": [
						"signal",
						"signal"
					],
					"text": "plugout~"
				}
			},
			{
				"box": {
					"id": "obj-11",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						365,
						8,
						245,
						26
					],
					"text": "Session clip sync",
					"fontsize": 16,
					"presentation": 1,
					"presentation_rect": [
						10,
						12,
						222,
						26
					]
				}
			},
			{
				"box": {
					"id": "obj-12",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						365,
						35,
						245,
						26
					],
					"text": "Track 1   /   Loop on",
					"fontsize": 12,
					"presentation": 1,
					"presentation_rect": [
						10,
						44,
						222,
						26
					]
				}
			},
			{
				"box": {
					"id": "obj-13",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						365,
						62,
						245,
						26
					],
					"text": "MIDI or warped audio",
					"fontsize": 12,
					"presentation": 1,
					"presentation_rect": [
						10,
						63,
						222,
						26
					]
				}
			},
			{
				"box": {
					"id": "obj-14",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						365,
						89,
						245,
						26
					],
					"text": "OSC   /clip   i i i",
					"fontsize": 12,
					"presentation": 1,
					"presentation_rect": [
						10,
						101,
						222,
						26
					]
				}
			},
			{
				"box": {
					"id": "obj-15",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						365,
						116,
						245,
						26
					],
					"text": "127.0.0.1   UDP 58136",
					"fontsize": 12,
					"presentation": 1,
					"presentation_rect": [
						10,
						121,
						222,
						26
					]
				}
			}
		],
		"lines": [
			{
				"patchline": {
					"source": [
						"obj-1",
						0
					],
					"destination": [
						"obj-2",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-1",
						1
					],
					"destination": [
						"obj-3",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-2",
						0
					],
					"destination": [
						"obj-3",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-3",
						0
					],
					"destination": [
						"obj-4",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-4",
						0
					],
					"destination": [
						"obj-5",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-5",
						0
					],
					"destination": [
						"obj-6",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-5",
						1
					],
					"destination": [
						"obj-6",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-5",
						2
					],
					"destination": [
						"obj-6",
						2
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-6",
						0
					],
					"destination": [
						"obj-7",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-7",
						0
					],
					"destination": [
						"obj-8",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-9",
						0
					],
					"destination": [
						"obj-10",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"obj-9",
						1
					],
					"destination": [
						"obj-10",
						1
					]
				}
			}
		]
	}
}
