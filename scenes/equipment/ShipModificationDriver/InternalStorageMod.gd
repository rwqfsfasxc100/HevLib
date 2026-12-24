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

extends "res://ships/ship-ctrl.gd"

var base_proc_storage : float = 0.0
var base_ammo_storage : float = 0.0
var base_nano_storage : float = 0.0
var base_storage_type : String = processedCargoStorageType
var base_propellant : float = 0.0
var base_crew_count : int = 0
var base_crew_morale : float = 0.0
var base_mass : float = 0.0
var base_emp_shielding : float = 0.0

var storage_add : float = 0.0
var ammo_add : float = 0.0
var nano_add : float = 0.0
var storage_multi : float = 1.0
var ammo_multi : float = 1.0
var nano_multi : float = 1.0
var propellant_multi : float = 1.0
var mass_multi : float = 1.0
var propellant_add : float = 0.0
var mass_add : float = 0.0
var mass_per_crew : float = 0.0
var mass_per_processed_tonne : float = 0.0
var mass_per_tonne_total_storage_added : float = 0.0
var ammo_speed_add : float = 0.0
var nano_speed_add : float = 0.0
var ammo_speed_multi : float = 1.0
var nano_speed_multi : float = 1.0

var emp_shielding : float = 0.0
var emp_scale_multi : float = 1.0
var energy_damage_shield : float = 0.0
var energy_damage_multi : float = 1.0
var emp_damage_shield : float = 0.0
var emp_damage_multi : float = 1.0
var kinetic_damage_shield : float = 0.0
var kinetic_damage_multi : float = 1.0

var ke_damage_modified : bool = false

var nanodroneMagazine : float = 0.0
var listings : Dictionary = Dictionary()

var hl_ism_system_name_registers : PoolStringArray = PoolStringArray()

var currentInstalledEquipmentWithChanges : PoolStringArray = PoolStringArray()
var hl_ism_installedequipment : PoolStringArray = PoolStringArray()

var hl_ism_mineral_trace_length : int = 6

const HL_VOLATILE_CONFIG_KEYS = PoolStringArray(["currentCargo", "currentCargoBy", "currentCargoComposition", "damage", "juryRig", "preferredCrew", "processedCargo", "remoteCargo", "tuning"])

var sys_display : Script = load("res://HevLib/scenes/equipment/var_nodes/system_display.gd")

var ismPointers : HevLibPointers = null

func _enter_tree():
	ismPointers = ModLoader._savedObjects[0]
	if ismPointers.ConfigDriver.__get_value("HevLib", "HEVLIB_CONFIG_SECTION_EQUIPMENT", "extend_divided_storage_multiplier", false):
		hl_ism_mineral_trace_length = CurrentGame.traceMinerals.size()
	ismPointers.ConfigDriver.__establish_connection("hl_ism_UV", self)
	listings = ismPointers.Equipment.processed_storage_mods
	
	var sysNames : PoolStringArray = ismPointers.Equipment.processed_storage_systems
	configMutex.lock()
	currentInstalledEquipmentWithChanges = ismPointers.DataFormat.__sift_ship_config(shipConfig.duplicate(true), sysNames, HL_VOLATILE_CONFIG_KEYS)
	configMutex.unlock()
	if "ALL" in sysNames:
		currentInstalledEquipmentWithChanges.append("ALL")
	for i in currentInstalledEquipmentWithChanges:
		hl_ism_installedequipment.append(i.split(".")[-1])
	
	hl_ism_init_vars()
	base_mass = mass * 1000
	
#	CurrentGame.setStory("dd.story.interplanetary",10)
#	CurrentGame.setStory("hardware.nakamura",1)
	l("Readying ship. Base storage of %s proc / %s ammo / %s nanodrones on storage type of %s" % [base_proc_storage, base_ammo_storage, base_nano_storage, base_storage_type])
	
	var modifyable_type : String = base_storage_type
	var modifyable_capacity : float = base_proc_storage
	var modifyable_crew_count : int = base_crew_count
	var modifyable_crew_morale : float = base_crew_morale
	
	var total_added_capacity : float = 0.0
	
	var individual_capacity_changes : Array = Array()
	
	for item in hl_ism_installedequipment:
		var list : Array = listings[item]
		for iddata in list:
			if not ismPointers.ConfigDriver.__validate_dictionary(iddata):
				continue
			var limit_to_ship : String = iddata.get("specific_ship", "")
			if limit_to_ship and (limit_to_ship != shipName and (limit_to_ship == baseShipName and not iddata.get("recurse_to_variants", false))):
				continue
			var minimum_ammo_utilization_for_reduction : float = iddata.get("minimum_ammo_utilization_for_reduction", 0.0)
			var minimum_nano_utilization_for_reduction : float = iddata.get("minimum_nano_utilization_for_reduction", 0.0)
			var minimum_propellant_utilization_for_reduction : float = iddata.get("minimum_propellant_utilization_for_reduction", 0.0)
			
			var current_ammo_amt : float = base_ammo_storage
			var current_nano_amt : float = base_nano_storage
			var current_propellant_amt : float = base_propellant
			var ammo_limit : float = upgradeLimits["ammo.capacity"][1]
			var nano_limit : float = upgradeLimits["drones.capacity"][1]
			var propellant_limit : float = upgradeLimits["fuel.capacity"][1]
			
			var this_added_capacity : float = 0.0
			var this_storage_multi : float = 1.0
			var this_ammo_multi : float = 1.0
			var this_nano_multi : float = 1.0
			var this_propellant_multi : float = 1.0
			var mass_per_tonne_storage_added : float = 0.0
			
			for key in iddata.keys():
				var val = iddata[key]
				match key:
					"storage_flat":
						storage_add += val
						this_added_capacity += val
					"storage_ammo":
						ammo_add += val
						this_added_capacity += val
					"storage_nano":
						nano_add += val
						this_added_capacity += val
					"storage_propellant":
						propellant_add += val
						this_added_capacity += val
					"display_system":
						var dname : String = val.get("name", "")
						var mv : bool = val.get("can_display_multiple", false)
						if dname and ((not dname in hl_ism_system_name_registers) or mv):
							var sys : Node2D = sys_display.new()
							sys.systemName = dname
							sys.power = val.get("power", 0.0)
							sys.status = val.get("status", 100.0)
							sys.affect_inspection = val.get("affect_inspection", false)
							add_child(sys)
							call_deferred("move_child", sys, get_child_count())
							hl_ism_system_name_registers.append(dname)
					"storage_multi":
						val = max(val, 0.001)
						storage_multi *= val
						this_storage_multi *= val
					"ammo_multi":
						if val < 1.0 and minimum_ammo_utilization_for_reduction > 0.0:
							var diff : float = 1.0 - val
							var curr : float = ((minimum_ammo_utilization_for_reduction * nano_limit) - current_nano_amt) / nano_limit
							if curr < 0.0:
								val = clamp(val + (diff + curr), val, 1.0)
							else:
								val += diff
						val = max(val, 0.001)
						ammo_multi *= val
						this_ammo_multi *= val
					"nano_multi":
						if val < 1.0 and minimum_nano_utilization_for_reduction > 0.0:
							var diff : float = 1.0 - val
							var curr : float = ((minimum_nano_utilization_for_reduction * nano_limit) - current_nano_amt) / nano_limit
							if curr < 0.0:
								val = clamp(val + (diff + curr), val, 1.0)
							else:
								val += diff
						val = max(val, 0.001)
						nano_multi *= val
						this_nano_multi *= val
					"propellant_multi":
						if val < 1.0 and minimum_propellant_utilization_for_reduction > 0.0:
							var diff : float = 1.0 - val
							var curr : float = ((minimum_propellant_utilization_for_reduction * nano_limit) - current_nano_amt) / nano_limit
							if curr < 0.0:
								val = clamp(val + (diff + curr), val, 1.0)
							else:
								val += diff
						val = max(val, 0.001)
						propellant_multi *= val
						this_propellant_multi *= val
					"emp_scale_multi":
						emp_scale_multi *= max(val, 0.001)
					"mass_multi":
						mass_multi *= max(val, 0.001)
					"force_type":
						modifyable_type = val
					"crew_count":
						modifyable_crew_count += val
					"crew_morale":
						modifyable_crew_morale += val
					"mass":
						mass_add += val
					"mass_per_crew_member":
						mass_per_crew += val
					"mass_per_tonne_of_processed_ore":
						mass_per_processed_tonne += val
					"mass_per_tonne_total_storage_added":
						mass_per_tonne_total_storage_added += val
					"mass_per_tonne_storage_added":
						mass_per_tonne_storage_added = val
					"ammo_speed_add":
						ammo_speed_add += val
					"nano_speed_add":
						nano_speed_add += val
					"ammo_speed_multi":
						ammo_speed_multi *= val
					"nano_speed_multi":
						nano_speed_multi *= val
					"emp_shielding":
						emp_shielding += val
					"energy_damage_shield":
						energy_damage_shield += val * 1000.0
					"emp_damage_shield":
						emp_damage_shield += val * 1000.0
					"kinetic_damage_shield":
						kinetic_damage_shield += val * 1000.0
					"energy_damage_multi":
						energy_damage_multi *= val
					"emp_damage_multi":
						emp_damage_multi *= val
					"kinetic_damage_multi":
						kinetic_damage_multi *= val
			
			total_added_capacity += this_added_capacity
			if mass_per_tonne_storage_added != 0.0:
				individual_capacity_changes.append([
					mass_per_tonne_storage_added,
					this_added_capacity,
					this_ammo_multi,
					this_nano_multi,
					this_propellant_multi,
					this_storage_multi,
				])
	
	ke_damage_modified = kinetic_damage_multi != 1.0 or kinetic_damage_shield != 0.0
	
	
	if modifyable_crew_count > 0:
		l("Adding mass @ %s kg for each of %s crew members" % [mass_per_crew, modifyable_crew_count])
		mass_add += (modifyable_crew_count * mass_per_crew)
	
	l("Setting desired hold type")
	if modifyable_type != base_storage_type:
		l("Transforming hold type from %s to %s" % [base_storage_type, modifyable_type])
		if modifyable_type != "divided":
			modifyable_capacity = base_proc_storage * hl_ism_mineral_trace_length
		else:
			modifyable_capacity = base_proc_storage / hl_ism_mineral_trace_length
		processedCargoStorageType = modifyable_type
		l("Hold transformation resulted in storage capacity changing from %s to %s" % [ base_proc_storage, modifyable_capacity ])
	else:
		l("Hold type isn't changed (is this equipment in the right slot?)")
	if modifyable_type != "divided":
		storage_add *= hl_ism_mineral_trace_length
		l("Hold type isn't divided, multiplying addition of %s by 6 to new addition of %s" % [ storage_add, storage_add ])
	else:
		mass_per_processed_tonne *= hl_ism_mineral_trace_length
		l("Hold type is divided, additional mass per tonne is scaled for the new mineral size")
	
	processedCargoCapacity = (modifyable_capacity * storage_multi) + storage_add
	l("Changing base hold size of %s by multiplier %s and adding storage bonus of %s. Results in new size of %s" % [ modifyable_capacity, storage_multi, storage_add, processedCargoCapacity ])
	
	processedCargoCapacity = max(processedCargoCapacity, 0)
	if storage_multi != 1.0:
		total_added_capacity += processedCargoCapacity - modifyable_capacity
	if ammo_multi != 1.0:
		total_added_capacity += (base_ammo_storage * ammo_multi) - base_ammo_storage
	if nano_multi != 1.0:
		total_added_capacity += (base_nano_storage * nano_multi) - base_nano_storage
	if propellant_multi != 1.0:
		total_added_capacity += (base_propellant * propellant_multi) - base_propellant
	
	if mass_per_processed_tonne != 0:
		l("Adding mass @ %s kg for every tonne of processed capacity" % mass_per_processed_tonne)
		mass_add += (processedCargoCapacity / 1000.0) * mass_per_processed_tonne
	
	if mass_per_tonne_total_storage_added != 0.0:
		l("Changing mass by %s kg for every tonne of total storage changed by" % total_added_capacity)
		mass_add += ((total_added_capacity / 1000.0) * mass_per_tonne_total_storage_added)
	
	handle_mass_multi()
	
	for c in individual_capacity_changes:
		mass_add += ((c[1] \
			+ ((base_ammo_storage * c[2]) - base_ammo_storage) \
			+ ((base_nano_storage * c[3]) - base_nano_storage) \
			+ ((base_propellant * c[4]) - base_propellant) \
			+ ((c[5] * modifyable_capacity) - modifyable_capacity)) \
			/ 1000.0) \
			* c[0]
	
	l("Making modificatins to crew. Crew count changed from %s to %s / crew morale changed from %s to %s" % [base_crew_count,modifyable_crew_count,base_crew_morale,modifyable_crew_morale])
	
	crew = int(max(0, modifyable_crew_count))
	crewMoraleBonus = clamp(modifyable_crew_morale, -0.5, 0.5)
	
	var droneData : Dictionary = ismPointers.Equipment.drone_delivery_speed
	for amnt in droneData:
		nanoDeliveryPerSecond[float(amnt)] = droneData[amnt]

var hl_smdism_uinit : bool = false

func _ready():
	if hl_smdism_uinit:
		ismPointers.log_double_load_error(get_script().resource_path)
	hl_smdism_uinit = true
	if initialize:
		l("Adding consumables: + %s ammo / + %s nanodrones / + %s propellant" % [ammo_add, nano_add, propellant_add])
		if propellant_add != 0:
			addPropellantCapacity(propellant_add)
		if ammo_add != 0:
			addAmmoCapacity(ammo_add)
		if nano_add != 0:
			addDronesCapacity(nano_add)
		l("Modifying consumables multiplicatively")
		if ammo_multi != 1.0:
			addAmmoCapacity((massDriverAmmoMax * ammo_multi) - massDriverAmmoMax)
		if nano_multi != 1.0:
			addDronesCapacity((dronePartsMax * nano_multi) - dronePartsMax)
		if propellant_multi != 1.0:
			addPropellantCapacity((reactiveMassMax * propellant_multi) - reactiveMassMax)
	nanodroneMagazine = float(getConfig("drones.capacity", 0.0))
	massDriverMagazine = float(getConfig("ammo.capacity", 0.0))
	
	l("Changing EMP shield power by %d MW" % emp_shielding)
	empShield = max((base_emp_shielding + emp_shielding) * emp_scale_multi, 0)
	
	yield(ismPointers, "physics_process_tick")
	clampConsumables()
	if isPlayerControlled():
		var cfg : Dictionary = shipConfig
		var state : Dictionary = CurrentGame.state.ship.config
		l("Ensuring crew correctness")
		var chash : int = shipConfig.hash()
		var shash : int = state.hash()
		if chash == shash:
			if "preferredCrew" in state:
				if state["preferredCrew"].size() > crew:
					state["preferredCrew"].resize(crew)
			
			var active : Array = CurrentGame.getCurrentlyActiveCrewNames()
			if active.size() > crew:
				hl_ism_deactivateCrew(crew)

func temporaryCargoMass() -> float:
	return .temporaryCargoMass() + mass_add

func handle_mass_multi():
	if not setup:
		yield(self,"setup")
	if mass_multi != 1.0:
		var factor : float = (shipInitialMass + getEquipmentMass() + mass_add)
		mass_add += (factor * mass_multi) - factor

var nanoDeliveryPerSecond : Dictionary = {
	0.0 : 20,
	1000.0 : 20,
	5000.0 : 100,
	10000.0 : 100,
	20000.0 : 100,
	50000.0 : 100
}

var availableNanoToDrawNow : float = 0.0
func hl_ism_handleNanoDelivery(delta : float):
	var ps : float = nanoDeliveryPerSecond.get(nanodroneMagazine, nanoDeliveryPerSecond[0.0])
	var current : float = availableNanoToDrawNow
	availableNanoToDrawNow = clamp(availableNanoToDrawNow + delta * ps, 0, ps)
	if nano_speed_multi != 1.0:
		availableNanoToDrawNow += (availableNanoToDrawNow - current) * (nano_speed_multi - 1.0)
	availableNanoToDrawNow += nano_speed_add

func handleAmmoDelivery(delta):
	if unrestrictedAmmoOutput:
		availableAmmoToDrawNow = 90000000000
	else:
		var currentDraw : float = availableAmmoToDrawNow
		.handleAmmoDelivery(delta)
		if ammo_speed_multi != 1.0:
			availableAmmoToDrawNow += (availableAmmoToDrawNow - currentDraw) * (ammo_speed_multi - 1.0)
		availableAmmoToDrawNow += ammo_speed_add

var limitDroneOutput : bool = true
var unrestrictedAmmoOutput : bool = false
func drawDrones(kg, really = true):
	if limitDroneOutput:
		if availableNanoToDrawNow < kg:
			return 0
		else:
			if really:
				availableNanoToDrawNow -= kg
	return .drawDrones(kg, really)

func hl_ism_deactivateCrew(maximum):
	var count : int = 0
	for m in CurrentGame.getCurrentlyActiveCrewNames():
		if count < maximum:
			if CurrentGame.state.crew[m].get("active", true):
				count += 1
		else:
			if CurrentGame.state.crew[m].get("active", true):
				CurrentGame.state.crew[m].active = false
	CurrentGame.emit_signal("employmentChanged")

func addAmmoCapacity(kg : float):
	var change : float = massDriverAmmoMax + kg
	if change < 0:
		kg += change
	.addAmmoCapacity(kg)

func addDronesCapacity(kg : float):
	var change : float = dronePartsMax + kg
	if change < 0:
		kg += change
	.addDronesCapacity(kg)

func addPropellantCapacity(kg : float):
	var change : float = reactiveMassMax + kg
	if change < 0:
		kg += change
	reactiveMassMax += kg
	if reactiveMass == 0:
		reactiveMass += kg

func _physics_process(delta : float):
	if not dead and limitDroneOutput:
		hl_ism_handleNanoDelivery(delta)
	
func hl_ism_UV():
	if ismPointers:
		limitDroneOutput = ismPointers.ConfigDriver.__get_value("HevLib","HEVLIB_CONFIG_SECTION_EQUIPMENT","limit_nanodrone_output",true)
		unrestrictedAmmoOutput = ismPointers.ConfigDriver.__get_value("HevLib","HEVLIB_CONFIG_SECTION_EQUIPMENT","unrestricted_ammo_output",false)

func l(text : String):
	if isPlayerControlled():
		ismPointers.l(text, "HevLib Ship Modification")

func hl_ism_init_vars():
	base_storage_type = processedCargoStorageType
	base_proc_storage = processedCargoCapacity
	base_crew_count = crew
	base_crew_morale = crewMoraleBonus
	base_emp_shielding = max(empShield, getConfig("shielding.emp", 0.0))
	base_ammo_storage = getConfig("ammo.capacity", max(massDriverAmmo, getConfig("ammo.initial", massDriverAmmo)))
	base_nano_storage = getConfig("drones.capacity", max(droneParts, getConfig("drones.initial", droneParts)))
	base_propellant = getConfig("fuel.capacity", max(reactiveMass, reactiveMassMax))

func applyIntegratedDamage(delta : float):
	if integratedDamage:
		if cutsceneDamagePrevention <= 0.0 and invunerability <= 0.0:
			var thisKeShield : float = kinetic_damage_shield * delta
			for d in integratedDamage:
				var t : Array = integratedDamage[d]
				var energy : float = t[1] / t[0]
				if ke_damage_modified:
					energy -= thisKeShield
					if energy > 0.0:
						emit_signal("damageImpact", energy * kinetic_damage_multi, t[2] / t[0], delta)
				else:
					emit_signal("damageImpact", energy, t[2] / t[0], delta)
		integratedDamage.clear()

func applyEnergyDamage(energy : float, point : Vector2, delta : float):
	energy -= energy_damage_shield * delta
	if energy > 0.0:
		emit_signal("damageThermal", energy * energy_damage_multi, point, delta)
		if randf() < energy / thermalSparkRate and not sparkedThisFrame:
			var si : Node2D = energyHitSparks.instance()
			add_child(si)
			si.global_position = point
			sparkedThisFrame = true
	return energy

func applyKineticDamage(energy : float, point : Vector2, delta = null):
	if not delta:
		delta = 1.0 / Settings.getFps()
	energy -= kinetic_damage_shield * delta
	if energy > 0.0 and not cutscene:
		emit_signal("damageImpact", energy * kinetic_damage_multi, point, delta)

func applyEmpDamage(energy : float, point : Vector2, delta : float):
	var damage : float = max(energy - empShield * 1000 * delta, 0)
	if damage > 0 and not cutscene:
		var newEnergy : float = max(damage - (emp_damage_shield * delta), 0.0) * emp_damage_multi
		if newEnergy > 0.0:
			emit_signal("damageEMP", newEnergy, point, delta)
			empLevel = clamp(empLevel + newEnergy / empScale, 0, 1.0)
