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

var pointers : HevLibPointers = ModLoader._savedObjects[0]
var offset : Vector2 = Vector2(12,12)

var is_in_game : bool = false

const cache_folder = "user://cache/menu_filter_cache.json"
var file : File = File.new()

onready var mod_list : HBoxContainer = $base/PanelContainer/VBoxContainer/ModContainer/SPLIT/ModList

onready var filter_list : VBoxContainer = $FilterPopup/base/FilterContainer/VBoxContainer/ScrollContainer/VBoxContainer

func _about_to_show():
	file.open(cache_folder,File.WRITE)
	file.store_string("[]")
	file.close()
	for node in filter_list.get_children():
		node.get_node("CheckButton").pressed = true
	mod_list.about_to_show()
	lastFocus = get_focus_owner()
	_on_resize()
	mod_list.hide_mods()
	
func _unhandled_input(event):
	if visible and Input.is_action_just_pressed("ui_cancel"):
		if $WAIT.visible:
			Debug.l("Currently downloading a mod update, not closing wait window.")
		elif $ModpacksMenu/WAIT.visible:
			Debug.l("Currently downloading a mod, not closing wait window.")
		elif $FetchGithub/WAIT.visible:
			Debug.l("Currently downloading a mod, not closing wait window.")
		
		
		elif $MMRestartDialog.visible:
			$MMRestartDialog.hide()
		
		elif $ModpacksMenu/OpenPack.visible:
			$ModpacksMenu/OpenPack.hide()
		elif $ModpacksMenu/SavePack.visible:
			$ModpacksMenu/SavePack.hide()
		
		
		elif $FetchGithub.visible:
			$FetchGithub.cancel()
		elif $URLPopup.visible:
			$URLPopup.cancel()
		elif $FilterPopup.visible:
			$FilterPopup.cancel()
		elif $ModSettingsMenu.visible:
			$ModSettingsMenu.cancel()
		elif $AchievementMenu.visible:
			$AchievementMenu.cancel()
		elif $ConflictMenu.visible:
			$ConflictMenu.hide()
		elif $DependancyMenu.visible:
			$DependancyMenu.hide()
		elif $UpdateDialog.visible:
			$UpdateDialog.hide()
		elif $ProfilesMenu.visible:
			$ProfilesMenu.cancel()
		elif $MMChangelogMenu.visible:
			$MMChangelogMenu.cancel()
		elif $ModpacksMenu.visible:
			$ModpacksMenu.cancel()
		else:
			cancel()
		get_tree().set_input_as_handled()

func show_menu():
	popup()

func cancel():
	$AnimateAppear.play("hider")

onready var restart_menu : Node = $MMRestartDialog

func show_restart_menu():
	var valid = true
	var ps : RigidBody2D = CurrentGame.getPlayerShip()
	if Tool.claim(ps):
		if ps.zone == "rings":
			valid = false
		Tool.release(ps)
	restart_menu.let_restart(valid)
	if pointers.has_updated:
		restart_menu.show()
		return true
	return false

func hider():
	yield(pointers,"process_tick")
	if restart_menu.can_restart:
		if not show_restart_menu():
			hide()
			refocus()
		else:
			hide()
	else:
		hide()
		refocus()

var lastFocus = null
func refocus():
	if lastFocus and lastFocus.has_method("grab_focus"):
		lastFocus.grab_focus()
	else:
		Debug.l("I have no focus to fall back to!")

onready var bn : Node = $base/PanelContainer/VBoxContainer/ModContainer/SPLIT/ModList/ScrollContainer/VBoxContainer

func _on_resize():
	var size: Vector2 = Settings.getViewportSize()
	rect_size = size
	$ColorRect.rect_min_size = size
	$ColorRect.rect_size = size
	$base.rect_min_size = size - offset
	$base.rect_size = size - offset
	$base.rect_position = offset/2
	if bn and bn.get_child_count():
		var buttonnode : Node = bn.get_child(0).get_node_or_null("ModButton")
		if buttonnode:
			buttonnode.grab_focus()

func _ready():
	get_tree().get_root().connect("size_changed", self, "_on_resize")

func _visibility_changed():
	_on_resize()
	if visible:
		$ColorRect.mouse_filter = Control.MOUSE_FILTER_STOP
	else:
		$ColorRect.mouse_filter = Control.MOUSE_FILTER_IGNORE

