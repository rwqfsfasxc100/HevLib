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

onready var pointers : HevLibPointers = ModLoader._savedObjects[0]

func _ready():
	var sTime : int = OS.get_system_time_msecs()
	if pointers.ConfigDriver.__get_value("HevLib","HEVLIB_CONFIG_SECTION_EQUIPMENT","do_sort_equipment_by_price",true):
		for slot in get_children():
			sort_slot(slot)
	if pointers.ConfigDriver.__get_value("HevLib","HEVLIB_CONFIG_SECTION_EQUIPMENT","do_sort_slots_by_type",true):
		reorganize_slots()
	var diff : int = OS.get_system_time_msecs() - sTime
	var sec : int = int(floor(diff / 1000.0))
	var msec : int = diff % 1000
	pointers.l("Finished adding equipment. Process took a total time of %s seconds, %s milliseconds" % [sec, msec])

func sort_slot(slot : Control):
	pointers.l("Sorting equipment for slot %s" % slot.name)
	var items : Array = slot.get_node("VBoxContainer").get_children()
	var noFail : bool = true
	var maxIndex : int = items.size()
	while noFail:
		var doesFailThisLoop : bool = false
		for item in slot.get_child(0).get_children():
			if item.get_index() > 1:
				var A : Control = item
				var AP : Control = A.get_parent()
				var B : Control = AP.get_child(A.get_index() - 1)
				if A.price < B.price:
					doesFailThisLoop = true
					AP.move_child(A, B.get_index())
		if not doesFailThisLoop:
			noFail = false

func reorganize_slots():
	var slot_types : Dictionary = Dictionary()
	var slot_types_i : Dictionary = Dictionary()
	var order : PoolStringArray = pointers.Equipment.equipment_slot_order
	var order2 : Dictionary = pointers.Equipment.relative_equipment_slot_order
	var slotnames : PoolStringArray = PoolStringArray()
	for slot in get_children():
		slotnames.append(slot.name)
		var VB : VBoxContainer = slot.get_node("VBoxContainer")
		if VB.get_child_count() < 2:
			continue
		var sys_slot : String = slot.slot
		var index : int = 1
		var children : Array = VB.get_children()
		if sys_slot.empty():
			while not sys_slot:
				sys_slot = children[index].slot
				index += 1
		slot_types[slot.name] = sys_slot
		slot_types_i[sys_slot] = slot.name
	var sys_dict : Dictionary = Dictionary()
	for slot in slot_types:
		var sys_main : String = slot_types[slot].get_slice(".",0)
		if not sys_main in sys_dict:
			sys_dict[sys_main] = [slot]
		else:
			sys_dict[sys_main].append(slot)
	var index : int = 0
	for sys in sys_dict.keys():
		var arr : Array = sys_dict[sys]
		var ordering : PoolStringArray = PoolStringArray()
		for item in order:
			if item in arr:
				ordering.append(item)
		for item in arr:
			if item in slotnames:
				move_child(get_node(item), index)
				index += 1
		for item in ordering:
			move_child(get_node(item), index - 1)
	for slot in order2:
		if slot in slot_types.keys():
			var data : Dictionary = order2[slot]
			var against : String = data.get("relative_to","")
			if against:
				var nd : Node = get_node(slot)
				var name_or_config : bool = data.get("use_node_name",true)
				var targetNode : Node = get_node_or_null(against) if name_or_config else get_node_or_null(slot_types_i.get(against,""))
				if targetNode:
					var targetPos : int = targetNode.get_position_in_parent()
					var entire_group : bool = data.get("entire_group",true)
					if data.get("order_below",true):
						if entire_group:
							var cf : String = slot_types.get(against,"") if name_or_config else against
							if cf:
								targetPos += sys_dict[cf.get_slice(".",0)].size()
							else:
								targetPos += 1
						else:
							targetPos += 1
					else:
						if entire_group:
							var cf : String = slot_types.get(against,"") if name_or_config else against
							var cn : String = against if name_or_config else slot_types_i.get(against,"")
							if cf and cn:
								targetPos = get_node(sys_dict.get(cf.get_slice(".",0))[0]).get_position_in_parent()
					move_child(nd,targetPos)
