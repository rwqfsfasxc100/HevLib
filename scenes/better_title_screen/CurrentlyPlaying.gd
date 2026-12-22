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

extends "res://menu/CurrentlyPlaying.gd"

var hl_currhider_uinit : bool = false
func _enter_tree() -> void:
	set_process(false)

onready var pointers : HevLibPointers = ModLoader._savedObjects[0]

var is_ready : bool = false
func _ready():
	if hl_currhider_uinit:
		pointers.log_double_load_error(get_script().resource_path)
	hl_currhider_uinit = true
	set_process(true)
	is_ready = true

func _process(delta : float):
	var groups : Array = CurrentGame.get_tree().get_nodes_in_group("hevlib_mod_menu")
	var mod_menu : Node
	if groups:
		mod_menu = groups[0]
	if not mod_menu:
		mod_menu = CurrentGame.get_tree().get_root().find_node("ModMenu", true, false)
	if mod_menu:
		mod_menu.connect("visibility_changed", self , "display")
	set_process(false)

func display():
	if is_ready:
		var groups : Array = CurrentGame.get_tree().get_nodes_in_group("hevlib_mod_menu")
		var mod_menu : Node = null
		if groups:
			mod_menu = groups[0]
		if not mod_menu:
			mod_menu = CurrentGame.get_tree().get_root().find_node("ModMenu", true, false)
		if mod_menu and mod_menu.visible:
			visible = false
			return
		if pointers.ConfigDriver.__get_value("HevLib", "HEVLIB_CONFIG_SECTION_POINTERS", "show_currently_playing",true):
			.display()
		else:
			visible = false
