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

extends VBoxContainer

onready var wait_popup = get_node_or_null(NodePath("../../../WAIT"))
onready var wait_label = get_node_or_null(NodePath("../../../WAIT/PanelContainer/Button/Label"))
onready var import_button = get_node_or_null(NodePath("../Buttons/Import"))
onready var applicable_list = $ScrollContainer/VBoxContainer
onready var applicable_label:PackedScene = load("res://HevLib/ui/mod_menu/modpacks/ApplicableModLabel.tscn")
onready var root = get_node_or_null("../../..")
var applicable_mods : Dictionary = Dictionary()
var exported_mods : Array = Array()

var http : HTTPRequest = HTTPRequest.new()

var pointers : HevLibPointers = ModLoader._savedObjects[0]
var modPathPrefix : String = ""
func _ready():
	add_child(http)
	var mods : Dictionary = pointers.ManifestV2.__get_mod_data()
	var updatedb_data : Dictionary = pointers.mod_upd_registry
	var updb_keys : Array = updatedb_data.keys()
	for m in pointers.ManifestV2.__get_mod_list_keys():
		var mod : Dictionary = mods[m]
		if mod["manifest"]["has_manifest"]:
			var info : Dictionary = mod["manifest"]["manifest_data"]["mod_information"]
			var id : String = info["id"]
			if id in updb_keys:
				applicable_mods[id] = {"name":info["name"],"download_url":updatedb_data[id]["download_url"]}
				exported_mods.append(id)
	for mod in applicable_mods:
		var m : Dictionary = applicable_mods[mod]
		var label : Node = applicable_label.instance()
		label.set_text(m["name"])
		label.modname = mod
		label.data = m.duplicate(true)
		label.parent = self
		label.name = str(hash(mod))
		applicable_list.add_child(label)
	var gameInstallDirectory : String = OS.get_executable_path().get_base_dir()
	if OS.get_name() == "OSX":
		gameInstallDirectory = gameInstallDirectory.get_base_dir().get_base_dir().get_base_dir()
	modPathPrefix = gameInstallDirectory.plus_file("mods")

func toggled(id : String,how : bool):
	if how:
		if not id in exported_mods:
			exported_mods.append(id)
	else:
		if id in exported_mods:
			exported_mods.erase(id)

func make_valid_modpack() -> Dictionary:
	var out : Dictionary = Dictionary()
	for mod in exported_mods:
		out[mod] = applicable_mods[mod]
	return out

onready var openPack = get_node_or_null(NodePath("../../../OpenPack"))
onready var savePack = get_node_or_null(NodePath("../../../SavePack"))

func _on_Export_pressed():
	var directory : String = pointers.ConfigDriver.__get_value("HevLib","HEVLIB_CONFIG_SECTION_DRIVERS","modpack_last_path","")
	if directory:
		savePack.set_current_dir(directory)
	savePack.set_current_file("modpack.dvmodpack")
	savePack.popup_centered()

var file : File = File.new()

func _on_SavePack_file_selected(path : String):
	pointers.ConfigDriver.__store_value("HevLib","HEVLIB_CONFIG_SECTION_DRIVERS","modpack_last_path",path.get_base_dir() + "/")
	file.open(path,File.WRITE)
	file.store_string(JSON.print(make_valid_modpack()))
	file.close()

var handling : bool = false
func _on_OpenPack_file_selected(path : String):
	if not handling:
		if not root.visible:
			root.show_menu()
		handling = true
		pointers.ConfigDriver.__store_value("HevLib","HEVLIB_CONFIG_SECTION_DRIVERS","modpack_last_path",path.get_base_dir() + "/")
		file.open(path,File.READ)
		var data : Dictionary = JSON.parse(file.get_as_text()).result
		file.close()
		start_downloads(data)
		
func _on_Import_pressed():
	var directory : String = pointers.ConfigDriver.__get_value("HevLib","HEVLIB_CONFIG_SECTION_DRIVERS","modpack_last_path","")
	if directory:
		openPack.set_current_dir(directory)
	openPack.set_current_file("modpack.dvmodpack")
	openPack.popup_centered()

func hide_all():
	openPack.hide()
	savePack.hide()
	root.cancel()

var already_installed : int = 0
func start_downloads(data : Dictionary):
	var currently_installed : PoolStringArray = pointers.ManifestV2.__get_mod_ids()
	mods_to_download.clear()
	already_installed = 0
	current_mod = 0
	for mod in data:
		if not mod in currently_installed:
			var dv : Dictionary = data[mod]
			dv["id"] = mod
			mods_to_download.append(dv)
		else:
			already_installed += 1
	total_downloads = 0
	if mods_to_download:
		wait_popup.popup_centered()
		total_downloads = mods_to_download.size()
		handle_downloads()
var total_downloads : int = 0
var current_mod : int = 0
const zip_folder = "user://cache/updates/zip_cache/"
var mods_to_download : Array = Array()
func handle_downloads():
	var this_mod : Dictionary = mods_to_download.pop_front()
	var github : String = this_mod.get("download_url","")
	if github:
		current_mod += 1
		var id : String = this_mod.get("id","Missing ID")
		current_mod_text = TranslationServer.translate("HEVLIB_MODPACK_DOWNLOADING") % [current_mod,total_downloads,this_mod.get("name",id),id,already_installed]
		var df : String = zip_folder + github.get_file()
		http.download_file = df
		http.request(github)
		var ret : Array = yield(http,"request_completed")
		if ret[0] == OK and ret[1] == 200:
			_downloaded_zip(df)
			return
	_downloaded_zip("")

func _downloaded_zip(filepath : String):
	if filepath:
		var do_compile : bool = pointers.ConfigDriver.__get_value("HevLib","HEVLIB_CONFIG_SECTION_POINTERS","compile",false)
		_get_github_progress("HEVLIB_GITHUB_PROGRESS_WRITE_COMPILE" if do_compile else "HEVLIB_GITHUB_PROGRESS_WRITE",0,0,0)
		var state = pointers.FileAccess.__precache_mod_file(filepath,do_compile)
		if state is GDScriptFunctionState:
			yield(state,"completed")
	if mods_to_download:
		Tool.deferCallInPhysics(self,"handle_downloads")
	else:
		import_button.grab_focus()
		wait_popup.hide()
		handling = true

var download_text : String = ""
var current_mod_text : String = ""
var frameCounter : float = 0.0
func _get_github_progress(response : String,percent : float,bytes_downloaded : int,total_bytes : int):
	var txt : String = ""
	frameCounter = 0.0
	match response:
		"HEVLIB_GITHUB_PROGRESS_DOWNLOADING":
			var c : float = float(bytes_downloaded)
			var t : float = float(total_bytes)
			var c_label : String = "HEVLIB_SIZE_LABEL_BYTES"
			var t_label : String = "HEVLIB_SIZE_LABEL_BYTES"
			if c > 1000:
				c /= 1024
				c_label = "HEVLIB_SIZE_LABEL_KILOBYTES"
				if c > 1000:
					c /=1024
					c_label = "HEVLIB_SIZE_LABEL_MEGABYTES"
			if t > 1000:
				t /= 1024
				t_label = "HEVLIB_SIZE_LABEL_KILOBYTES"
				if t > 1000:
					t /=1024
					t_label = "HEVLIB_SIZE_LABEL_MEGABYTES"
			txt = TranslationServer.translate(response) % [percent,c,TranslationServer.translate(c_label),t,TranslationServer.translate(t_label)]
		"HEVLIB_GITHUB_PROGRESS_DOWNLOADING_ONLY_BYTES":
			var c : float = float(bytes_downloaded)
			var c_label : String = "HEVLIB_SIZE_LABEL_BYTES"
			if c > 1000:
				c /= 1024
				c_label = "HEVLIB_SIZE_LABEL_KILOBYTES"
				if c > 1000:
					c /=1024
					c_label = "HEVLIB_SIZE_LABEL_MEGABYTES"
			txt = TranslationServer.translate(response) % [c,TranslationServer.translate(c_label)]
		_:
			txt = TranslationServer.translate(response)
	if txt:
		download_text = txt

var prev_dt : String = ""
func _process(delta):
	if wait_popup.is_visible_in_tree():
		if frameCounter > 10:
			download_text = ""
		if download_text != prev_dt:
			wait_label.text = current_mod_text + "\n\n" + download_text
			prev_dt = download_text
		frameCounter += delta
