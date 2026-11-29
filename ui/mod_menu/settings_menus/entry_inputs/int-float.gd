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
export (String,"slider","spinbox") var style = "slider"

export (String,"int","float") var val_type = "int"

onready var slider : HSlider = $MarginContainer/slider
onready var label : Label = $Label
onready var spinbox : SpinBox = $MarginContainer/spinbox
onready var SliderLabel : Label = $SliderLabel
onready var focus_button : Button = $MarginContainer/Focus
onready var label_button : Button = $Label/LABELBUTTON
onready var reset_button : Button = $reset
onready var spinbox_focus : PanelContainer = $MarginContainer/spinbox_focus

var volatile : bool = false

var is_int_type : bool = val_type == "int"

func _ready():
	var value = pointers.ConfigDriver.__get_value(CONFIG_MOD,CONFIG_SECTION,CONFIG_ENTRY)
	if value == null:
		Tool.remove(self)
	label.text = CONFIG_DATA.get("name","INTFLOAT_MISSING_NAME")
	
	style = CONFIG_DATA.get("style","slider")
	var minimum : float = float(CONFIG_DATA.get("min",0.0))
	var maximum : float = float(CONFIG_DATA.get("max",10.0))
	var step : float = float(CONFIG_DATA.get("step",1.0))
	slider.min_value = minimum
	slider.max_value = maximum
	slider.step = step
	spinbox.min_value = minimum
	spinbox.max_value = maximum
	spinbox.step = step
	is_int_type = val_type == "int"
	slider.rounded = is_int_type
	spinbox.rounded = is_int_type
	if is_int_type:
		value = round(value)
	if style == "slider":
		spinbox.visible = false
		slider.visible = true
		SliderLabel.visible = true
	else:
		spinbox.visible = true
		slider.visible = false
		SliderLabel.visible = false
	label_button.focus_neighbour_right = get_path_to(focus_button)
	slider.value = value
	spinbox.value = value
	volatile = CONFIG_DATA.get("require_restart",false)
	SliderLabel.text = str(value)
	var desc : String = CONFIG_DATA.get("description","")
	if volatile:
		if desc:
			desc = TranslationServer.translate(desc) + "\n\n" + TranslationServer.translate("HEVLIB_SETTING_REQUIRES_RESTART")
		else:
			desc = "HEVLIB_SETTING_REQUIRES_RESTART"
	label_button.hint_tooltip = desc
	add_to_group("hevlib_settings_tab",true)

func _reset_pressed():
	var val : float = float(CONFIG_DATA.get("default",10.0))
	if volatile:
		if not is_equal_approx(val,float(pointers.ConfigDriver.__get_value(CONFIG_MOD,CONFIG_SECTION,CONFIG_ENTRY))):
			triggerVolatile()
	slider.value = val
	spinbox.value = val
	SliderLabel.text = str(val)
	pointers.ConfigDriver.__store_value(CONFIG_MOD,CONFIG_SECTION,CONFIG_ENTRY,val)
	focus_button.grab_focus()

func _draw():
	refocus()

func refocus():
	if style == "slider":
		spinbox.visible = false
		slider.visible = true
		SliderLabel.visible = true
	else:
		spinbox.visible = true
		slider.visible = false
		SliderLabel.visible = false
	label_button.rect_size = label.rect_size
	if is_visible_in_tree():
		yield(pointers,"process_tick")
		pointers.ConfigDriver.set_button_focus(self,focus_button)

func _value_changed(value):
	if volatile and pointers.ConfigDriver.__get_value(CONFIG_MOD,CONFIG_SECTION,CONFIG_ENTRY) != value:
		triggerVolatile()
	pointers.ConfigDriver.__store_value(CONFIG_MOD,CONFIG_SECTION,CONFIG_ENTRY,value)
	SliderLabel.text = str(value)
	get_tree().call_group("hevlib_settings_tab","recheck_availability")
	refocus()

func _visibility_changed():
	refocus()
	if get_position_in_parent() == 0:
		label_button.grab_focus()

func recheck_availability():
	yield(pointers,"process_tick")
	var v : float = float(pointers.ConfigDriver.__get_value(CONFIG_MOD,CONFIG_SECTION,CONFIG_ENTRY))
	slider.set("value", v)
	SliderLabel.text = str(v)
	spinbox.set("value", v)
	if not is_equal_approx(v,float(CONFIG_DATA.get("default",10.0))):
		reset_button.visible = true
		label_button.focus_neighbour_right = label_button.get_path_to(reset_button)
		reset_button.focus_neighbour_left = reset_button.get_path_to(label_button)
		reset_button.focus_neighbour_right = reset_button.get_path_to(focus_button)
		focus_button.focus_neighbour_left = focus_button.get_path_to(reset_button)
	else:
		reset_button.visible = false
		label_button.focus_neighbour_right = label_button.get_path_to(focus_button)
		focus_button.focus_neighbour_left = focus_button.get_path_to(label_button)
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
					slider.modulate = Color(0.6,0.6,0.6,1)
					SliderLabel.modulate = Color(0.6,0.6,0.6,1)
					slider.editable = false
					spinbox.modulate = Color(0.6,0.6,0.6,1)
					spinbox.editable = false
				else:
					reset_button.modulate = Color(1,1,1,1)
					reset_button.disabled = false
					slider.modulate = Color(1,1,1,1)
					SliderLabel.modulate = Color(1,1,1,1)
					slider.editable = true
					spinbox.modulate = Color(1,1,1,1)
					spinbox.editable = true
			else:
				if true_valids:
					reset_button.modulate = Color(1,1,1,1)
					reset_button.disabled = false
					slider.modulate = Color(1,1,1,1)
					SliderLabel.modulate = Color(1,1,1,1)
					slider.editable = true
					spinbox.modulate = Color(1,1,1,1)
					spinbox.editable = true
				else:
					reset_button.modulate = Color(0.6,0.6,0.6,1)
					reset_button.disabled = true
					slider.modulate = Color(0.6,0.6,0.6,1)
					SliderLabel.modulate = Color(0.6,0.6,0.6,1)
					slider.editable = false
					spinbox.modulate = Color(0.6,0.6,0.6,1)
					spinbox.editable = false
	else:
		reset_button.modulate = Color(1,1,1,1)
		reset_button.disabled = false
		slider.modulate = Color(1,1,1,1)
		SliderLabel.modulate = Color(1,1,1,1)
		slider.editable = true
		spinbox.modulate = Color(1,1,1,1)
		spinbox.editable = true

func _input(event):
	var box : Range = get_specific_rangebox()
	var boxfocus : bool = false
	if box:
		boxfocus = box.has_focus()
	if focus_button.has_focus():
		if Input.is_action_just_pressed("ui_accept"):
			_timeout()
			get_viewport().set_input_as_handled()
	elif boxfocus:
		var action_passed : bool = false
		if Input.is_action_just_pressed("ui_cancel") or Input.is_action_just_pressed("ui_accept"):
			box.focus_mode = Control.FOCUS_NONE
			focus_button.grab_focus()
			get_viewport().set_input_as_handled()
		else:
			var val : float = 0.0
			var step : float = 0.0
			if is_int_type:
				val = round(box.value)
				step = round(box.step)
			else:
				val = float(box.value)
				step = float(box.step)
			if event.is_action_pressed("ui_left"):
				if not box.allow_lesser:
					if val > box.min_value:
						box.value -= step
						action_passed = true
				else:
					box.value -= step
					action_passed = true
			if event.is_action_pressed("ui_right"):
				if not box.allow_greater:
					if val < box.max_value:
						box.value += step
						action_passed = true
				else:
					box.value += step
					action_passed = true
			if action_passed:
				get_viewport().set_input_as_handled()
				get_tree().call_group("hevlib_settings_tab","recheck_availability")
				$Timer.start()

var echo : float = 0.5
var echo_ctr : float = 0.0
var press_ctr : float = 0.0

func _process(delta : float):
	var box : Range = get_specific_rangebox()
	if box and box.has_focus():
		spinbox_focus.visible = style == "spinbox"
		var l : bool = Input.is_action_pressed("ui_left")
		var r : bool = Input.is_action_pressed("ui_right")
		if l or r:
			echo_ctr += delta
			if echo_ctr > echo:
				press_ctr += delta
				if press_ctr > 0.0625:
					press_ctr = 0.0
					var val : float = 0.0
					var step : float = 0.0
					if is_int_type:
						val = round(box.value)
						step = round(box.step)
					else:
						val = float(box.value)
						step = float(box.step)
					if l:
						if not box.allow_lesser:
							if val > box.min_value:
								box.value -= step
						else:
							box.value -= step
					if r:
						if not box.allow_greater:
							if val < box.max_value:
								box.value += step
						else:
							box.value += step
		else:
			echo_ctr = 0.0
			press_ctr = 0.0
	else:
		spinbox_focus.visible = false


func _timeout():
	var box : Range = get_specific_rangebox()
	if box:
		box.focus_mode = Control.FOCUS_ALL
		box.grab_focus()

func triggerVolatile():
	pointers.has_updated = true

func get_focusable(direction : int = 0):
	return focus_button

func get_specific_rangebox() -> Range:
	if style == "slider":
		return slider
	return spinbox
	
func get_label(direction : int = 0):
	return label_button

func get_reset(direction : int = 0):
	return reset_button
