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

var CONFIG_DATA : Dictionary = Dictionary()

var CONFIG_ENTRY : String = ""

var CONFIG_SECTION : String = ""

var CONFIG_MOD : String = ""
var pointers : HevLibPointers= ModLoader._savedObjects[0]

export (String,"string","int") var store_method = "int"

var options : PoolStringArray = PoolStringArray()

var volatile : bool = false

onready var label_button : Button = $Label/LABELBUTTON
onready var name_label : Label = $Label
onready var option_button : OptionButton = $OptionButton
onready var reset_button : Button = $reset

func _ready():
	var value = pointers.ConfigDriver.__get_value(CONFIG_MOD,CONFIG_SECTION,CONFIG_ENTRY)
	if value == null:
		Tool.remove(self)
	volatile = CONFIG_DATA.get("require_restart",false)
	store_method = CONFIG_DATA.get("store_method","int")
	name_label.text = CONFIG_DATA.get("name","OPTION_MISSING_NAME")
	var ct : int = 0
	for opt in PoolStringArray(CONFIG_DATA.get("options",PoolStringArray())):
		option_button.add_item(opt,ct)
		options.append(opt)
		ct += 1
	var desc : String = CONFIG_DATA.get("description","")
	if volatile:
		if desc:
			desc = TranslationServer.translate(desc) + "\n\n" + TranslationServer.translate("HEVLIB_SETTING_REQUIRES_RESTART")
		else:
			desc = "HEVLIB_SETTING_REQUIRES_RESTART"
	option_button.selected = find_int(value)
	label_button.hint_tooltip = desc
	add_to_group("hevlib_settings_tab",true)

func recheck_availability():
	yield(pointers,"process_tick")
	option_button.selected = find_int(pointers.ConfigDriver.__get_value(CONFIG_MOD,CONFIG_SECTION,CONFIG_ENTRY))
	var def : int = find_int(CONFIG_DATA.get("default",find_int(0)))
	if option_button.selected != def:
		reset_button.visible = true
		label_button.focus_neighbour_right = label_button.get_path_to(reset_button)
		option_button.focus_neighbour_left = option_button.get_path_to(reset_button)
	else:
		reset_button.visible = false
		label_button.focus_neighbour_right = label_button.get_path_to(option_button)
		option_button.focus_neighbour_left = option_button.get_path_to(label_button)
	var requirements : PoolStringArray = PoolStringArray(CONFIG_DATA.get("requires_bools",PoolStringArray()))
	if requirements:
		var show : bool = true
		var valid_options : int = 0
		var true_valids : int = 0
		var flip : bool = CONFIG_DATA.get("invert_bool_requirement",false)
		for option in requirements:
			var split : PoolStringArray = option.split("/")
			if split.size() == 3:
				var value = pointers.ConfigDriver.__get_value(split[0],split[1],split[2])
				if value is bool:
					valid_options += 1
					if value:
						true_valids += 1
		if valid_options:
			if flip:
				if true_valids:
					reset_button.modulate = Color(0.6,0.6,0.6,1)
					reset_button.disabled = true
					option_button.modulate = Color(0.6,0.6,0.6,1)
					option_button.disabled = true
				else:
					reset_button.modulate = Color(1,1,1,1)
					reset_button.disabled = false
					option_button.modulate = Color(1,1,1,1)
					option_button.disabled = false
			else:
				if true_valids:
					reset_button.modulate = Color(1,1,1,1)
					reset_button.disabled = false
					option_button.modulate = Color(1,1,1,1)
					option_button.disabled = false
				else:
					reset_button.modulate = Color(0.6,0.6,0.6,1)
					reset_button.disabled = true
					option_button.modulate = Color(0.6,0.6,0.6,1)
					option_button.disabled = true
	else:
		reset_button.modulate = Color(1,1,1,1)
		reset_button.disabled = false
		option_button.modulate = Color(1,1,1,1)
		option_button.disabled = false

func _reset_pressed():
	var defaultVal : int = CONFIG_DATA.get("default",find_int(0))
	if volatile and pointers.ConfigDriver.__get_value(CONFIG_MOD,CONFIG_SECTION,CONFIG_ENTRY) != defaultVal:
			triggerVolatile()
	if store_method == "string":
		option_button.selected = find_int(defaultVal)
	else:
		option_button.selected = defaultVal
	pointers.ConfigDriver.__store_value(CONFIG_MOD,CONFIG_SECTION,CONFIG_ENTRY,defaultVal)
	option_button.grab_focus()
	get_tree().call_group("hevlib_settings_tab","recheck_availability")

func _draw():
	refocus()

func refocus():
	label_button.rect_size = name_label.rect_size
	if is_visible_in_tree():
		yield(pointers,"process_tick")
		pointers.ConfigDriver.set_button_focus(self,option_button)

func _visibility_changed():
	if get_position_in_parent() == 0:
		label_button.grab_focus()
	refocus()


func _on_OptionButton_item_selected(index):
	if store_method == "string":
		var o : String = options[index]
		if volatile and pointers.ConfigDriver.__get_value(CONFIG_MOD,CONFIG_SECTION,CONFIG_ENTRY) != o:
			triggerVolatile()
		pointers.ConfigDriver.__store_value(CONFIG_MOD,CONFIG_SECTION,CONFIG_ENTRY,o)
	else:
		if volatile and pointers.ConfigDriver.__get_value(CONFIG_MOD,CONFIG_SECTION,CONFIG_ENTRY) != index:
			triggerVolatile()
		pointers.ConfigDriver.__store_value(CONFIG_MOD,CONFIG_SECTION,CONFIG_ENTRY,index)
	get_tree().call_group("hevlib_settings_tab","recheck_availability")

func find_int(value):
	var i : int = 0
	if store_method == "string":
		if value in options:
			i = options.find(value)
		else:
			i = 0
	else:
		if value < options.size():
			i = value
		else:
			i = 0
	return i

func triggerVolatile():
	pointers.has_updated = true

func get_focusable(direction : int = 0):
	return option_button

func get_label(direction : int = 0):
	return label_button

func get_reset(direction : int = 0):
	return reset_button
