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

extends "res://achievement/Notifications.gd"

onready var animations : Dictionary = {
	"Show":$Animations/Show,
	"Sound":$Animations/SoundPlay,
	"Title":$Animations/TitlePlay,
	"DescA":$Animations/DescAPlay,
	"DescB":$Animations/DescBPlay,
	"Particles":$Animations/ParticlesPlay,
	"Icon":$Animations/IconPlay,
	"VP":$Animations/VPPlay,
	"Type":$Animations/TypePlay,
	"From":$Animations/FromPlay,
	"To":$Animations/ToPlay,
}

onready var boxes : Dictionary = {
	"VP":$PC/Generic/HBoxContainer/VBoxContainer/Control/ViewportContainer/Viewport,
	"VP_CONTAINER":$PC/Generic/HBoxContainer/VBoxContainer/Control/ViewportContainer/Viewport/Container,
	"VP_ROTATION_OFFSET":$PC/Generic/HBoxContainer/VBoxContainer/Control/ViewportContainer/Viewport/Container/Rotation_offset,
	"VP_CAMERA":$PC/Generic/HBoxContainer/VBoxContainer/Control/ViewportContainer/Viewport/Camera2D,
	"Background":$PC/Generic/HBoxContainer/VBoxContainer/Control/Background,
	"Border":$PC/Generic/HBoxContainer/VBoxContainer/Control/Border,
	"Icon":$PC/Generic/HBoxContainer/VBoxContainer/Control/ViewportContainer/Viewport/TextureRect,
	"Title":$PC/Generic/Title,
	"DescA":$PC/Generic/DescriptionA,
	"DescB":$PC/Generic/DescriptionB,
	"Type":$PC/Generic/H/Type,
	"From":$PC/Generic/H/C/From,
	"To":$PC/Generic/H/C/To,
}

var hl_notificationdriverhandler_uinit : bool = false
func _ready():
	if hl_notificationdriverhandler_uinit:
		pointers.log_double_load_error(get_script().resource_path)
	hl_notificationdriverhandler_uinit = true
	CurrentGame.connect("generic_notification",self,"_notification_start")
	
	add_child(tween)
	animation.connect("animation_finished", self, "playNextCustomInQueue")
	

var vp_objects : Array = Array()
onready var pointers : HevLibPointers = ModLoader._savedObjects[0]
var tween : Tween = Tween.new()

var customInQueue : Array = Array()

func playNextCustomInQueue(what = null):
	yield(pointers,"process_tick")
	if not animation.is_playing():
		playCustomAnim(customInQueue.pop_front())

func _notification_start(data):
	if animation.is_playing():
		customInQueue.append(data)
	else:
		playCustomAnim(data)

func playCustomAnim(data):
	if not data:
		return
	var scene_data : Dictionary = data.get("scene", Dictionary())
	var scene_background_data : Dictionary = scene_data.get("background", Dictionary())
	var scene_border_data : Dictionary = scene_data.get("border", Dictionary())
	var transition_data : Dictionary = data.get("transition", Dictionary())
	var icon_data : Dictionary = data.get("icon", Dictionary())
	var title_data : Dictionary = data.get("title", Dictionary())
	var body_data : Dictionary = data.get("body", Dictionary())
	var desc_data : Dictionary = data.get("description", Dictionary())
	var particles_data : Dictionary = data.get("particles", Dictionary())
	
	var title_format : Array = title_data.get("format", Array())
	for i in title_format.size():
		title_format[i] = TranslationServer.translate(title_format[i])
	var body_format : Array = body_data.get("format", Array())
	for i in body_format.size():
		body_format[i] = TranslationServer.translate(body_format[i])
	var desc_format : Array = desc_data.get("format", Array())
	for i in desc_format.size():
		desc_format[i] = TranslationServer.translate(desc_format[i])
	var transition_label_format : Array = transition_data.get("label_format", Array())
	for i in transition_label_format.size():
		transition_label_format[i] = TranslationServer.translate(transition_label_format[i])
	var transition_old_format : Array = transition_data.get("old_format", Array())
	for i in transition_old_format.size():
		transition_old_format[i] = TranslationServer.translate(transition_old_format[i])
	var transition_new_format : Array = transition_data.get("new_format", Array())
	for i in transition_new_format.size():
		transition_new_format[i] = TranslationServer.translate(transition_new_format[i])
	
	var title : String = TranslationServer.translate(title_data.get("text", "NOTIFICATION_TITLE_PLACEHOLDER")).format(title_format)
	var desc_a : String = TranslationServer.translate(body_data.get("text", "NOTIFICATION_NAME_PLACEHOLDER")).format(body_format)
	var desc_b : String = TranslationServer.translate(desc_data.get("text", "")).format(desc_format)
	var particles : bool = particles_data.get("show",false)
	var background : String = scene_background_data.get("path", "res://HevLib/scenes/notification_driver/panel.stex")
	var border : String = scene_border_data.get("path", "res://HevLib/achievements/achievement_border.stex")
	var scene : String = scene_data.get("path", "")
	var pos : Vector2 = scene_data.get("position", Vector2.ZERO)
	var scale : Vector2 = scene_data.get("scale", Vector2.ONE)
	var rotation : float = float(scene_data.get("rotation", 0.0))
	var rot_speed : float = float(scene_data.get("rotation_speed", 0.0))
	var icon : String = icon_data.get("path", "")
	var type : String = TranslationServer.translate(transition_data.get("label", "")).format(transition_label_format)
	var from : String = TranslationServer.translate(transition_data.get("old", "")).format(transition_old_format)
	var to : String = TranslationServer.translate(transition_data.get("new", "")).format(transition_new_format)
	animation.play("generic")
	hl_notif_clear_vp()
	animations.Show.play("show")
	animations.Sound.play("Sound")
	boxes.Title.text = title
	boxes.DescA.text = desc_a
	animations.Title.play("Title")
	animations.DescA.play("DescA")
	if desc_b:
		boxes.DescB.text = desc_b
		animations.DescB.play("DescB")
	if type:
		boxes.Type.text = type
		animations.Type.play("Type")
	if from:
		boxes.From.text = from
		animations.From.play("From")
	if to:
		boxes.To.text = to
		animations.To.play("To")
	if icon and icon.ends_with(".stex"):
		var tex : StreamTexture = StreamTexture.new()
		tex.load_path = icon
		boxes.Icon.texture = tex
		animations.Icon.play("IconPlay")
	if scene and scene.ends_with(".tscn"):
		var i : Node = load(scene).instance()
		pointers.NodeAccess.__remove_scripts(i)
		
		boxes.VP_ROTATION_OFFSET.add_child(i)
		vp_objects.append(i)
		tween.interpolate_property(boxes.VP_CONTAINER, "rotation", 0, (4 * deg2rad(rot_speed)), 4, Tween.TRANS_LINEAR)
		tween.start()
		boxes.VP_ROTATION_OFFSET.position = pos
		boxes.VP_ROTATION_OFFSET.rotation = deg2rad(rotation)
		boxes.VP_CAMERA.zoom = Vector2.ONE / scale
		i.call_deferred("set_physics_process", false)
		i.call_deferred("set_physics_process_internal", false)
		i.call_deferred("set_process", false)
		i.call_deferred("set_process_internal", false)
		if border.ends_with(".stex"):
			var tex : StreamTexture = StreamTexture.new()
			tex.load_path = border
			boxes.Border.texture = tex
		if background.ends_with(".stex"):
			var tex : StreamTexture = StreamTexture.new()
			tex.load_path = background
			boxes.Background.texture = tex
		animations.VP.play("VP")
	
	

func hl_notif_add_vp():
	pass

func hl_notif_clear_vp():
	
	for child in vp_objects:
		Tool.remove(child)

func _process(delta):
	if animations.Show.is_playing():
		for animationPlayer in animations:
			animations[animationPlayer].playback_speed = 1.0 / Engine.time_scale
