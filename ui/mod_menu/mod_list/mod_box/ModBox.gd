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

extends VBoxContainer

var MOD_INFO : Dictionary = Dictionary()

var ModContainer = null

onready var icon_node = $BaseModBox/Icon
onready var icon_conflicts = $BaseModBox/Icon/Control/Conflicts
onready var icon_dependancies = $BaseModBox/Icon/Control/Dependancies
onready var icon_updates = $BaseModBox/Icon/Control/Updates
onready var icon_complementary = $BaseModBox/Icon/Control/Complementary

onready var button = $BaseModBox/ModButton
onready var button_box = $BaseModBox/ModButton/VBoxContainer
onready var button_box2 = $BaseModBox/ModButton/VBoxContainer/HBoxContainer
onready var button_label = $BaseModBox/ModButton/VBoxContainer/HBoxContainer/LABELS/NAME
onready var button_brief = $BaseModBox/ModButton/VBoxContainer/HBoxContainer/LABELS/BRIEF
onready var button_lib_icon = $BaseModBox/ModButton/VBoxContainer/HBoxContainer/VBoxContainer/Library
onready var button_children_icon = $BaseModBox/ModButton/VBoxContainer/HBoxContainer/VBoxContainer/Children
onready var button_children_count = $BaseModBox/ModButton/VBoxContainer/HBoxContainer/VBoxContainer/Children/Count

var button_size : Vector2 = Vector2(0,0)

var SubModBox : PackedScene = load("res://HevLib/ui/mod_menu/mod_list/SubModBox.tscn")

var MAX_SIZE : Vector2 = Vector2(0,0)

var information_nodes : Dictionary = Dictionary()

var pointers : HevLibPointers = ModLoader._savedObjects[0]
var file : File = File.new()


var conflicts : Array = Array()
var dependancies : Array = Array()
var complementary : Array = Array()

var already_pressed : bool = false
var submod_visibility : bool = false

var has_update : bool = false
var has_dep : bool = false
var has_conf : bool = false
var has_links : bool = false
var has_bugreports : bool = false
var has_settings : bool = false

var is_modlet : bool = false
var needs_restart_from_toggling : bool = false
var mod_path : String = ""

func _pressed():
	information_nodes["mod_list"].make_info_default_state()
	
	mod_path = MOD_INFO["file_path"]
	var mod_dir : String = mod_path.get_base_dir() + "/"
	
	if mod_path in pointers.modlet_toggle_restart_requests:
		needs_restart_from_toggling = true
	
	var manifestData : Dictionary = MOD_INFO["manifest"]["manifest_data"]
	already_pressed = false
	var mod_name : String = MOD_INFO["name"]
	if information_nodes["info_name"].text == translateIfCan(mod_name):
		already_pressed = true
	information_nodes["info_name"].text = translateIfCan(mod_name)
	var prio : String = str(MOD_INFO["priority"])
	if "INF" in prio:
		if prio.begins_with("-"):
			prio = "-INF"
		else:
			prio = "INF"
	var ver : String = MOD_INFO["version_data"]["full_version_string"]
	information_nodes["info_version"].text = translateIfCan("HEVLIB_MODMENU_VERSION") % ver
	information_nodes["info_priority"].text = translateIfCan("HEVLIB_MODMENU_PRIO") % prio
	var iconTexture : Texture = null
	if MOD_INFO["mod_icon"]["has_icon_file"]:
		var icon_filepath : String = MOD_INFO["mod_icon"]["icon_path"]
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
	information_nodes["info_icon"].texture = iconTexture
	var id : String = ""
	if manifestData:
		id = manifestData["mod_information"]["id"]
	information_nodes["info_mod_id"].text = id
	var author : String = ""
	if manifestData:
		author = manifestData["mod_information"]["author"]
	information_nodes["info_author"].parse_bbcode(translateIfCan(author))
	if author:
		information_nodes["info_desc_author"].parse_bbcode(translateIfCan(author))
		information_nodes["info_desc_author"].visible = true
		information_nodes["author_header"].visible = true
		information_nodes["author_splitter"].visible = true
	else:
		information_nodes["info_desc_author"].visible = true
		information_nodes["author_header"].visible = true
		information_nodes["author_splitter"].visible = true
	var description : String = ""
	if manifestData:
		description = manifestData["mod_information"]["description"]
	information_nodes["info_desc_text"].parse_bbcode(translateIfCan(description))
	var creditText : String = ""
	if manifestData:
		var creditConcat : PoolStringArray = PoolStringArray()
		for item in manifestData["mod_information"]["credits"]:
			creditConcat.append(translateIfCan(item))
		creditText = creditConcat.join("\n")
	if creditText:
		information_nodes["info_desc_credits"].parse_bbcode(creditText)
		information_nodes["info_desc_credits"].visible = true
		information_nodes["credits_header"].visible = true
		information_nodes["credits_splitter"].visible = true
	else:
		information_nodes["info_desc_credits"].visible = false
		information_nodes["credits_header"].visible = false
		information_nodes["credits_splitter"].visible = false
	information_nodes["links_menu_path"].MOD_INFO = MOD_INFO
	information_nodes["links_menu_path"].update()
	if manifestData:
		var links : Dictionary = manifestData["links"]
		var configs : Dictionary = manifestData["configs"]
		var link_size : int = links.size()
		var config_size : int = configs.size()
		if link_size:
			if "HEVLIB_BUGREPORTS" in links:
				has_bugreports = true
				information_nodes["info_bugreports_button"].visible = true
				information_nodes["info_bugreports_button"].url = links["HEVLIB_BUGREPORTS"].get("URL","")
			else:
				information_nodes["info_bugreports_button"].visible = false
			if has_bugreports and link_size == 1:
				information_nodes["info_links_button"].visible = false
			else:
				information_nodes["info_links_button"].visible = true
				has_links = true
		else:
			information_nodes["info_links_button"].visible = false
			information_nodes["info_bugreports_button"].visible = false
			information_nodes["info_bugreports_button"].url = ""
		if "languages" in manifestData:
			var langData : Dictionary = manifestData["languages"]
			var languages : PoolStringArray = PoolStringArray()
			for lang in langData.keys():
				languages.append(translateIfCan("HEVLIB_MM_TOOLTIP_LANGUAGE_ENTRY") % [TranslationServer.get_locale_name(lang) + " / %s" % lang,langData[lang]])
			if languages:
				information_nodes["info_desc_languages"].parse_bbcode(languages.join("\n"))
				information_nodes["info_desc_languages"].visible = true
				information_nodes["languages_header"].visible = true
				information_nodes["languages_splitter"].visible = true
			else:
				information_nodes["info_desc_languages"].visible = false
				information_nodes["languages_header"].visible = false
				information_nodes["languages_splitter"].visible = false
		else:
			information_nodes["info_desc_languages"].visible = false
			information_nodes["languages_header"].visible = false
			information_nodes["languages_splitter"].visible = false
		
		if config_size:
			has_settings = true
			information_nodes["info_settings_button"].visible = true
			information_nodes["settings_menu"].SELECTED_MOD = mod_name
			information_nodes["settings_menu"].SELECTED_MOD_ID = id
		else:
			information_nodes["info_settings_button"].visible = false
		var changelog : String = manifestData["manifest_definitions"].get("changelog_path","")
		if changelog:
			var c : String = mod_dir + changelog
			if file.file_exists(c):
				information_nodes["info_changelog_button"].visible = true
				information_nodes["changelog_menu"].update_this(c)
			else:
				information_nodes["info_changelog_button"].visible = false
				information_nodes["changelog_menu"].clear()
		else:
			information_nodes["info_changelog_button"].visible = false
			information_nodes["changelog_menu"].clear()
		
	else:
		information_nodes["info_settings_button"].visible = false
		information_nodes["info_links_button"].visible = false
		information_nodes["info_bugreports_button"].visible = false
		information_nodes["info_changelog_button"].visible = false
		information_nodes["languages_header"].visible = false
		information_nodes["languages_splitter"].visible = false
		information_nodes["changelog_menu"].clear()
	if already_pressed:
		var cnt : int = get_child_count()
		if cnt > 1:
			for i in cnt - 1:
				var node : Node = get_child(i + 1)
				node.visible = !node.visible
			submod_visibility = get_child(1).visible
			yield_button_focus()
			_refocus()
	information_nodes["mod_list"].currently_selected_mod_id = id
	var update_data : Dictionary = pointers.needs_updates
	
	if id in update_data.keys():
		information_nodes["updates_button"].visible = true
		information_nodes["updates_button"].hint_tooltip = translateIfCan("HEVLIB_ICON_TOOLTIP_UPDATES") % [
			"%d.%d.%d" % [
				update_data[id]["version"][0],
				update_data[id]["version"][1],
				update_data[id]["version"][2]
			],
			"%d.%d.%d" % [
				update_data[id]["new_version"][0],
				update_data[id]["new_version"][1],
				update_data[id]["new_version"][2]
			]
		]
		has_update = true
	else:
		information_nodes["updates_button"].visible = false
	
	if id in pointers.dependancies_keys:
		information_nodes["dependancies_button"].visible = true
		var cd : String = ""
		for i in pointers.dependancies[id]:
			var mname : String = get_mod_data(i)
			if mname:
				cd += "\n\t" + mname
		information_nodes["dependancies_button"].hint_tooltip = translateIfCan("HEVLIB_ICON_TOOLTIP_DEPENDANCIES") % cd
		has_dep = true
	else:
		information_nodes["dependancies_button"].visible = false
	
	if id in pointers.conflicts_keys:
		information_nodes["conflict_button"].visible = true
		var cd : String = ""
		for i in pointers.conflicts[id]:
			if i is String:
				cd += "\n" + get_mod_data(i)
			elif i is Array or i is PoolStringArray:
				if i:
					cd += "\n" + get_mod_data(i[0])
			elif i is Dictionary:
				cd += "\n" + get_mod_data(str(i.get("mod_id","")))
		information_nodes["conflict_button"].hint_tooltip = translateIfCan("HEVLIB_ICON_TOOLTIP_CONFLICT") % cd
		has_conf = true
	else:
		information_nodes["conflict_button"].visible = false
	
	is_modlet = MOD_INFO["mod_type"] == "modlet"
	if is_modlet:
		information_nodes["toggle_modlet_button"].change_modlet_to(self,mod_path)
	information_nodes["toggle_modlet_box"].visible = is_modlet
	
	
	focus_button_neighbours(true)

func get_mod_data(data):
	var mname : String = ""
	if data is String:
		if data:
			mname = data
	elif data is Array or data is PoolStringArray:
		var names : String = ""
		for r in data:
			if r is String:
				if r:
					if names:
						names += " OR %s" % r
					else:
						names = r
			elif r is Dictionary:
				var rn : String = r.get("mod_id",r.get("mod_main",""))
				var minVer = null
				var maxVer = null
				if ("minimum_version" in r or "min_version" in r):
					var minimum = r.get("minimum_version",r.get("min_version",null))
					if minimum is Array or minimum is PoolIntArray:
						if minimum.size() > 2:
							minVer = minimum
					elif minimum is Dictionary:
						var minarr : Vector3 = Vector3.ZERO
						minarr.x = int(minimum.get("major",0))
						minarr.y = int(minimum.get("minor",0))
						minarr.z = int(minimum.get("bugfix",0))
						minVer = minarr
				if ("maximum_version" in r or "max_version" in r):
					var minimum = r.get("maximum_version",r.get("max_version",null))
					if minimum is Array or minimum is PoolIntArray:
							if minimum.size() > 2:
								maxVer = minimum
					elif minimum is Dictionary:
						var minarr : Vector3 = Vector3.ZERO
						minarr.x = int(minimum.get("major",0))
						minarr.y = int(minimum.get("minor",0))
						minarr.z = int(minimum.get("bugfix",0))
						maxVer = minarr
				var additional : String = ""
				if minVer != null:
					additional = "min ver %d.%d.%d" % [minVer[0],minVer[1],minVer[2]]
				if maxVer:
					if additional:
						additional += " through "
					additional += "max ver %d.%d.%d" % [maxVer[0],maxVer[1],maxVer[2]]
				if additional:
					rn += " (%s)" % additional
				if rn:
					if names:
						names += " OR %s" % rn
					else:
						names = rn
		mname = names
	elif data is Dictionary:
		var rn : String = data.get("mod_id",data.get("mod_main",""))
		var minVer = null
		var maxVer = null
		if ("minimum_version" in data or "min_version" in data):
			var minimum = data.get("minimum_version",data.get("min_version",null))
			if minimum is Array or minimum is PoolIntArray:
				if minimum.size() > 2:
					minVer = minimum
			elif minimum is Vector3:
				minVer = minimum
			elif minimum is Dictionary:
				var minarr : Vector3 = Vector3.ZERO
				minarr.x = int(minimum.get("major",0))
				minarr.y = int(minimum.get("minor",0))
				minarr.z = int(minimum.get("bugfix",0))
				minVer = minarr
		if ("maximum_version" in data or "max_version" in data):
			var minimum = data.get("maximum_version",data.get("max_version",null))
			if minimum is Array or minimum is PoolIntArray:
				if minimum.size() > 2:
					minVer = minimum
			elif minimum is Vector3:
				minVer = minimum
			elif minimum is Dictionary:
				var minarr : Vector3 = Vector3.ZERO
				minarr.x = int(minimum.get("major",0))
				minarr.y = int(minimum.get("minor",0))
				minarr.z = int(minimum.get("bugfix",0))
				minVer = minarr
		var additional : String = ""
		if minVer != null:
			additional = "min ver %d.%d.%d" % [minVer[0],minVer[1],minVer[2]]
		if maxVer:
			if additional:
				additional += " through "
			additional += "max ver %d.%d.%d" % [maxVer[0],maxVer[1],maxVer[2]]
		if additional:
			rn += " (%s)" % additional
		if rn:
			mname = rn
	return mname

var children : Dictionary = Dictionary()
func _ready():
	if "children" in MOD_INFO.keys():
		children = MOD_INFO["children"]
	
	for i in children:
		var pdata : Dictionary = children[i]
		var panel : Node = SubModBox.instance()
		var pname : String = pdata["name"]
		var iconTexture : Texture = null
		if pdata["mod_icon"]["has_icon_file"]:
			var icon_filepath : String = pdata["mod_icon"]["icon_path"]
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
		panel.get_node("Icon").texture = iconTexture
		panel.get_node("ModButton/VBoxContainer/HBoxContainer/LABELS/NAME").text = translateIfCan(pname)
		if pdata["manifest"]["has_manifest"]:
			panel.get_node("ModButton/VBoxContainer/HBoxContainer/LABELS/BRIEF").text = translateIfCan(pdata["manifest"]["manifest_data"]["mod_information"]["brief"])
		else:
			panel.get_node("ModButton/VBoxContainer/HBoxContainer/LABELS/BRIEF").text = ""
		panel.name = pname
		panel.visible = false
		add_child(panel)

var ID : String = ""


func _draw():
	MAX_SIZE = Vector2(get_parent().rect_size.x,130) - Vector2(4,0)
	button_lib_icon.visible = false
	button_children_icon.visible = false
	icon_complementary.visible = false
	icon_conflicts.visible = false
	icon_dependancies.visible = false
	icon_updates.visible = false
	
	mod_path = MOD_INFO["file_path"]
	is_modlet = MOD_INFO["mod_type"] == "modlet"
	
	if mod_path in pointers.modlet_toggle_restart_requests:
		needs_restart_from_toggling = true
	
	var update_data : Dictionary = pointers.needs_updates
	
	if ID in update_data.keys():
		icon_updates.visible = true
		icon_updates.hint_tooltip = translateIfCan("HEVLIB_ICON_TOOLTIP_UPDATES") % [
			"%d.%d.%d" % [
				update_data[ID]["version"][0],
				update_data[ID]["version"][1],
				update_data[ID]["version"][2]
			],
			"%d.%d.%d" % [
				update_data[ID]["new_version"][0],
				update_data[ID]["new_version"][1],
				update_data[ID]["new_version"][2]
			]
		]
	else:
		icon_updates.visible = false
	if ID in pointers.conflicts_keys:
		icon_conflicts.visible = true
		var cd : String = ""
		for i in pointers.conflicts[ID]:
			cd += "\n" + get_mod_data(i)
		icon_conflicts.hint_tooltip = translateIfCan("HEVLIB_ICON_TOOLTIP_CONFLICT") % cd
	else:
		icon_conflicts.visible = false
	if ID in pointers.dependancies_keys:
		icon_dependancies.visible = true
		var cd : String = ""
		for i in pointers.dependancies[ID]:
			cd += "\n" + get_mod_data(i)
		icon_dependancies.hint_tooltip = translateIfCan("HEVLIB_ICON_TOOLTIP_DEPENDANCIES") % cd
	else:
		icon_dependancies.visible = false
	if ID in pointers.complementary_keys:
		icon_complementary.visible = true
		var cd : String = ""
		for i in pointers.complementary[ID]:
			cd += "\n" + pointers.ManifestV2.__get_mod_by_id(i)["name"]
		icon_complementary.hint_tooltip = translateIfCan("HEVLIB_ICON_TOOLTIP_COMPLEMENTARY") % cd
	else:
		icon_complementary.visible = false
	
	
	button_box.rect_size.x = button.rect_size.x - 4
	button_box.rect_size.y = 94
	
	var disabled_text : String = ""
	var is_disabled : bool = false
	if is_modlet:
		if not MOD_INFO["enabled"]:
			is_disabled = true
			if needs_restart_from_toggling:
				disabled_text = translateIfCan("HEVLIB_MODMENU_MODNAME_DISABLED_NEEDS_RESTART") + " "
			else:
				disabled_text = translateIfCan("HEVLIB_MODMENU_MODNAME_DISABLED") + " "
		elif needs_restart_from_toggling:
			disabled_text = translateIfCan("HEVLIB_MODMENU_MODNAME_ENABLED_NEEDS_RESTART") + " "
	
	var mod_name : String = disabled_text + translateIfCan(MOD_INFO["name"])
	var prio : String = str(MOD_INFO["priority"])
	if "INF" in prio:
		if prio.begins_with("-"):
			prio = "-INF"
		else:
			prio = "INF"
	var version_arr : Array = MOD_INFO["version_data"]["full_version_array"]
	var version_print : String = MOD_INFO["version_data"]["full_version_string"]
	var iconTexture : Texture = null
	if MOD_INFO["mod_icon"]["has_icon_file"]:
		var icon_filepath : String = MOD_INFO["mod_icon"]["icon_path"]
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
	var is_library : bool = MOD_INFO["library_information"]["is_library"]
	var always_display : bool = false
	if is_library:
		always_display = MOD_INFO["library_information"]["always_display"]
	var manifest : Dictionary = MOD_INFO["manifest"]
	if is_library:
		button_lib_icon.visible = true
	button_label.text = translateIfCan(mod_name)
	if is_disabled:
		get_child(0).modulate = Color(0.5,0.5,0.5,1)
	else:
		get_child(0).modulate = Color(1,1,1,1)
	icon_node.texture = iconTexture
	var tooltip_text : String = translateIfCan("HEVLIB_MM_TOOLTIP_HEADER")

	var md : Dictionary = manifest["manifest_data"]
	if md:
		ID = md["mod_information"]["id"]
		
	tooltip_text += "\n" + translateIfCan("HEVLIB_MM_TOOLTIP_MV") % manifest["manifest_version"]
	if ID:
		tooltip_text += "\n" + translateIfCan("HEVLIB_MM_TOOLTIP_ID") % ID
		if ID == "kodera.vanilla":
			var tex : StreamTexture = StreamTexture.new()
			tex.load_path = "res://HevLib/ui/mod_menu/vanilla/kodera.stex"
			button_lib_icon.texture = tex
			button_lib_icon.modulate = Color(1,1,1,1)
			button_lib_icon.visible = true
	var zip : String = MOD_INFO["zip"]
	if zip:
		tooltip_text += "\n" + translateIfCan("HEVLIB_MM_TOOLTIP_ZIP") % zip
	
	var manifestData : Dictionary = MOD_INFO["manifest"]["manifest_data"]
	var brief : String = ""
	if manifestData:
		brief = translateIfCan(manifestData["mod_information"]["brief"])
	button_brief.text = brief
	
	if is_library:
		visible = is_library and (pointers.ConfigDriver.__get_value("HevLib","HEVLIB_CONFIG_SECTION_DRIVERS","show_hidden_libraries",false) or always_display)
		tooltip_text += ("\n" + translateIfCan("HEVLIB_MM_TOOLTIP_LIBRARY") % [is_library,always_display])
	
	
	button.hint_tooltip = tooltip_text
	
	if is_visible_in_tree():
		if get_position_in_parent() == 0:
			button.grab_focus()
	
	if children:
		button_children_icon.visible = true
		button_children_count.visible = true
		button_children_count.text = "%s" % children.size()
		
		handle_sub_mods()

func _input(event):
	if Input.is_action_just_pressed("ui_focus_next") or Input.is_action_just_pressed("ui_focus_prev"):
		var foc : Control = get_focus_owner()
		var select : Node = ModContainer.get_node(NodePath("../ModInfo/DESC"))
		if foc == button:
			select.grab_focus()
			get_viewport().set_input_as_handled()

onready var desc_box = ModContainer.get_node(NodePath("../ModInfo/DESC"))

func get_button(pos):
	return get_parent().get_child(pos).get_node("BaseModBox/ModButton")

func _refocus():
	var parent : Node = get_parent()
	MAX_SIZE = Vector2(parent.rect_size.x,130) - Vector2(4,0)
	button_box.rect_size.x = button.rect_size.x - 4
	button_box.rect_size.y = 94
	focus_button_neighbours(false)
	yield(pointers,"process_tick")
	if is_visible_in_tree():
		update()

func focus_button_neighbours(on_press : bool):
	var mb : NodePath = button.get_path_to(button)
	button.focus_neighbour_left = mb
	button.focus_neighbour_right = button.get_path_to(desc_box)
	button.focus_next = button.get_path_to(desc_box)
	button.focus_previous = button.get_path_to(desc_box)
	
	
	var pos : int = get_position_in_parent()
	var end_pos : int = get_parent().get_node("HEVLIB_NODE_SEPARATOR_IGNORE_PLS").get_position_in_parent()
	if submod_visibility:
		if pos == 0:
			button.focus_neighbour_top = button.get_path_to(filter_button)
			button.focus_neighbour_bottom = button.get_path_to(get_child(1).get_node("ModButton"))
			get_button(pos+1).focus_neighbour_top = get_button(pos+1).get_path_to(get_child(get_child_count() - 1).get_node("ModButton"))
		elif pos + 1 == end_pos:
			button.focus_neighbour_top = button.get_path_to(get_button(pos-1))
			button.focus_neighbour_bottom = button.get_path_to(get_child(1).get_node("ModButton"))
			get_node(openMods_button).focus_neighbour_top = get_node(openMods_button).get_path_to(get_child(get_child_count() - 1).get_node("ModButton"))
		else:
			button.focus_neighbour_top = button.get_path_to(get_button(pos-1))
			button.focus_neighbour_bottom = button.get_path_to(get_child(1).get_node("ModButton"))
			get_button(pos+1).focus_neighbour_top = get_button(pos+1).get_path_to(get_child(get_child_count() - 1).get_node("ModButton"))
	else:
		if pos == 0:
			button.focus_neighbour_top = button.get_path_to(filter_button)
			button.focus_neighbour_bottom = button.get_path_to(get_button(pos+1))
			get_button(pos+1).focus_neighbour_top = get_button(pos+1).get_path_to(button)
		elif pos + 1 == end_pos:
			button.focus_neighbour_top = button.get_path_to(get_button(pos-1))
			button.focus_neighbour_bottom = button.get_path_to(get_node(openMods_button))
			get_node(openMods_button).focus_neighbour_top = get_node(openMods_button).get_path_to(button)
		else:
			button.focus_neighbour_top = button.get_path_to(get_button(pos-1))
			button.focus_neighbour_bottom = button.get_path_to(get_button(pos+1))
			get_button(pos+1).focus_neighbour_top = get_button(pos+1).get_path_to(button)
	
	
	if on_press:
		if has_links:
			information_nodes["info_desc"].focus_neighbour_top = NodePath("../LINKBOX/LINKS")
		elif has_bugreports:
			information_nodes["info_desc"].focus_neighbour_top = NodePath("../LINKBOX/BUGREPORTS")
		elif is_modlet:
			information_nodes["info_desc"].focus_neighbour_top = NodePath("../Header/MODLET_TOGGLE/TOGGLE_MODLET")
		elif has_settings:
			information_nodes["info_desc"].focus_neighbour_top = NodePath("../Header/SETTINGS/SETTINGS")
		else:
			information_nodes["info_desc"].focus_neighbour_top = NodePath("../../SPLIT/ListHeader/OptionButtonBox/DOWNLOAD")
		if has_update:
			information_nodes["info_desc"].focus_neighbour_top = NodePath("../WarningButtons/UB")
		elif has_dep:
			information_nodes["info_desc"].focus_neighbour_top = NodePath("../WarningButtons/DB")
		elif has_conf:
			information_nodes["info_desc"].focus_neighbour_top = NodePath("../WarningButtons/CFB")
		if has_settings:
			if is_modlet:
				information_nodes["info_settings_button"].focus_neighbour_left = NodePath("../../MODLET_TOGGLE/TOGGLE_MODLET")
				information_nodes["info_settings_button"].focus_previous = NodePath("../../MODLET_TOGGLE/TOGGLE_MODLET")
			else:
				information_nodes["info_settings_button"].focus_neighbour_left = NodePath("../../../../SPLIT/ListHeader/OptionButtonBox/DOWNLOAD")
				information_nodes["info_settings_button"].focus_previous = NodePath("../../../../SPLIT/ListHeader/OptionButtonBox/DOWNLOAD")


var isfocus : bool = false


export (NodePath) var filter_button_path = NodePath("../../../../ListHeader/OptionButtonBox/FILTER")
onready var filter_button = get_node(filter_button_path)

export (NodePath) var openMods_button = NodePath("../../../../../../FooterButtons/OpenFolder")

export (NodePath) var mod_menu_panel_path = NodePath("../../../../../../../../..")
onready var mod_menu_panel = get_node(mod_menu_panel_path)

export (NodePath) var filterContainerPath = NodePath("../../../../../../../../../FilterPopup/base/FilterContainer")
onready var filter_container = get_node(filterContainerPath)

const cache_folder = "user://cache/menu_filter_cache.json"

func _process(_delta : float):
	handle_sub_mods()
	if mod_menu_panel and mod_menu_panel.visible:
		var manifestData : Dictionary = MOD_INFO["manifest"]["manifest_data"]
		var check_against : String = MOD_INFO["name"].to_upper()
		var id_against : String = ""
		if manifestData:
			id_against = manifestData["mod_information"]["id"].to_upper()
		var current_selection : String = filter_button.keys_pressed
		
		if all_tags:
			file.open(cache_folder,File.READ)
			var filter_data : Array = JSON.parse(file.get_as_text()).result
			file.close()
			if filter_data:
				var tag_visible : bool = false
				for tag in all_tags:
					if not tag in filter_data:
						var tag_mods : Array = all_tags[tag]
						for md in tag_mods:
							if md.to_upper() == id_against:
								tag_visible = true
				visible = tag_visible
			else:
				visible = true
			if visible:
				if current_selection:
					if check_against.countn(current_selection) or id_against.countn(current_selection):
						visible = true
					else:
						visible = false
				else:
					visible = true
	var btnResize : Vector2 = Vector2($BaseModBox.rect_size.x - $BaseModBox/ModButton.rect_position.x,$BaseModBox.rect_size.y)
	$BaseModBox/ModButton.rect_size = btnResize
	button_box.rect_size.x = button.rect_size.x - 4
	button_box.rect_size.y = 94

func _visibility_changed():
	MAX_SIZE = Vector2(get_parent().rect_size.x,130) - Vector2(4,0)
	button_box.rect_size.x = button.rect_size.x - 4
	button_box.rect_size.y = 94
	_refocus()
	handle_sub_mods()
	if is_visible_in_tree():
		if get_position_in_parent() == 0:
			
			button.grab_focus()

func handle_sub_mods():
	var panels : int = get_child_count()
	if panels > 1:
		for i in panels - 1:
			var panel : Node = get_child(i + 1)
			if panel.visible:
				panel.get_node("ModButton/VBoxContainer").rect_size.x = panel.get_node("ModButton").rect_size.x - 4

var all_tags : Dictionary = pointers.ManifestV2.__get_tags()

func yield_button_focus():
	yield(pointers,"process_tick")
	button.grab_focus()

var modTranslations : Dictionary = Dictionary()
var fetchedModTranslations : bool = false

var tlCache : Dictionary = Dictionary()
func translateIfCan(translation : String):
	if translation:
		if translation in tlCache:
			return tlCache[translation]
		else:
			var newTL : String = TranslationServer.translate(translation)
			if newTL == translation:
				var current_locale : String = Settings.cfg.locale.language
				var master_locale : String = MOD_INFO["master_locale"]
				if not fetchedModTranslations:
					if "REPLACE_TRANSLATIONS.gd" in MOD_INFO["drivers"]:
						modTranslations = MOD_INFO["drivers"]["REPLACE_TRANSLATIONS.gd"].get("TRANSLATIONS",{})
					fetchedModTranslations = true
				if current_locale in modTranslations:
					var tlData : Dictionary = modTranslations[current_locale]
					if translation in tlData.keys():
						var rt = tlData[translation]
						if rt is Dictionary:
							newTL = rt.get("string",newTL)
						elif rt is String:
							newTL = rt
				if current_locale != master_locale and master_locale in modTranslations:
					var tlData : Dictionary = modTranslations[master_locale]
					if translation in tlData.keys():
						var rt = tlData[translation]
						if rt is Dictionary:
							newTL = rt.get("string",newTL)
						elif rt is String:
							newTL = rt
			tlCache[translation] = newTL
			return newTL
	return ""
