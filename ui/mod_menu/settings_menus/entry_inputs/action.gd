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

var script_path : String = ""

onready var name_label : Label = $Label
onready var label_button : Button = $Label/LABELBUTTON
onready var action_node : Node = $ActionNode
onready var action_button : Button = $Button
onready var reset_button : Button = $reset

func _ready():
	name_label.text = CONFIG_DATA.get("name","ACTION_MISSING_NAME")
	label_button.hint_tooltip = CONFIG_DATA.get("description","")
	script_path = CONFIG_DATA.get("script_path","")
	action_node.set_script(load(script_path))
	action_button.text = CONFIG_DATA.get("button_label","")
	action_button.connect("pressed",action_node,CONFIG_DATA.get("method","_pressed"))
	add_to_group("hevlib_settings_tab",true)

func _pressed():
	get_tree().call_group("hevlib_settings_tab","recheck_availability")

func recheck_availability():
	yield(pointers,"process_tick")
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
					action_button.modulate = Color(0.6,0.6,0.6,1)
					action_button.disabled = true
				else:
					action_button.modulate = Color(1,1,1,1)
					action_button.disabled = false
			else:
				if true_valids:
					action_button.modulate = Color(1,1,1,1)
					action_button.disabled = false
				else:
					action_button.modulate = Color(0.6,0.6,0.6,1)
					action_button.disabled = true
	else:
		action_button.modulate = Color(1,1,1,1)
		action_button.disabled = false

func _draw():
	refocus()

func refocus():
	label_button.rect_size = name_label.rect_size
	if is_visible_in_tree():
		yield(pointers,"process_tick")
		pointers.ConfigDriver.set_button_focus(self,action_button)

func get_focusable(direction : int = 0):
	return action_button

func get_label(direction : int = 0):
	return label_button

func get_reset(direction : int = 0):
	return reset_button
