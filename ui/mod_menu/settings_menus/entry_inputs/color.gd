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

var volatile : bool = false

onready var label_button : Button = $Label/LABELBUTTON
onready var name_label : Label = $Label
onready var color_button : ColorPicker = $CheckButton
onready var reset_button : Button = $reset

func _ready():
	var value = pointers.ConfigDriver.__get_value(CONFIG_MOD,CONFIG_SECTION,CONFIG_ENTRY)
	if value == null:
		Tool.remove(self)
	volatile = CONFIG_DATA.get("require_restart",false)
	if CONFIG_DATA.get("edit_alpha",true):
		color_button.edit_alpha = true
	else:
		value.a = 1
	name_label.text = CONFIG_DATA.get("name","COLOR_MISSING_NAME")
	color_button.color = value
	var desc : String = CONFIG_DATA.get("description","")
	if volatile:
		if desc:
			desc = TranslationServer.translate(desc) + "\n\n" + TranslationServer.translate("HEVLIB_SETTING_REQUIRES_RESTART")
		else:
			desc = "HEVLIB_SETTING_REQUIRES_RESTART"
	label_button.hint_tooltip = desc
	add_to_group("hevlib_settings_tab",true)

func _toggled(color):
	if volatile and pointers.ConfigDriver.__get_value(CONFIG_MOD,CONFIG_SECTION,CONFIG_ENTRY) != color:
		triggerVolatile()
	pointers.ConfigDriver.__store_value(CONFIG_MOD,CONFIG_SECTION,CONFIG_ENTRY,color)
	get_tree().call_group("hevlib_settings_tab","recheck_availability")

func recheck_availability():
	yield(pointers,"process_tick")
	var col : Color = Color(pointers.ConfigDriver.__get_value(CONFIG_MOD,CONFIG_SECTION,CONFIG_ENTRY))
	if not CONFIG_DATA.get("edit_alpha",true):
		col.a = 1
	color_button.color = col
	if color_button.color != CONFIG_DATA.get("default",Color(1,1,1,1)):
		reset_button.visible = true
		label_button.focus_neighbour_right = label_button.get_path_to(reset_button)
		color_button.focus_neighbour_left = label_button.get_path_to(reset_button)
	else:
		reset_button.visible = false
		label_button.focus_neighbour_right = label_button.get_path_to(color_button)
		color_button.focus_neighbour_left = label_button.get_path_to(label_button)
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
					color_button.modulate = Color(0.6,0.6,0.6,1)
					color_button.disabled = true
				else:
					reset_button.modulate = Color(1,1,1,1)
					reset_button.disabled = false
					color_button.modulate = Color(1,1,1,1)
					color_button.disabled = false
			else:
				if true_valids:
					reset_button.modulate = Color(1,1,1,1)
					reset_button.disabled = false
					color_button.modulate = Color(1,1,1,1)
					color_button.disabled = false
				else:
					reset_button.modulate = Color(0.6,0.6,0.6,1)
					reset_button.disabled = true
					color_button.modulate = Color(0.6,0.6,0.6,1)
					color_button.disabled = true
	else:
		reset_button.modulate = Color(1,1,1,1)
		reset_button.disabled = false
		color_button.modulate = Color(1,1,1,1)
		color_button.disabled = false

func _reset_pressed():
	var defaultVal : Color = CONFIG_DATA.get("default",Color.white)
	if not CONFIG_DATA.get("edit_alpha",true):
		defaultVal.a = 1
	if volatile and pointers.ConfigDriver.__get_value(CONFIG_MOD,CONFIG_SECTION,CONFIG_ENTRY) != defaultVal:
		triggerVolatile()
	color_button.color = defaultVal
	pointers.ConfigDriver.__store_value(CONFIG_MOD,CONFIG_SECTION,CONFIG_ENTRY,defaultVal)
	color_button.grab_focus()
	get_tree().call_group("hevlib_settings_tab","recheck_availability")

func _draw():
	refocus()

func refocus():
	label_button.rect_size = name_label.rect_size
	if is_visible_in_tree():
		yield(pointers,"process_tick")
		pointers.ConfigDriver.set_button_focus(self,color_button)
	

func _visibility_changed():
	if get_position_in_parent() == 0:
		label_button.grab_focus()
	refocus()

func triggerVolatile():
	pointers.has_updated = true

# Color picker node. _picker_created must have been ran for this to be filled.
var picker : ColorPicker = null

# Color picker components. _picker_created must have been ran for these to be filled.
var rslider : HSlider = null
var rspinbox : SpinBox = null
var gslider : HSlider = null
var gspinbox : SpinBox = null
var bslider : HSlider = null
var bspinbox : SpinBox = null
var aslider : HSlider = null
var aspinbox : SpinBox = null
var hsvtoggle : Control = null
var rawtoggle : Control = null
var hexlabel : Control = null
var hexlineedit : Control = null
func _picker_created():
	picker = color_button.get_picker()
	picker.presets_enabled = false
	picker.presets_visible = false
	picker.rect_min_size = picker.rect_size
	
	rslider = picker.get_child(4).get_child(0).get_child(1)  # Red/Hue slider
	rspinbox = picker.get_child(4).get_child(0).get_child(2)  # Red/Hue spinbox
	gslider = picker.get_child(4).get_child(1).get_child(1)  # Green/Saturation slider
	gspinbox = picker.get_child(4).get_child(1).get_child(2)  # Green/Saturation spinbox
	bslider = picker.get_child(4).get_child(2).get_child(1)  # Blue/Value slider
	bspinbox = picker.get_child(4).get_child(2).get_child(2)  # Blue/Value spinbox
	aslider = picker.get_child(4).get_child(3).get_child(1)  # Alpha slider
	aspinbox = picker.get_child(4).get_child(3).get_child(2)  # Alpha slider
	hsvtoggle = picker.get_child(4).get_child(4).get_child(0)  # HSV toggle
	rawtoggle = picker.get_child(4).get_child(4).get_child(1)  # "Raw" toggle
	hexlabel = picker.get_child(4).get_child(4).get_child(2)  # Hex '#' label (why focus_mode == 2??)
	hexlineedit = picker.get_child(4).get_child(4).get_child(3)  # Hex LineEdit
	
	rslider.focus_mode = 2
	rspinbox.focus_mode = 2
	gslider.focus_mode = 2
	gspinbox.focus_mode = 2
	bslider.focus_mode = 2
	bspinbox.focus_mode = 2
	aslider.focus_mode = 2
	aspinbox.focus_mode = 2
	hsvtoggle.focus_mode = 2
	rawtoggle.focus_mode = 2
	hexlineedit.focus_mode = 2
	
	rslider.focus_neighbour_right = rslider.get_path_to(rspinbox)
	rslider.focus_neighbour_bottom = rslider.get_path_to(gslider)
	gslider.focus_neighbour_top = gslider.get_path_to(rslider)
	gslider.focus_neighbour_right = gslider.get_path_to(gspinbox)
	gslider.focus_neighbour_bottom = gslider.get_path_to(bslider)
	bslider.focus_neighbour_top = bslider.get_path_to(gslider)
	bslider.focus_neighbour_right = bslider.get_path_to(bspinbox)
	bslider.focus_neighbour_bottom = bslider.get_path_to(aslider)
	aslider.focus_neighbour_top = aslider.get_path_to(bslider)
	aslider.focus_neighbour_right = aslider.get_path_to(aspinbox)
	aslider.focus_neighbour_bottom = aslider.get_path_to(hsvtoggle)
	
	picker.connect("visibility_changed",self,"picker_showing",[picker])

func picker_showing(pc : ColorPicker):
	if pc and pc.is_visible_in_tree():
		yield(pointers,"process_tick")
		pc.get_child(4).get_child(0).get_child(1).grab_focus()
	else:
		color_button.grab_focus()

func _input(event : InputEvent):
	if picker and picker.is_visible_in_tree() and event is InputEventJoypadMotion:
		if (event.axis == JOY_AXIS_0 or event.axis == JOY_AXIS_2):
			if abs(event.axis_value) > 0.5:
				var av : float = event.axis_value
				scale = int(round(clamp((abs(av) * 2.0) - 0.5,0,1) * 3)) * sign(av)
			else:
				scale = 0.0
var scale = 0.0
func _physics_process(delta):
	var cfocus : Control = get_focus_owner()
	if cfocus == rslider:
		var current : float = rslider.value
		if picker.raw_mode:
			rslider.value = clamp(current + (scale / 255.0),0.0,100.0)
		else:
			rslider.value = clamp(current + scale,0,255)
	elif cfocus == gslider:
		var current : float = gslider.value
		if picker.raw_mode:
			gslider.value = clamp(current + (scale / 255.0),0.0,100.0)
		else:
			gslider.value = clamp(current + scale,0,255)
	elif cfocus == bslider:
		var current : float = bslider.value
		if picker.raw_mode:
			bslider.value = clamp(current + (scale / 255.0),0.0,100.0)
		else:
			bslider.value = clamp(current + scale,0,255)
	elif cfocus == aslider:
		var current : float = aslider.value
		if picker.raw_mode:
			aslider.value = clamp(current + (scale / 255.0),0.0,1.0)
		else:
			aslider.value = clamp(current + scale,0,255)

func get_focusable(direction : int = 0):
	return color_button

func get_label(direction : int = 0):
	return label_button

func get_reset(direction : int = 0):
	return reset_button
