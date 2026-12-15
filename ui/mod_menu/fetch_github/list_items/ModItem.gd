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

var DATA : Dictionary = Dictionary()
var list
var formatted_data : Dictionary = {"readme":"","header_data":Dictionary()}

signal done(box)
signal pressed(data,box)

onready var http : HTTPRequest = get_node("HTTPRequest")

var pointers : HevLibPointers= ModLoader._savedObjects[0]
var dir : Directory = Directory.new()
var unique_icon : String = ""
var user_icon_uuid : String = ""
func boot():
	# Also rework fetch FS to use the following:
	# https://api.github.com/repos/company/project/contents/
	visible = false
	
	finished()

var file : File = File.new()
func _tree_entered():
	call_deferred("get_readme")

const base_folder_path = "user://cache/github_list/"
const filepath = base_folder_path + "icon_cache/"
const zip_path = base_folder_path + "downloaded_zips/"
const releases_cache_path = base_folder_path + "releases_cache.json"
const update_check_path = base_folder_path + "update_check_cache.json"
var readmePath : String = ""
func get_readme():
	set_physics_process(true)
	yield(self,"ptick")
	set_physics_process(false)
	http.connect("request_completed",self,"_request_completed")
	add_mod()

func add_mod():
	var button : Button = get_node("MOD_BUTTON")
	var name_label : Label = get_node("MOD_BUTTON/VBoxContainer/NAME")
	button.connect("pressed",self,"_pressed")
	
	var mod_id : String = DATA["formatted"]["header_data"].get("MOD_ID")
	
	var this_name : String = DATA["formatted"]["header_data"].get("MOD_NAME")
	if not this_name:
		this_name = mod_id
	name_label.text = DATA["formatted"]["header_data"].get("MOD_NAME")
	get_node("MOD_BUTTON/VBoxContainer/AUTHOR").text = DATA["formatted"]["header_data"].get("AUTHOR")
	unique_icon = filepath + mod_id + ".png"
	if not file.file_exists(unique_icon) or ((Time.get_unix_time_from_system() - file.get_modified_time(unique_icon)) < (7 * 3600)):
		var icon_url : String = DATA.get("icon_path","")
		if icon_url:
			if not is_inside_tree():
				yield(self,"tree_entered")
			$iconrequest.download_file = unique_icon
			$iconrequest.connect("request_completed",self,"icon_requested")
			$iconrequest.request(icon_url)
	else:
		set_icon_to(unique_icon)
	this_zip_url = DATA.get("zip_filename","")
	if this_zip_url:
		this_zip_filename = zip_path + DATA["formatted"]["header_data"].get("MOD_ZIP_NAME",this_zip_url.split("/")[-1])
	list.add_mod_count()
	visible = true

func finished():
	emit_signal("done",self)
func _pressed():
	emit_signal("pressed",DATA["formatted"]["readme"],self)
	set_process(true)
	yield(self,"tick")
	yield(self,"tick")
	set_process(false)
	$MOD_BUTTON.grab_focus()

func icon_announcement(u : String):
	if u == user_icon_uuid:
		set_icon_to(unique_icon)

func set_icon_to(path : String):
	var icon_obj : TextureRect = $ICON
	if file.file_exists(path):
		file.open(path,File.READ)
		var buffer : PoolByteArray = file.get_buffer(file.get_len())
		file.close()
		var image : Image = Image.new()
		if image.load_png_from_buffer(buffer) == OK:
			var tex : ImageTexture = ImageTexture.new()
			tex.create_from_image(image,0)
			icon_obj.texture = tex
		else:
			image.free()

var is_downloading : bool = false
var this_zip_filename : String = ""
var this_zip_url : String = ""
var mode : int = 0

const base_downloads_list = "https://api.github.com/repos/%s/releases"

var do_display : bool = false
var do_compile : bool = false

func download_this_mod():
	if not is_downloading and this_zip_filename and this_zip_url:
		do_display = list.WAIT_LABEL.has_method("_get_github_progress")
		do_compile = pointers.ConfigDriver.__get_value("HevLib","HEVLIB_CONFIG_SECTION_POINTERS","compile",false)
		http.download_file = this_zip_filename
		set_physics_process(true)
		is_downloading = true
		list.WAIT_LABEL.set_process(true)
		http.request(this_zip_url)
		list.btn_to_download.disabled = true

var percent : float = 0
var bytes_downloaded : int = 0
var total_bytes : int = 0

signal tick
signal ptick

func _physics_process(delta : float):
	emit_signal("ptick")
	if is_downloading:
		total_bytes = http.get_body_size()
		bytes_downloaded = http.get_downloaded_bytes()
		percent = (float(bytes_downloaded) / total_bytes) * 100.0
		print("HevLib GitHub Zip Downloader: Updating percent: %s%% | %s of %s" % [str(percent),bytes_downloaded,total_bytes])
		if do_display:
			
			if bytes_downloaded > 0.0:
				if total_bytes > 0:
					list.WAIT_LABEL._get_github_progress("HEVLIB_GITHUB_PROGRESS_DOWNLOADING",percent,bytes_downloaded,total_bytes)
				else:
					list.WAIT_LABEL._get_github_progress("HEVLIB_GITHUB_PROGRESS_DOWNLOADING_ONLY_BYTES",percent,bytes_downloaded,total_bytes)

func _process(delta: float) -> void:
	emit_signal("tick")

func _request_completed(result, response_code, headers, body):
	if result == OK and response_code == 200:
		is_downloading = false
		list.WAIT_LABEL._get_github_progress("HEVLIB_GITHUB_PROGRESS_WRITE_COMPILE" if do_compile else "HEVLIB_GITHUB_PROGRESS_WRITE",0,0,0)
		var state = pointers.FileAccess.__precache_mod_file(this_zip_filename,do_compile)
		if state is GDScriptFunctionState:
			yield(state,"completed")
		http.download_file = ""
		this_zip_filename = ""
		set_physics_process(true)
		this_zip_url = ""
		list.WAIT.hide()
		list.WAIT_LABEL.clear()
		list.btn_to_download.disabled = false
		list.btn_to_download.grab_focus()
		list.subtract_mod_count()
		list.select_first_mod()
		Tool.remove(self)


func icon_requested(result, response_code, headers, body):
	if result == OK and response_code == 200:
		set_icon_to(unique_icon)
