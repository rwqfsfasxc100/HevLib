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

var pointers : HevLibPointers= ModLoader._savedObjects[0]

var mod_id : String = ""
var mod_name : String = ""
var current_version : String = ""
var new_version : String = ""

var file : File = File.new()
var http : HTTPRequest = HTTPRequest.new()
var patchy_http : HTTPRequest = HTTPRequest.new()
onready var manager = get_parent().get_parent().get_parent().get_parent().get_parent()

onready var changelog_popup : Popup = $Popups/ChangelogPopup
onready var ignore_popup : ConfirmationDialog = $Popups/IgnorePopup
onready var update_popup : ConfirmationDialog = $Popups/UpdatePopup
onready var wait_popup : Popup = $Popups/WAIT

const MB_to_swap_to_patcher = 1 * 1024 * 1024
var dll_skip_ext : PoolStringArray = PoolStringArray(["dll","so","dylib"])

func _ready():
	match OS.get_name():
		"Windows":
			dll_skip_ext.remove(0)
		"Server","X11":
			dll_skip_ext.remove(1)
		"OSX":
			dll_skip_ext.remove(2)
	add_child(http)
	add_child(patchy_http)
	http.connect("request_completed",self,"update_return")
	ignore_popup.dialog_text = TranslationServer.translate("HEVLIB_CONFIRMATION_DIALOGUE_IGNORE_MOD_UPDATE") % [TranslationServer.translate(mod_name),new_version]
	update_popup.dialog_text = TranslationServer.translate("HEVLIB_CONFIRMATION_DIALOGUE_UPDATE_MOD") % [TranslationServer.translate(mod_name),current_version,new_version]
	var changelog_btn : Button = $Buttons/Changelogs
	changelog_btn.visible = false
	var upd_registry : Dictionary = pointers.mod_upd_registry
	if mod_id in upd_registry.keys():
		var url : String = upd_registry[mod_id].get("changelog_url","")
		if url:
			changelog_popup.changelog_url = url
			changelog_btn.visible = true

func _Ignore_pressed():
	ignore_popup.popup_centered()

var do_compile : bool = false

func _Update_pressed():
	update_popup.popup_centered()

var display_wait_popup : bool = true

func _ignore_confirmed():
	var currently_ignored : Dictionary = pointers.ConfigDriver.__get_value("ModMenu2","datastore","ignored_updates",{})
	currently_ignored[mod_id] = new_version
	pointers.ConfigDriver.__store_value("ModMenu2","datastore","ignored_updates",currently_ignored)
	repos()
	Tool.remove(self)

var zip_folder = "user://cache/updates/zip_cache/"

func _do_update():
	manager.mods_to_download.append({"name":TranslationServer.translate(mod_name),"id":mod_id,"version":new_version,"container":self})
	manager.start_updates()

const INDIVIDUAL_FILE_URL_BASE = "https://raw.githubusercontent.com/rwqfsfasxc100/dv_update_database/main/crc32_maps/%s.hlz"

func _update_confirmed():
	var data : Dictionary = pointers.needs_updates[mod_id]
	var github : String = data.get("github", "")
	var size : int = data.get("size",0)
	var crc32map_url : String = data.get("crc32_map_url","")
	var fail : bool = false
	do_compile = pointers.ConfigDriver.__get_value("HevLib","HEVLIB_CONFIG_SECTION_POINTERS","compile",false)
	if display_wait_popup:
		wait_popup.popup_centered()
	if size > MB_to_swap_to_patcher and crc32map_url:
		var curZipPath : String = pointers.ManifestV2.__match_mod_id_to_zip_path(mod_id)
		var temp_zip_path : String = zip_folder + curZipPath.get_file()
		var dir : Directory = Directory.new()
		dir.copy(curZipPath, temp_zip_path)
		
		_get_github_progress("HEVLIB_UPDATES_FETCHING_CRC32_DATA",0,0,0)
		patchy_http.request(crc32map_url)
		var crc_data : Array = yield(patchy_http,"request_completed")
		if crc_data[0] == OK and crc_data[1] == 200:
			var zip_diff : Dictionary = bytes2var(crc_data[3])
			var miniz : MINIZ = MINIZ.new()
			miniz.open_read(temp_zip_path)
			var comparison : Dictionary = miniz.compare_crc32_map(zip_diff)
			miniz.close()
			if not comparison.equal:
				var removal_files : PoolStringArray = comparison.only_in_second
				needed_individual_files = Array(comparison.only_in_first) + comparison.different.keys()
				var added_files : Dictionary = yield(download_individual_files_for_zip(mod_id),"completed")
				_get_github_progress("HEVLIB_UPDATES_WRITING_ZIP_FILE", 0.0, 0.0, 0.0)
				miniz.open_append(temp_zip_path)
				if removal_files:
					miniz.remove_files(removal_files)
				if added_files:
					miniz.add_files_from_bytes(added_files,true)
				miniz.close()
				_downloaded_zip(temp_zip_path)
		else:
			fail = true
	elif github:
		http.download_file = zip_folder + data["file_name"]
		http.request(github)
		updating_percent = true
		_get_github_progress("HEVLIB_GITHUB_PROGRESS_WAITING_ON_RESPONSE",0,0,0)
	else:
		fail = true
	if fail:
		var nod : Node = manager.no_download_popup
		nod.dialog_text = TranslationServer.translate("HEVLIB_NO_DOWNLOAD_CONTENT") % TranslationServer.translate(mod_name)
		nod.current_mod = self
		nod.call_deferred("popup_centered")

var individual_file_download_ctr : int = 0
var needed_individual_files : Array = Array()
var total_files_downloaded_for_zip : int = 0
var current_files_downloaded_for_zip : int = 0

func download_individual_files_for_zip(mod_id : String) -> Dictionary:
	if not needed_individual_files:
		return Dictionary()
	total_files_downloaded_for_zip = needed_individual_files.size()
	
	var out : Dictionary = Dictionary()
	for i in int(min(total_files_downloaded_for_zip,OS.get_processor_count() - 2)):
		var h : HTTPRequest = HTTPRequest.new()
		var file_to_fetch : String = needed_individual_files.pop_back()
		while file_to_fetch.get_extension() in dll_skip_ext:
			file_to_fetch = needed_individual_files.pop_back()
		var base_url : String = INDIVIDUAL_FILE_URL_BASE % (mod_id + "/" + file_to_fetch)
		h.connect("request_completed",self,"individual_download_ret",[out, h, file_to_fetch, mod_id])
		add_child(h)
		h.request(base_url)
		individual_file_download_ctr += 1
	yield(self,"file_download_ret_finished")
	return out

signal file_download_ret_finished

func individual_download_ret(result : int, response_code : int, headers : PoolStringArray, body : PoolByteArray, out_dict : Dictionary, this_http : HTTPRequest, file_to_fetch : String, mod_id : String):
	if result == OK and response_code == 200:
		out_dict[file_to_fetch] = pointers.Zip.__read_hlz(body, false, body.subarray(0,66))
		current_files_downloaded_for_zip += 1
	_get_github_progress(TranslationServer.translate("HEVLIB_UPDATES_FETCHING_FILES_FOR_ZIP") % [current_files_downloaded_for_zip, total_files_downloaded_for_zip], 0.0, 0.0, 0.0)
	if needed_individual_files:
		var next_file_to_fetch : String = needed_individual_files.pop_back()
		var base_url : String = INDIVIDUAL_FILE_URL_BASE % (mod_id + "/" + next_file_to_fetch)
		this_http.disconnect("request_completed",self,"individual_download_ret")
		this_http.connect("request_completed",self,"individual_download_ret",[out_dict, this_http, next_file_to_fetch, mod_id])
		this_http.request(base_url)
		return
	individual_file_download_ctr -= 1
	if individual_file_download_ctr < 1:
		emit_signal("file_download_ret_finished")
	this_http.queue_free()

func update_return(result : int, response_code : int,headers : PoolStringArray,body : PoolByteArray):
	_get_github_progress("HEVLIB_GITHUB_PROGRESS_DOWNLOADED_FILE",0,0,0)
	var fp : String = http.download_file
	http.download_file = ""
	updating_percent = false
	_downloaded_zip(fp)

func _downloaded_zip(filepath : String):
	wait_popup.hide()
	pointers.needs_updates.erase(mod_id)
	repos()
	if filepath:
		_get_github_progress("HEVLIB_GITHUB_PROGRESS_WRITE_COMPILE" if do_compile else "HEVLIB_GITHUB_PROGRESS_WRITE",0,0,0)
		var state = pointers.FileAccess.__precache_mod_file(filepath,do_compile)
		if state is GDScriptFunctionState:
			yield(state,"completed")
	Tool.deferCallInPhysics(manager,"move_to_next_mod")
	Tool.remove(self)


func repos():
	var mods : int = get_parent().get_child_count()
	if mods > 1:
		get_parent().get_parent().get_parent().get_node("ButtonContainer/UpdateAll/Button").grab_focus()
	elif mods == 1:
		get_node("Buttons/Update").grab_focus()
	else:
		get_parent().get_parent().get_parent().get_parent().get_parent().no_mods_available()

var frameCounter : float = 0

var download_text : String = ""

var updating_percent : bool = false
var percent : float = 0
var bytes_downloaded : int = 0
var total_bytes : int = 0

func _physics_process(delta):
	if updating_percent:
		total_bytes = http.get_body_size()
		bytes_downloaded = http.get_downloaded_bytes()
		var frac : float = float(bytes_downloaded)/float(total_bytes)
		percent = frac * 100
		print("HevLib GitHub Zip Downloader: Updating percent: %s%% | %s of %s" % [str(percent),bytes_downloaded,total_bytes])
		if bytes_downloaded > 0.0:
			_handle_downloaded_percent()
		else:
			_get_github_progress("HEVLIB_GITHUB_PROGRESS_ZIP_FOUND_AND_REQUESTING",0,0,0)

func _handle_downloaded_percent():
	if total_bytes > 0:
		_get_github_progress("HEVLIB_GITHUB_PROGRESS_DOWNLOADING",percent,bytes_downloaded,total_bytes)
	else:
		_get_github_progress("HEVLIB_GITHUB_PROGRESS_DOWNLOADING_ONLY_BYTES",percent,bytes_downloaded,total_bytes)

func _get_github_progress(response:String,percent:float,bytes_downloaded:int,total_bytes:int):
	var txt : String = ""
	frameCounter = 0
	match response:
		"HEVLIB_GITHUB_PROGRESS_DOWNLOADING":
			var c : float = float(bytes_downloaded)
			var t : float = float(total_bytes)
			var c_label : String = "HEVLIB_SIZE_LABEL_BYTES"
			var t_label : String = "HEVLIB_SIZE_LABEL_BYTES"
			if c > 1000.0:
				c /= 1024.0
				c_label = "HEVLIB_SIZE_LABEL_KILOBYTES"
				if c > 1000.0:
					c /= 1024.0
					c_label = "HEVLIB_SIZE_LABEL_MEGABYTES"
			if t > 1000.0:
				t /= 1024.0
				t_label = "HEVLIB_SIZE_LABEL_KILOBYTES"
				if t > 1000.0:
					t /= 1024.0
					t_label = "HEVLIB_SIZE_LABEL_MEGABYTES"
			txt = TranslationServer.translate(response) % [percent,c,TranslationServer.translate(c_label),t,TranslationServer.translate(t_label)]
		"HEVLIB_GITHUB_PROGRESS_DOWNLOADING_ONLY_BYTES":
			var c : float = float(bytes_downloaded)
			var c_label : String = "HEVLIB_SIZE_LABEL_BYTES"
			if c > 1000.0:
				c /= 1024.0
				c_label = "HEVLIB_SIZE_LABEL_KILOBYTES"
				if c > 1000.0:
					c /= 1024.0
					c_label = "HEVLIB_SIZE_LABEL_MEGABYTES"
			txt = TranslationServer.translate(response) % [c,TranslationServer.translate(c_label)]
		_:
			txt = TranslationServer.translate(response)
	if txt:
		download_text = txt
var prev_dt : String = ""
func _process(delta):
	if is_visible_in_tree():
		if frameCounter > 10:
			download_text = ""
		if download_text != prev_dt:
			manager.download_status = download_text
			prev_dt = download_text
		frameCounter += delta

func _input(event : InputEvent) -> void:
	if event.is_action("ui_cancel"):
		if wait_popup.is_visible_in_tree():
			get_tree().set_input_as_handled()
		elif changelog_popup.is_visible_in_tree():
			if not changelog_popup.awaiting_download:
				changelog_popup.cancel()
			get_tree().set_input_as_handled()

func _on_Changelogs_pressed() -> void:
	changelog_popup.show_menu()
