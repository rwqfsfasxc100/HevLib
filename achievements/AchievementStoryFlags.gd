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

extends "res://achievement/AchivementAbstract.gd"

onready var hevlib_pointers : HevLibPointers = ModLoader._savedObjects[0]
var hevlib_achievement_story_flags : Dictionary = Dictionary()
var hevlib_achievement_story_flags_keys : PoolStringArray = PoolStringArray()
var hevlib_achievement_stat_flags : Dictionary = Dictionary()
var hevlib_achievement_stat_flags_keys : PoolStringArray = PoolStringArray()
var hevlib_achievement_playtime_flags : Dictionary = Dictionary()
var hevlib_achievement_playtime_flags_keys : PoolStringArray = PoolStringArray()

var check_stats_on_save : Array = Array()
var check_achievements_on_save : Array = Array()
var check_playtime_on_save : Array = Array()

func _ready() -> void:
	CurrentGame.connect("newGame",self,"recheck_for_flags_that_permit_pre_achieved")
	for i in hevlib_pointers.Equipment.achievement_story_flag:
		var ach_name : String = i.get("achievement", "")
		var story_flag : String = i.get("story_flag", "")
		var value : int = i.get("value", 0)
		if ach_name and story_flag and value != 0:
			var mode : String = i.get("mode", "set")
			var only_rise_story_flag : bool = i.get("only_rise_story_flag", true)
			var can_use_current_achievements : bool = i.get("can_use_current_achievements",false)
			var unlock_message : Dictionary = i.get("unlock_message", Dictionary())
			var unlock_message_delay : float = float(i.get("unlock_message_delay", 0.0))
			if ach_name.begins_with("stat:"):
				ach_name = ach_name.trim_prefix("stat:")
				var entry : Array = [ach_name, story_flag, value, mode, float(i.get("min_stat_value", -1.0)), float(i.get("max_stat_value", -1.0)), only_rise_story_flag, unlock_message, unlock_message_delay]
				if not ach_name in hevlib_achievement_stat_flags_keys:
					hevlib_achievement_stat_flags_keys.append(ach_name)
					hevlib_achievement_stat_flags[ach_name] = [entry]
				else:
					hevlib_achievement_stat_flags[ach_name].append(entry)
				if can_use_current_achievements:
					check_stats_on_save.append(entry)
			elif ach_name.begins_with("playtime:"):
				ach_name = ach_name.trim_prefix("playtime:")
				var entry : Array = [ach_name, story_flag, value, mode, float(i.get("min_stat_value", -1.0)), float(i.get("max_stat_value", -1.0)), only_rise_story_flag, unlock_message, unlock_message_delay]
				if not ach_name in hevlib_achievement_playtime_flags_keys:
					hevlib_achievement_playtime_flags_keys.append(ach_name)
					hevlib_achievement_playtime_flags[ach_name] = [entry]
				else:
					hevlib_achievement_playtime_flags[ach_name].append(entry)
				if can_use_current_achievements:
					check_playtime_on_save.append(entry)
			else:
				var entry : Array = [ach_name, story_flag, value, mode, -1.0, -1.0, only_rise_story_flag, unlock_message, unlock_message_delay]
				if ach_name in hevlib_achievement_story_flags_keys:
					hevlib_achievement_story_flags[ach_name].append(entry)
				else:
					hevlib_achievement_story_flags[ach_name] = [entry]
					hevlib_achievement_story_flags_keys.append(ach_name)
				if can_use_current_achievements:
					check_achievements_on_save.append(entry)

func recheck_for_flags_that_permit_pre_achieved():
	for i in check_stats_on_save:
		if not float(achivements.get(i[0], 0.0)) < i[8]:
			modify_story_flag(i[1], i[2], i[3], i[6])
	for i in check_playtime_on_save:
		if not float(CurrentGame.getPlaytime(i[0])) < i[8]:
			modify_story_flag(i[1], i[2], i[3], i[6])
	for i in check_achievements_on_save:
		if achivements.get(i[0], false):
			modify_story_flag(i[1], i[2], i[3], i[6])

func modify_story_flag(flag : String, how : int, mode : String, only_rise_story_flag : bool) -> bool:
	if mode == "set":
		var current : int = CurrentGame.getStory(flag)
		var new : int = int(max(how, 0))
		if only_rise_story_flag:
			if new > current:
				CurrentGame.setStory(flag, new, true)
				return true
		elif new != current:
			CurrentGame.setStory(flag, new, false)
			return true
	elif mode == "increment":
		var current : int = CurrentGame.getStory(flag)
		var new : int = int(max(current + how, 0))
		if only_rise_story_flag:
			if new > current:
				CurrentGame.setStory(flag, new, true)
				return true
		elif new != current:
			CurrentGame.setStory(flag, new, false)
			return true
	return false

func setStat(stat : String, to) -> void:
	.setStat(stat, to)
	if stat in hevlib_achievement_stat_flags_keys:
		for i in hevlib_achievement_stat_flags[stat]:
			var statValue : float = float(to)
			var statMin : float = i[4]
			var statMax : float = i[5]
			if not ((statMin > -1.0 and statValue < statMin) or (statMax > -1.0 and statValue > statMax)):
				if modify_story_flag(i[1], i[2], i[3], i[6]):
					var notification_message : Dictionary = i[7]
					if notification_message:
						run_message(CurrentGame.send_notification(notification_message), i[8])

func achive(what) -> void:
	.achive(what)
	if what in hevlib_achievement_story_flags_keys:
		for i in hevlib_achievement_story_flags[what]:
			if modify_story_flag(i[1], i[2], i[3], i[6]):
				var notification_message : Dictionary = i[7]
				if notification_message:
					run_message(CurrentGame.send_notification(notification_message), i[8])

func playtime(what : String, time : float) -> void:
	if what in hevlib_achievement_playtime_flags_keys:
		for i in hevlib_achievement_playtime_flags[what]:
			var statMin : float = i[4]
			var statMax : float = i[5]
			if not ((statMin > -1.0 and time < statMin) or (statMax > -1.0 and time > statMax)):
				if modify_story_flag(i[1], i[2], i[3], i[6]):
					var notification_message : Dictionary = i[7]
					if notification_message:
						run_message(CurrentGame.send_notification(notification_message), i[8])
	
	breakpoint

func run_message(message : Dictionary, delay : float):
	if delay > 0.1:
		yield(get_tree().create_timer(delay),"timeout")
	CurrentGame.send_notification(message)

