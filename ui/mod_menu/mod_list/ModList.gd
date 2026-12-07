# [license]
# SPDX-License-Identifier: LicenseRef-Proprietary
# Copyright © 2026 __hev (Benjamin Buckhurst). All Rights Reserved.
# 
# Redistribution and use in source and binary forms, with or without modification,
# are permitted provided that all following conditions are met:
# 
# 1. Redistributions of source code must retain the above copyright notice, this list of conditions and the following disclaimer.
# 
# 2. Redistributions in binary form must reproduce the above copyright notice, this list of conditions and the following disclaimer
# in the documentation and/or other materials provided with the distribution.
# 
# 3. Neither the name of the copyright holder nor the names of its contributors may be used to endorse or promote products
# derived from this software without specific prior written permission.
# 
# 4. The source code and the binary form, and any modifications made to them may not be used for the purpose of input data, reference code snippets and/or files, OR used in the training of, or improvement of machine learning algorithms,
# including but not limited to artificial intelligence, natural language processing, or data mining. This condition applies to any derivatives,
# modifications, or updates based on the Software code. Any usage of the source code or the binary form may not be present in any form as data fed, inputted, or provided to an AI, or present in any AI-training dataset is considered a breach of this License.
# 
# 5. Any projects deriving work from this project MUST include a copy of this license and all other license and/or copyright agreements posed within other source material,
# all of which must be followed to its entirety. Failure to follow these licenses prohibit all modification and redistribution of the material until all licensing has been reinstated.
# 
# THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS “AS IS” AND ANY EXPRESS OR IMPLIED WARRANTIES,
# INCLUDING, BUT NOT LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE DISCLAIMED.
# IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY,
# OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS;
# OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY,
# OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE,
# EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
# [/license]

extends HBoxContainer

var pointers : HevLibPointers = ModLoader._savedObjects[0]
var mod_box : PackedScene = load("res://HevLib/ui/mod_menu/mod_list/mod_box/ModBox.tscn")

export (NodePath) var info_icon = NodePath("")
export (NodePath) var info_name = NodePath("")
export (NodePath) var info_version = NodePath("")
export (NodePath) var info_priority = NodePath("")
export (NodePath) var info_mod_id = NodePath("")
export (NodePath) var info_author = NodePath("")
export (NodePath) var info_settings_button = NodePath("")
export (NodePath) var info_settings_icon = NodePath("")
export (NodePath) var info_desc = NodePath("")
export (NodePath) var info_desc_text = NodePath("")
export (NodePath) var info_desc_author = NodePath("")
export (NodePath) var info_desc_credits = NodePath("")
export (NodePath) var info_desc_languages = NodePath("")
export (NodePath) var info_links_button = NodePath("")
export (NodePath) var info_bugreports_button = NodePath("")
export (NodePath) var info_changelog_button = NodePath("")

export (NodePath) var count_label_path = NodePath("")
onready var count_label = get_node(count_label_path)
export (NodePath) var filter_btn_path = NodePath("")
onready var filter_btn = get_node(filter_btn_path)

export (NodePath) var links_menu_path = NodePath("")
onready var links_menu = get_node(links_menu_path)
export (NodePath) var settings_menu_path = NodePath("")
onready var settings_menu = get_node(settings_menu_path)
export (NodePath) var changelogs_menu_path = NodePath("")
onready var changelogs_menu = get_node(changelogs_menu_path)

onready var listContainer : VBoxContainer = $ScrollContainer/VBoxContainer

export (NodePath) var conflict_button_path = NodePath("")
export (NodePath) var dependancies_button_path = NodePath("")
export (NodePath) var updates_button_path = NodePath("")

onready var conflict_button = get_node(conflict_button_path)
onready var dependancies_button = get_node(dependancies_button_path)
onready var updates_button = get_node(updates_button_path)

export (NodePath) var toggle_modlet_box = NodePath("")
export (NodePath) var toggle_modlet_button = NodePath("")

var yet_to_connect : bool = true

export (NodePath) var author_header = NodePath("")
export (NodePath) var author_splitter = NodePath("")
export (NodePath) var credits_header = NodePath("")
export (NodePath) var credits_splitter = NodePath("")
export (NodePath) var languages_header = NodePath("")
export (NodePath) var languages_splitter = NodePath("")


func about_to_show():
	if listContainer.get_child_count() > 1:
		listContainer.get_child(0)._pressed()
	filter_btn.current_text = ""
	filter_btn.keys_pressed = ""

export (NodePath) var subroot_path = NodePath("")
onready var subroot : Node = get_node_or_null(subroot_path)

func _restart():
	Settings.restartGame()

func _exit():
	pointers.NodeAccess.__exit()

func restart_cancel():
	subroot.restart_menu.hide()

var http : HTTPRequest = HTTPRequest.new()
var ptnull : bool = false
func _ready():
	connect("visibility_changed",self,"_visibility_changed")
	http.connect("request_completed",self,"update_return")
	
	add_child(http)
	add_child(tween)
	
	var information_nodes : Dictionary = {
		"mod_list":self,
		"info_icon":get_node(info_icon),
		"info_name":get_node(info_name),
		"info_version":get_node(info_version),
		"info_priority":get_node(info_priority),
		"info_author":get_node(info_author),
		"info_mod_id":get_node(info_mod_id),
		"info_settings_button":get_node(info_settings_button),
		"info_settings_icon":get_node(info_settings_icon),
		"info_desc":get_node(info_desc),
		"info_desc_text":get_node(info_desc_text),
		"info_desc_author":get_node(info_desc_author),
		"info_desc_credits":get_node(info_desc_credits),
		"info_desc_languages":get_node(info_desc_languages),
		"info_links_button":get_node(info_links_button),
		"info_bugreports_button":get_node(info_bugreports_button),
		"info_changelog_button":get_node(info_changelog_button),
		"count_label_path":get_node(count_label_path),
		"filter_btn_path":get_node(filter_btn_path),
		"links_menu_path":get_node(links_menu_path),
		"settings_menu":get_node(settings_menu_path),
		"changelog_menu":get_node(changelogs_menu_path),
		"conflict_button":get_node(conflict_button_path),
		"dependancies_button":get_node(dependancies_button_path),
		"updates_button":get_node(updates_button_path),
		"toggle_modlet_box":get_node(toggle_modlet_box),
		"toggle_modlet_button":get_node(toggle_modlet_button),
		"author_header":get_node(author_header),
		"credits_header":get_node(credits_header),
		"languages_header":get_node(languages_header),
		"author_splitter":get_node(author_splitter),
		"credits_splitter":get_node(credits_splitter),
		"languages_splitter":get_node(languages_splitter),
	}
	var data : Dictionary = pointers.ManifestV2.__get_mod_data().duplicate(true)
	var groups : Dictionary = Dictionary()
	var mod_data : Dictionary = Dictionary()
	
	mod_data["VANILLA"] = pointers.VANILLA_MOD_ENTRY_DATA.duplicate(true)
	
	var manifests : Array = Array()
	var manifestGroups : Dictionary = Dictionary()
	var mainManifestMods : Dictionary = Dictionary()
	
	for modlet in pointers.ManifestV2.__get_disabled_modlets():
		data[modlet] = pointers.ManifestV2.__make_mod_entry(pointers.ManifestV2.__concat_mod_info(modlet))
	
	for mod in data.keys():
		var fname : String = mod.split("/",false)[1]
		var info : Dictionary = data[mod]
		var zipinfo : String = pointers.ManifestV2.__match_mod_path_to_zip(mod)
		info["zip"] = zipinfo
		if not fname in groups:
			groups[fname] = Dictionary()
		if info["manifest"]["has_manifest"]:
			var id : String = info["manifest"]["manifest_data"]["mod_information"]["id"]
			if not id in manifests:
				manifests.append(id)
		groups[fname][mod] = info
	for modClass in groups:
		var groupID : String = ""
		var group : Dictionary = groups[modClass]
		var mainManifestMod : String = ""
		for modpath in group.keys():
			var mod : Dictionary = group[modpath]
			if mod["manifest"]["has_manifest"]:
				var id : String = mod["manifest"]["manifest_data"]["mod_information"]["id"]
				if groupID:
					var thisSize : int = id.split(".").size()
					var groupSize : int = groupID.split(".").size()
					if thisSize < groupSize:
						groupID = id
						mainManifestMod = modpath
					elif thisSize == groupSize and modpath.split("/").size() < mainManifestMod.split("/").size():
						mainManifestMod = modpath
				else:
					groupID = id
					mainManifestMod = modpath
		var idSplit : PoolStringArray = groupID.split(".")
		var baseID : String = groupID
		
		if groupID:
			if idSplit.size() > 1:
				baseID = idSplit[0] + "." + idSplit[1]
			if not baseID in manifestGroups:
				manifestGroups[baseID] = Dictionary()
			manifestGroups[baseID].merge(group.duplicate(true))
			mainManifestMods[groupID] = mainManifestMod
		else:
			for i in group:
				manifestGroups[i] = {i:group[i].duplicate(true)}
				mainManifestMods[i] = i
	for mod in manifestGroups:
		if manifestGroups[mod].size() > 1:
			var main : String = mainManifestMods[mod]
			var mainmod : Dictionary = data[main].duplicate()
			mainmod["children"] = Dictionary()
			for item in manifestGroups[mod]:
				if item != main:
					mainmod["children"][item] = manifestGroups[mod][item]
			mod_data[main] = mainmod
		else:
			var modgroup : String = manifestGroups[mod].keys()[0]
			mod_data[modgroup] = data[modgroup]
	
	var MC : Control = get_parent()
	
	for mod in mod_data:
		var info : Dictionary = mod_data[mod]
		var button : Node = mod_box.instance()
		
		button.MOD_INFO = info
		button.name = info["name"]
		button.ModContainer = MC
		button.information_nodes = information_nodes
		button.modulate = Color(1,1,1,0)
		listContainer.add_child(button)
	var index : int = 1
	var sorting : bool = true
	var sorted_nodes : Array = listContainer.get_children()
	sorted_nodes.sort_custom(self,"sort")
	for n in sorted_nodes:
		listContainer.move_child(n,sorted_nodes.size())
	var BS : HBoxContainer = HBoxContainer.new()
	BS.set_script(load("res://HevLib/ui/mod_menu/mod_list/BottomSeparator.gd"))
	BS.connect("visibility_changed",BS,"_visibility_changed")
	BS.name = "HEVLIB_NODE_SEPARATOR_IGNORE_PLS"
	listContainer.add_child(BS)

func sort(a : Node, b : Node): 
	return a.MOD_INFO.name.naturalnocasecmp_to(b.MOD_INFO.name) < 0
	
export (NodePath) var desc_scroll_box = NodePath("")
onready var dp = get_node(desc_scroll_box)

var aligned_zero_focus : bool = false

func make_info_default_state():
	get_node(info_version).text = ""
	get_node(info_priority).text = ""
	get_node(info_mod_id).text = ""
	get_node(info_author).clear()
	get_node(info_desc_text).clear()
	get_node(info_desc_author).clear()
	get_node(info_desc_credits).clear()
	get_node(info_desc_languages).clear()
	get_node(info_icon).texture = null
	get_node(info_settings_button).visible = false
	get_node(info_links_button).visible = false
	get_node(info_bugreports_button).visible = false
	get_node(info_changelog_button).visible = false
	get_node(toggle_modlet_box).visible = false
	get_node(toggle_modlet_button).change_modlet_to(null,"")


func _process(_delta : float):
	var dp_d_size : Vector2 = dp.get_parent().rect_size
	dp.rect_min_size = dp_d_size
	dp.rect_size = dp_d_size
	if count_label.count < 2:
		if not aligned_zero_focus:
			get_node(info_desc).grab_focus()
			make_info_default_state()
			aligned_zero_focus = true
	else:
		if aligned_zero_focus:
			var node : Array = get_visible_mods()
			if node:
				var ar : Dictionary = node[0]
				var iconTexture : Texture = null
				if ar["mod_icon"]["has_icon_file"]:
					var icon_filepath : String = ar["mod_icon"]["icon_path"]
					if icon_filepath.get_extension().to_lower() == "stex":
						var tex : StreamTexture = StreamTexture.new()
						tex.load_path = icon_filepath
						iconTexture = tex
					elif icon_filepath.get_extension().to_lower() in pointers.SUPPORTED_IMAGE_EXTENSIONS:
						iconTexture = pointers.FileAccess.__load_png(icon_filepath)
				else:
					var tex : StreamTexture = StreamTexture.new()
					tex.load_path = "res://HevLib/ui/themes/icons/missing_icon.png.stex"
					iconTexture = tex
				get_node(info_name).text = ar["name"]
				get_node(info_version).text = ar["version_data"]["full_version_string"]
				get_node(info_priority).text = str(ar["priority"])
				get_node(info_mod_id).text = ar["manifest"]["manifest_data"]["mod_information"]["id"]
				get_node(info_author).parse_bbcode(TranslationServer.translate(ar["manifest"]["manifest_data"]["mod_information"]["author"]))
				get_node(info_desc_text).parse_bbcode(TranslationServer.translate(ar["manifest"]["manifest_data"]["mod_information"]["description"]))
				get_node(info_desc_author).parse_bbcode(TranslationServer.translate(ar["manifest"]["manifest_data"]["mod_information"]["author"]))
				var credits : PoolStringArray = PoolStringArray()
				for c in ar["manifest"]["manifest_data"]["mod_information"]["credits"]:
					credits.append(TranslationServer.translate(c))
				get_node(info_desc_credits).parse_bbcode(credits.join("\n"))
				var languages = ""
				get_node(info_desc_languages).parse_bbcode(languages)
				get_node(info_icon).texture = iconTexture
				get_node(info_settings_button).visible = true
				get_node(info_links_button).visible = true
				get_node(info_bugreports_button).visible = true
				get_node(info_changelog_button).visible = true
			
			aligned_zero_focus = false

var currently_selected_mod_id : String = ""

var file : File = File.new()
const skip_name = "HEVLIB_NODE_SEPARATOR_IGNORE_PLS"

func get_visible_mods():
	var array : Array = Array()
	for child in listContainer.get_children():
		if child.visible and child.name != skip_name:
			array.append(child.MOD_INFO)
	return array

export (NodePath) var conflict_menu_path = NodePath("")
export (NodePath) var dependancy_menu_path = NodePath("")
export (NodePath) var update_menu_path = NodePath("")
onready var conflict_menu : Node = get_node(conflict_menu_path)
onready var dependancy_menu : Node = get_node(dependancy_menu_path)
onready var update_menu : Node = get_node(update_menu_path)

func _open_conflicts():
	var conflicts : PoolStringArray = pointers.ManifestV2.__check_mod_conflicts(currently_selected_mod_id)
	var cfmods : String = ""
	for mod in conflicts:
		if mod.begins_with("res://"):
			cfmods += "\n ->" + pointers.ManifestV2.__get_mod_data()[mod].get("name",mod.split("/",false)[1]) + " (" + mod + ")"
		else:
			var data : Dictionary = pointers.ManifestV2.__get_mod_by_id(mod)
			cfmods += "\n ->" + data.get("name",mod.split("/",false)[1]) + " (" + data.get("manifest",Dictionary()).get("manifest_data",Dictionary()).get("mod_information",Dictionary()).get("id",mod) + ")"
	conflict_menu.dialog_text = TranslationServer.translate("HEVLIB_CONFLICT_INFO_BODY") % cfmods
	conflict_menu.popup()
	conflict_menu.rect_position = (Settings.getViewportSize() - conflict_menu.rect_size) / 2.0
	conflict_menu.rect_size = Vector2(700,450)

func _open_dependancies():
	var conflicts : PoolStringArray = pointers.ManifestV2.__check_mod_dependancies(currently_selected_mod_id)
	var cfmods : String = ""
	file.open_compressed(pointers.MOD_UPDATE_REGISTRY_DIR,File.READ)
	var mod_data : Dictionary = str2var(file.get_as_text())
	file.close()
	var mod_data_keys : PoolStringArray = PoolStringArray(mod_data.keys())
	for mod in conflicts:
		var depModName : String = mod_data[mod].get("file_name","") if mod in mod_data_keys else ""
		cfmods += "\n -> %s" % (("%s (%s)" % [depModName.get_basename(),mod]) if depModName else mod)
	dependancy_menu.dialog_text = TranslationServer.translate("HEVLIB_DEPENDANCY_INFO_BODY") % cfmods
	dependancy_menu.popup()
	dependancy_menu.rect_position = (Settings.getViewportSize() - dependancy_menu.rect_size) / 2.0
	dependancy_menu.rect_size = Vector2(700,450)

func _open_updates():
	var update_data : Dictionary = pointers.needs_updates[currently_selected_mod_id]
	update_menu.dialog_text = TranslationServer.translate("HEVLIB_UPDATE_INFO_BODY") % [
			"%d.%d.%d" % [
				update_data["version"][0],
				update_data["version"][1],
				update_data["version"][2]
			],
			"%d.%d.%d" % [
				update_data["new_version"][0],
				update_data["new_version"][1],
				update_data["new_version"][2]
			]
		]
	update_menu.popup()
	update_menu.rect_position = (Settings.getViewportSize() - update_menu.rect_size) / 2.0
	update_menu.rect_size = Vector2(700,450)
	

var zip_folder = "user://cache/updates/zip_cache/"
func updates_started():
	var data : Dictionary = pointers.needs_updates[currently_selected_mod_id]
	var github : String = data.get("github","")
	if github:
		http.download_file = zip_folder + data["file_name"]
		http.request(github)
		updating_percent = true
	
	get_node("../../../../../../WAIT").popup_centered()

func update_return(result : int, response_code : int,headers : PoolStringArray,body : PoolByteArray):
	var fp : String = http.download_file
	http.download_file = ""
	updating_percent = false
	_downloaded_zip(fp)

var updating_percent : bool = false
var percent : float = 0
var bytes_downloaded : int = 0
var total_bytes : int = 0

func _downloaded_zip(filepath : String):
	if filepath:
		var state = pointers.FileAccess.__precache_mod_file(filepath,pointers.ConfigDriver.__get_value("HevLib","HEVLIB_CONFIG_SECTION_POINTERS","compile",false))
		if state is GDScriptFunctionState:
			yield(state,"completed")
	get_node("../../../../../../WAIT").hide()
	pointers.needs_updates.erase(currently_selected_mod_id)
	subroot.restart_menu.popup_centered()
	updates_button.visible = false
var tween : Tween = Tween.new()
func _visibility_changed():
	if is_visible_in_tree():
		yield(pointers,"process_tick")
		var count : float = 0.03125
		for child in listContainer.get_children():
			if "MOD_INFO" in child:
				tween.interpolate_property(child,"modulate",Color(1,1,1,0),Color(1,1,1,1),0.25,Tween.TRANS_LINEAR,Tween.EASE_IN,count)
				tween.start()
				count += 0.03125

func hide_mods():
	for child in listContainer.get_children():
		if "MOD_INFO" in child:
			child.modulate = Color(1,1,1,0)
	
