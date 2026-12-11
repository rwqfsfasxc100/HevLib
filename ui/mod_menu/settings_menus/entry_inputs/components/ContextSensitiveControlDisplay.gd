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

extends MarginContainer

export (int) var limit = 2
export (String) var action = "ship_main_engine" setget _setAction
export (String) var keyHint = "HINT_KEY_PRESS"
export (PoolStringArray) var actionArray = PoolStringArray()

enum control{
	gamepad, 
	keyMouse, 
	auto, 
	key
}
var pointers:HevLibPointers = ModLoader._savedObjects[0]

export (PackedScene) var keybindDisplay
export (PackedScene) var gamepadKeyDisplay
export (PackedScene) var mouseButtonDisplay
export (PackedScene) var analogAxisDisplay
export (PackedScene) var separator

var defaultModulate
export  var tutorialModulate = Color(4, 4, 4, 1)
	
export  var exceptions = true
export  var tutorial = false
export (control) var forceScheme = control.auto
onready var keys = $Keys

func _input(event):
	if tutorial:
		if action and Input.is_action_pressed(action):
			modulate = tutorialModulate
		else:
			modulate = defaultModulate

func _setAction(to):
	action = to
	actionArray = PoolStringArray([to])
	redisplay()

func _ready():
	if not actionArray:
		actionArray.append(action)
	defaultModulate = modulate
#	redisplay()
	Settings.connect("controlSchemeChaged", self, "redisplay")
	connect("resized", self, "center")
	
	connect("visibility_changed", self, "redisplay")


func center():
	rect_pivot_offset = rect_size / 2

func redisplay():
	recheck_availability()
	return
	if not is_visible_in_tree() or is_queued_for_deletion():
		return
	for c in keys.get_children():
		if c is Control:
			c.queue_free()
	var any : bool = false
	var scheme : int = forceScheme
	if scheme == Settings.control.auto:
		scheme = Settings.controlScheme
		
	var haveKey : bool = false
	var count : int = 0
	var add : Array = Array()
	for a in actionArray:
		for bind in InputMap.get_action_list(a):
			if count > limit - 1:
				break
			
			match scheme:
				Settings.control.keyMouse:
					if bind is InputEventMouseButton:
						var key : Control = mouseButtonDisplay.instance()
						key.key = bind.button_index
						if key.rect_size.x > 0:
							add.append(key)
							count += 1
					if bind is InputEventKey and bind.scancode:
						var key : Control = keybindDisplay.instance()
						key.text = bind.as_text()
						key.showExceptions = exceptions
						haveKey = true
						if key.rect_size.x > 0:
							add.append(key)
							count += 1
				control.key:
					if bind is InputEventKey:
						var key : Control = keybindDisplay.instance()
						key.text = bind.as_text()
						key.showExceptions = exceptions
						haveKey = true
						if key.rect_size.x > 0:
							add.append(key)
							count += 1
				Settings.control.gamepad:
					if bind is InputEventJoypadButton:
						var key : Control = gamepadKeyDisplay.instance()
						key.key = bind.button_index
						if key.rect_size.x > 0:
							add.append(key)
							count += 1
					if bind is InputEventJoypadMotion:
						var key : Control = analogAxisDisplay.instance()
						key.key = bind.axis
						if key.rect_size.x > 0:
							add.append(key)
							count += 1
			
	var first : bool = true
	for i in add:
		if tutorial and not first:
			var sep = separator.instance()
			keys.add_child(sep)

		keys.add_child(i)
		first = false
	
	var player : AnimationPlayer = $Player
	var bob : Sprite = $CenterContainer / C / Bobb
	if tutorial and haveKey:
		player.play("Plomp")
		player.seek(randf() * 3)
		bob.visible = true
		$CenterContainer.hint_tooltip = keyHint
	else:
		player.stop()
		bob.visible = false
		hint_tooltip = ""
	

func _visibility_changed():
	action = get_parent().get_parent().action
	var cfg_dta : Dictionary = get_parent().get_parent().get_parent().get_parent().CONFIG_DATA
	if "hint" in cfg_dta.keys():
		keyHint = cfg_dta["hint"]

func recheck_availability():
	if not is_inside_tree() or not is_visible_in_tree() or is_queued_for_deletion():
		return
	for key in keys.get_children():
		key.visible = false
		Tool.remove(key)
	var pv : Control = get_parent().get_parent()
	var m : String = pv.mod
	var s : String = pv.section
	var a : String = pv.action
	var info : Array = pointers.ConfigDriver.__get_value(m, s, a, Array())
	var infosize : int = info.size()
	for rfs in infosize:
		if rfs:
			var sep : Control = separator.instance()
			keys.add_child(sep)
		var ref = info[rfs]
		if typeof(ref) == TYPE_STRING:
			ref = [ref]
		for iv in ref.size():
			
			var i : String = ref[iv]
			var type : int = OS.find_scancode_from_string(i)
			if i.begins_with("Mouse "):
				var d : Control = mouseButtonDisplay.instance()
				d.key = int(i.get_slice("Mouse ",1))
				d.name = i
				keys.add_child(d)
			elif i.begins_with("JoyButton "):
				var d : Control = gamepadKeyDisplay.instance()
				d.key = int(i.get_slice("JoyButton ",1))
				d.name = i
				keys.add_child(d)
			elif i.begins_with("JoyAxis "):
				var d : Node = analogAxisDisplay.instance()
				var raw : String = i.get_slice("JoyAxis ",1)
				d.key = float(raw)
				d.raw = raw
				d.display_direction = true
				d.name = i
				keys.add_child(d)
			else:
				var d : Control = keybindDisplay.instance()
				d.text = i
				d.name = i
				keys.add_child(d)
			if iv != ref.size() - 1:
				var splitLabel : Label = Label.new()
				splitLabel.set_theme(load("res://hud/TNTRL-theme.tres"))
				splitLabel.size_flags_horizontal = SIZE_EXPAND_FILL
				splitLabel.size_flags_vertical = SIZE_EXPAND_FILL
				splitLabel.rect_size = Vector2(15,14)
				splitLabel.text = "+"
				keys.add_child(splitLabel)
		
		
