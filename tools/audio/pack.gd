extends SceneTree
## Pakuje pliki WAV policzone przez render_music.py i render_effects.py do zasobów gry (QOA, ok. 5 razy mniejsze).
##
## Uruchomienie: godot --headless --path . --script res://tools/audio/pack.gd -- <katalog wav> <res://katalog> [loop]

const COMPRESS_QOA := 2


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var loops := args.size() > 2 and args[2] == "loop"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(args[1]))
	for file in DirAccess.get_files_at(args[0]):
		if file.get_extension() != "wav":
			continue
		var plain := AudioStreamWAV.load_from_file(args[0].path_join(file))
		var stream := AudioStreamWAV.load_from_file(args[0].path_join(file), {"compress/mode": COMPRESS_QOA})
		if loops:
			stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
			stream.loop_begin = 0
			stream.loop_end = roundi(plain.get_length() * plain.mix_rate)
		var target := args[1].path_join(file.get_basename() + ".res")
		var error := ResourceSaver.save(stream, target)
		print("%s: %.1f s, format %d, stereo %s, %s" % [target, stream.get_length(), stream.format, stream.stereo, error_string(error)])
	quit()
