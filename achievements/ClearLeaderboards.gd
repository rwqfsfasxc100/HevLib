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

# Leaderboard identifiers
const leaderboards = [
	"best_haul",
	"best_ore",
	"longest_dive",
	"longest_dive_realtime",
	"money_per_day",
	"time",
	"total_money",
]

# Current stat for the popup to reference
var current_stat : String = ""

# Said popup
onready var warning : ConfirmationDialog = $PanelContainer/Control/WipeStatConfirm

# Steam & pointers singletons
onready var steamNode : Node = Engine.get_singleton("Steam") if Engine.has_singleton("Steam") else null
onready var pointers : HevLibPointers = ModLoader._savedObjects[0]

func _ready():
	if steamNode == null:
		# In case of not steam
		for i in $PanelContainer/VBoxContainer/VBoxContainer.get_children():
			i.visible = false
		var label : Label = Label.new()
		label.name = "HEVLIB_NOSTEAM"
		label.text = "HEVLIB_NOSTEAM"
		$PanelContainer/VBoxContainer/VBoxContainer.add_child(label)

# Proper window handling so other panels dont close
func _unhandled_input(event : InputEvent):
	if visible and Input.is_action_just_pressed("ui_cancel"):
		if warning.visible:
			warning.hide()
		else:
			cancel()
		get_tree().set_input_as_handled()

# Refocuser so KB/Joypads can still work after the focused menu closes
var lastFocus : Control = null
func refocus():
	if lastFocus and lastFocus.has_method("grab_focus"):
		lastFocus.grab_focus()
	else:
		pointers.l("Clear Leaderboards: I have no focus to fall back to!")

# Show & hide methods
func show_menu():
	popup_centered()

func cancel():
	hide()
	refocus()
	Tool.remove(self)

# Handler for focus and determining which button to choose
func _about_to_show():
	lastFocus = get_focus_owner()
	var firstBTN : Button = get_node_or_null("PanelContainer/VBoxContainer/VBoxContainer/best_haul/best_haul")
	var closeBTN : Button = get_node_or_null("PanelContainer/VBoxContainer/HBoxContainer/Button")
	if firstBTN.visible:
		firstBTN.grab_focus()
	else:
		closeBTN.grab_focus()

# Stat wipe warning and handler
func showWarning(stat : String):
	current_stat = stat
	warning.dialog_text = TranslationServer.translate("HEVLIB_WIPE_STAT_ARE_YOU_SURE") % stat
	warning.popup_centered()

func _on_WipeStatConfirm_confirmed():
	if steamNode:
		steamNode.keepBest = false
		steamNode.updateLeaderboard(current_stat,0)
		steamNode.keepBest = true

# Connections
# These should probably be refactored to use onready connections at some point
func _on_best_haul_pressed():
	showWarning("best_haul")

func _on_best_ore_pressed():
	showWarning("best_ore")

func _on_longest_dive_pressed():
	showWarning("longest_dive")

func _on_longest_dive_realtime_pressed():
	showWarning("longest_dive_realtime")

func _on_money_per_day_pressed():
	showWarning("money_per_day")

func _on_time_pressed():
	showWarning("time")

func _on_total_money_pressed():
	showWarning("total_money")
