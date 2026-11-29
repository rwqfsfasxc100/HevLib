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
var profiles : Array = Array()
var display : Array = Array()

var current : int = -1

var new : int = -1

var forceReboot : bool = false

onready var profile_selections = $PanelContainer/VBoxContainer/Main/VBoxContainer/ProfileSelections
var c : ConfigFile = ConfigFile.new()
var dir : Directory = Directory.new()

var profiles_dir : String = "user://cfg/.profiles/"
var profiles_setter : String = ".profiles.ini"

func _about_to_show():
	lastFocus = get_focus_owner()
	refresh_list()

func refresh_list():
	profiles = Array()
	display = Array()
	profile_selections.clear()
	profiles = pointers.FolderAccess.__fetch_folder_files(profiles_dir)
	if ".profiles.ini" in profiles:
		profiles.erase(".profiles.ini")
	for i in profiles:
		display.append(i.get_file().get_basename())
	for i in display:
		profile_selections.add_item(i)
	c.load(profiles_dir + profiles_setter)
	current = display.find(c.get_value("profiles","selected","Default"))
	new = current
	c.clear()
	
	$PanelContainer/VBoxContainer/Modify/Delete/Button.disabled = (display.size() <= 1)
	profile_selections.selected = current

func add_profile(txt):
	c.set_value("HevLib/HEVLIB_CONFIG_SECTION_DRIVERS","profile_name",txt)
	c.save(profiles_dir + txt + ".cfg")
	c.clear()
	refresh_list()
	new = display.find(txt)
	profile_selections.selected = new

func rename_profile(txt):
	var old : String = display[profile_selections.selected]
	var oldcfg : String = profiles_dir + old + ".cfg"
	c.load(oldcfg)
	c.set_value("HevLib/HEVLIB_CONFIG_SECTION_DRIVERS","profile_name",txt)
	c.save(profiles_dir + txt + ".cfg")
	c.clear()
	dir.remove(oldcfg)
	refresh_list()
	c.load(profiles_dir + profiles_setter)
	new = display.find(txt)
	c.clear()
	profile_selections.selected = new

func delete_profile():
	var oldpos : int = profile_selections.selected
	if oldpos == 0:
		forceReboot = true
	var old : String = display[profile_selections.selected]
	var oldcfg : String = profiles_dir + old + ".cfg"
	dir.remove(oldcfg)
	var disp2 : Array = display.duplicate(true)
	disp2.erase(old)
	var nv : String = disp2[0]
	refresh_list()
	
	c.set_value("profiles","selected",nv)
	c.save(profiles_dir + profiles_setter)
	c.clear()

func show_menu():
	popup_centered()

func cancel():
	$AnimateAppear.play("hider")
func hider():
	hide()
	refocus()

var lastFocus = null
func refocus():
	if lastFocus and lastFocus.has_method("grab_focus"):
		lastFocus.grab_focus()
	else:
		Debug.l("I have no focus to fall back to!")

func save_selection(index):
	var i : String = profiles[index]
	var conf : String = i.get_file().get_basename()
	
	c.set_value("profiles","selected",conf)
	c.save(profiles_dir + profiles_setter)
	c.clear()
	Settings.restartGame()

func profile_select(index):
	new = index

func save_profile_selection():
	if (new != current) or forceReboot:
		save_selection(new)
	else:
		hide()


