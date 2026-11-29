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
var pointers : HevLibPointers = ModLoader._savedObjects[0]

var loaded_scene : Node = null

func _ready():
	var path : String = CONFIG_DATA.get("scene_path","")
	if pointers.DataFormat.__load_if_can(path):
		var scene : PackedScene = pointers.DataFormat.__get_load()
		if scene and scene.can_instance():
			loaded_scene = scene.instance()
			if "display_container" in loaded_scene:
				loaded_scene.display_container = self
			$LMARGIN.rect_min_size.x = CONFIG_DATA.get("left_margin",15)
			$RMARGIN.rect_min_size.x = CONFIG_DATA.get("right_margin",15)
			$MarginContainer.add_child(loaded_scene)
		else:
			var logErr : String = "ERROR: Display panel cannot instance scene from file [%]" % path
			printerr(logErr)
			pointers.l(logErr,"Mod Menu 2 Settings Panel")
			get_parent().remove_child(self)
			Tool.remove(self)
	add_to_group("hevlib_settings_tab",true)

func get_focusable(direction : int = 0):
	if loaded_scene and loaded_scene.has_method("get_focusable"):
		return loaded_scene.get_focusable(direction)
	if direction:
		var pos : int = get_position_in_parent()
		var repos : int = int(clamp(pos + direction,0,get_parent().get_child_count() - 1))
		if repos:
			var change : Control = get_parent().get_child(repos)
			if change and not change == self and change.has_method("get_focusable"):
				return change.get_focusable(direction)
		else:
			var change : Control = get_parent().get_child(clamp(pos - direction,0,get_parent().get_child_count() - 1))
			if change and not change == self and change.has_method("get_focusable"):
				return change.get_focusable(direction)
	else:
		printerr("Focusable fetch direction for [%s] is zero, and it shouldn't be" % ("%s|%s" % [str(self),get_path()]))

func get_label(direction : int = 0):
	if loaded_scene and loaded_scene.has_method("get_label"):
		return loaded_scene.get_label(direction)
	if direction:
		var pos : int = get_position_in_parent()
		var repos : int = int(clamp(pos + direction,0,get_parent().get_child_count() - 1))
		if repos:
			var change : Control = get_parent().get_child(repos)
			if change and not change == self and change.has_method("get_label"):
				return change.get_label(direction)
		else:
			var change : Control = get_parent().get_child(clamp(pos - direction,0,get_parent().get_child_count() - 1))
			if change and not change == self and change.has_method("get_label"):
				return change.get_label(direction)
	else:
		printerr("Label fetch direction for [%s] is zero, and it shouldn't be" % ("%s|%s" % [str(self),get_path()]))

func get_reset(direction : int = 0):
	if loaded_scene and loaded_scene.has_method("get_reset"):
		return loaded_scene.get_reset(direction)
	if direction:
		var pos : int = get_position_in_parent()
		var repos : int = int(clamp(pos + direction,0,get_parent().get_child_count() - 1))
		if repos:
			var change : Control = get_parent().get_child(repos)
			if change and not change == self and change.has_method("get_reset"):
				return change.get_reset(direction)
		else:
			var change : Control = get_parent().get_child(clamp(pos - direction,0,get_parent().get_child_count() - 1))
			if change and not change == self and change.has_method("get_reset"):
				return change.get_reset(direction)
	else:
		printerr("Reset fetch direction for [%s] is zero, and it shouldn't be" % ("%s|%s" % [str(self),get_path()]))
