extends AudioStreamPlayer2D

func _ready():
	if stream:
		stream.loop = true
		call_deferred("play")
	else:
		push_warning("BGM: 未设置音频流（Stream），请在编辑器中为 BGM 节点指定音频文件")