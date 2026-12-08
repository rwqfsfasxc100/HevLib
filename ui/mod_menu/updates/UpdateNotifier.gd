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

extends Popup

export (NodePath) var update_menu_path = NodePath("")
onready var update_menu : Control = get_node(update_menu_path)

var mod_menu : Popup = null

var pointers : HevLibPointers = ModLoader._savedObjects[0]
var file : File = File.new()

func _ready():
	check()
	pointers.connect("_updates_fetched",self,"check")

func check():
	var updates : Dictionary = pointers.needs_updates
	var uKeys : Array = updates.keys()
	if updates:
		var currently_ignored : Dictionary = pointers.ConfigDriver.__get_value("ModMenu2","datastore","ignored_updates",Dictionary())
		for u in currently_ignored.keys():
			if u in uKeys:
				if currently_ignored[u] == "%s.%s.%s" % [updates[u]["new_version"][0],updates[u]["new_version"][1],updates[u]["new_version"][2]]:
					updates.erase(u)
					uKeys.erase(u)
				else:
					currently_ignored.erase(u)
		pointers.ConfigDriver.__store_value("ModMenu2","datastore","ignored_updates",currently_ignored)
		if not (is_visible_in_tree() or update_menu.is_visible_in_tree() or (mod_menu and mod_menu.is_visible_in_tree())):
			show_menu()

func show_menu():
	yield(pointers,"process_tick")
	popup_centered()
	yield(get_tree().create_timer(0.25),"timeout")
	$PanelContainer/VBoxContainer/HBoxContainer/OK/Button.grab_focus()

func cancel():
	hide()

var lastFocus = null
func refocus():
	if lastFocus and lastFocus.has_method("grab_focus"):
		lastFocus.grab_focus()
	else:
		Debug.l("I have no focus to fall back to!")

func _about_to_show():
	lastFocus = get_focus_owner()

func _confirmed():
	update_menu.popup()
	cancel()
	update_menu.lastFocus = lastFocus
