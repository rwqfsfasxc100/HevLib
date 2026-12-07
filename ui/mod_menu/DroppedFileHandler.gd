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

extends Label

onready var modpacks_handle = get_node_or_null(NodePath("../../../../../../../ModpacksMenu/base/VBoxContainer/ApplicableMods"))

var pointers : HevLibPointers = ModLoader._savedObjects[0]
func _ready():
	get_tree().connect("files_dropped",self,"_files_dropped")

export (NodePath) var wait_path
onready var wait : Popup = get_node_or_null(wait_path)
export (NodePath) var wait_btn_path
onready var wait_btn : Button = get_node_or_null(wait_btn_path)

func _files_dropped(files : PoolStringArray,screen : int):
	if is_visible_in_tree() and pointers:
		var last_focus : Control = get_focus_owner()
		wait.popup_centered()
		wait_btn.grab_focus()
		var modpacks : PoolStringArray = PoolStringArray()
		for file in files:
			if file.ends_with(".zip"):
#				var state = pointers.FileAccess.__recompile_mod_zip_async(file,pointers.ConfigDriver.__get_value("HevLib","HEVLIB_CONFIG_SECTION_POINTERS","compile",false))
				var state = pointers.FileAccess.__recompile_mod_zip_async(file,true)
				if state is GDScriptFunctionState:
					yield(state,"completed")
			elif file.ends_with(".dvmodpack"):
				modpacks.append(file)
		yield(get_tree(),"idle_frame")
		wait.hide()
		if last_focus:
			last_focus.grab_focus()
		yield(get_tree(),"idle_frame")
		for file in modpacks:
			if modpacks_handle and modpacks_handle.has_method("_on_OpenPack_file_selected"):
				modpacks_handle._on_OpenPack_file_selected(file)
