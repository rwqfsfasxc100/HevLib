extends Popup

export (Vector2) var offset = Vector2(12,12)

export (NodePath) var popup_container_path
onready var popup_container : Control = get_node_or_null(popup_container_path)

export (NodePath) var mod_container_path
onready var mod_container : HBoxContainer = get_node_or_null(mod_container_path)

func _ready():
	connect("about_to_show",self,"_about_to_show")
	connect("visibility_changed",self,"_on_resize")

onready var pointers : HevLibPointers = ModLoader._savedObjects[0]

var changelog_data : Dictionary = Dictionary()

var awaiting_download : bool = false

onready var http : HTTPRequest = $HTTPRequest
onready var list : VBoxContainer = $base/PanelContainer/VBoxContainer/ScrollContainer/VBoxContainer
onready var close_btn : Button = $base/PanelContainer/VBoxContainer/HBoxContainer/Close

var changelog_url : String = ""

func _about_to_show():
	lastFocus = get_focus_owner()
	if not changelog_data:
		awaiting_download = true
		http.request(changelog_url)
		changelog_data = yield(self,"changelogs_fetched")
		if changelog_data:
			process_changelogs()
		awaiting_download = false
	close_btn.grab_focus()

func process_changelogs():
	var dk : Array = changelog_data.keys()
	dk.sort_custom(self,"changelogKeySorter")
	dk = pointers.ManifestV2.filterChangelogs(dk)
	var ver_label : PackedScene = load("res://HevLib/ui/mod_menu/changelogs/labels/version_label.tscn")
	var entry_label : PackedScene = load("res://HevLib/ui/mod_menu/changelogs/labels/changelog_entry.tscn")
	for ch in dk:
		var header : Label = ver_label.instance()
		header.text = ch
		list.add_child(header)
		var changelogs : Dictionary = changelog_data[ch]
		for entry in changelogs.keys():
			var label : Label = entry_label.instance()
			label.text = changelogs[entry]
			list.add_child(label)

static func changelogKeySorter(al : String,bl : String) -> bool:
	var aList : PoolStringArray = al.split(".")
	var bList : PoolStringArray = bl.split(".")
	var aSize : int = aList.size()
	var bSize : int = bList.size()
	var counter : int = aSize if aSize < bSize else bSize
	for i in counter:
		var a : String = aList[i]
		var b : String = bList[i]
		if a != b:
			return a > b
	return aSize < bSize

signal changelogs_fetched(how)

func show_menu():
	popup()

func cancel():
	hide()
	refocus()

var lastFocus : Control = null
func refocus():
	if lastFocus and lastFocus.has_method("grab_focus"):
		lastFocus.grab_focus()
	else:
		Debug.l("I have no focus to fall back to!")

func _unhandled_input(event):
	if visible and Input.is_action_just_pressed("ui_cancel"):
		cancel()
		get_tree().set_input_as_handled()

func _on_resize():
	var size : Vector2 = Settings.getViewportSize()
	rect_size = size
	popup_container.rect_size = size - offset
	popup_container.rect_position = offset/2





func _on_HTTPRequest_request_completed(result: int, response_code: int, headers: PoolStringArray, body: PoolByteArray) -> void:
	if result == OK and response_code > 199 and response_code < 298:
		emit_signal("changelogs_fetched",str2var(body.get_string_from_utf8()))
	else:
		emit_signal("changelogs_fetched",Dictionary())
