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

extends "res://TheRing.gd"

onready var pointers : HevLibPointers = ModLoader._savedObjects[0]

var current_event_log : Dictionary = Dictionary()

var group : Dictionary = Dictionary()
var all_oddities : Array = Array()

var mod_requested_events : Array = Array()
var mod_request_log : Dictionary = Dictionary()

var base_playlist : Array = Array()
var disabled_events : Array = Array()
onready var dummy_event : Node = load("res://HevLib/events/event_selector/DummyEvent.gd").new(pointers)
func hl_thering_UV():
	if pointers:
		base_playlist.clear()
		disabled_events = pointers.ConfigDriver.__get_value("HevLib","HEVLIB_CONFIG_SECTION_EVENTS","disabled_events",Array())
		var write_events : bool = pointers.ConfigDriver.__get_value("HevLib","HEVLIB_CONFIG_SECTION_EVENTS","write_events",true)
		var string : Dictionary = Dictionary()
		for i in get_children():
			var event : String = i.name
			base_playlist.append(event)
			string[event] = not event in disabled_events
		if write_events:
			file.open("user://cache/Event_Driver/current_events.txt",File.WRITE)
			file.store_string(JSON.print(string,"\t"))
			file.close()
		
		playlist.clear()
		if disabled_events.size() < base_playlist.size():
			for event in base_playlist:
				if not event in disabled_events:
					playlist.append(get_node(event))
			playlist.erase(dummy_event)
		else:
			playlist.append(dummy_event)

func forcedOddityConfirmed(which):
	unspawnedOddities.erase(which)
	unspawnedOdditiesLocation.erase(which)
	pointers.l("forced oddity %s confirmed (somehow)" % which,"EventDriver")

func request_event(oddity, event : String):
	mod_requested_events.append(oddity)
	pointers.l("event %s requested" % event,"EventDriver")
	if oddity is Array:
		for o in oddity:
			if not event in group:
				group[event] = Array()
			group[event].append(o)
			all_oddities.append(o)
	else:
		if not event in group:
			group[event] = Array()
		group[event].append(oddity)
		all_oddities.append(oddity)
	var id : int = hash(oddity)
	if not event in mod_request_log.keys():
		mod_request_log[event] = {id : Dictionary()}
	elif not id in mod_request_log[event].keys():
		mod_request_log[event][id] = Dictionary()
	mod_request_log[event][id]["enter_time"] = Time.get_datetime_string_from_system(true)
	file.open(mod_request_file,File.WRITE)
	file.store_string(JSON.print(mod_request_log, "\t"))
	file.close()

func getOddityAt(pos : Vector2):
	if mod_requested_events:
		return mod_requested_events.pop_front()
	return .getOddityAt(pos)

func addNearbyOddity(nearby : String, oddity, pos: Vector2):
	oddity_spawning(nearby, oddity)
	.addNearbyOddity(nearby, oddity, pos)

func oddity_spawning(nearby : String, oddity):
	if oddity is Array:
		for o in oddity:
			if not nearby in group:
				group[nearby] = [o]
			elif not oddity in group[nearby]:
				group[nearby].append(o)
			if not oddity in all_oddities:
				all_oddities.append(o)
	else:
		if not nearby in group:
			group[nearby] = [oddity]
		elif not oddity in group[nearby]:
			group[nearby].append(oddity)
		if not oddity in all_oddities:
			all_oddities.append(oddity)

func enterNearby(what : String, id):
	if not what in current_event_log:
		current_event_log[what] = {id : Dictionary()}
	elif not id in current_event_log[what].keys():
		current_event_log[what][id] = Dictionary()
	var ctime : float = Time.get_unix_time_from_system()
	current_event_log[what][id]["enter_time"] = ctime
	if ctime > current_event_log[what][id].get("exit_time",0.0) and "exit_time" in current_event_log[what][id].keys():
		current_event_log[what][id].erase("exit_time")
	logEvents()
	
	.enterNearby(what,id)

func exitNearby(what : String, id):
	current_event_log[what][id]["exit_time"] = Time.get_unix_time_from_system()
	
	logEvents()
	.exitNearby(what,id)

func getNextOnPlaylist():
	return .getNextOnPlaylist() if playlist else dummy_event

const event_log_file : String = "user://cache/Event_Driver/event_log.json"
const active_events_file : String = "user://cache/Event_Driver/active_events.txt"
const latest_event_file : String = "user://cache/Event_Driver/latest_event.txt"
const mod_request_file : String = "user://cache/Event_Driver/requested_events_from_mods.txt"
func _exit_tree():
	if current_event_log:
		pointers.l("Ring exiting tree, active events log: %s\n" % JSON.print(current_event_log, "\t"),"EventDriver")
	
var file : File = File.new()
func logEvents():
	file.open(event_log_file, File.WRITE)
	file.store_string(JSON.print(current_event_log, "\t"))
	file.close()
	var current_events : Array = Array()
	var active_events : String = ""
	var latest_event : String = ""
	var latest_event_time : float = 0.0
	for eventType in current_event_log:
		var evt : Dictionary = current_event_log[eventType]
		for id in evt.keys():
			var entries : Dictionary = evt[id]
			if not "exit_time" in entries and not eventType in current_events:
				current_events.append(eventType)
				var time : float = entries.get("enter_time",0.0)
				if time > latest_event_time:
					latest_event_time = time
					latest_event = eventType
	file.open(latest_event_file, File.READ)
	var currentLatest : String = file.get_as_text()
	file.close()
	if latest_event != currentLatest:
		file.open(latest_event_file, File.WRITE)
		file.store_string(latest_event)
		file.close()
	for event in current_events:
		active_events += event + "\n"
	file.open(active_events_file,File.WRITE)
	file.store_string(active_events)
	file.close()


var hl_eventdriverintegrate_uinit : bool = false
func _ready():
	if hl_eventdriverintegrate_uinit:
		pointers.log_double_load_error(get_script().resource_path)
	hl_eventdriverintegrate_uinit = true
	connect("tree_exiting",self,"wipe_lists")
	file.open(event_log_file,File.WRITE)
	file.store_string("{}")
	file.close()
	file.open(active_events_file,File.WRITE)
	file.store_string("")
	file.close()
	file.open(latest_event_file,File.WRITE)
	file.store_string("")
	file.close()
	file.open(mod_request_file,File.WRITE)
	file.store_string("")
	file.close()
	current_event_log = Dictionary()
	image = map.get_data()
	size = image.get_size()
	
	veinImage = veins.get_data()
	veinSize = veinImage.get_size()
	
	pointers.ConfigDriver.__establish_connection("hl_thering_UV",self)
	if not playlist:
		yield(pointers,"process_tick")
	hl_thering_UV()

func wipe_lists():
	group.clear()
	all_oddities.clear()
