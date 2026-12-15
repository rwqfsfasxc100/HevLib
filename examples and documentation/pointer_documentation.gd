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

extends Reference

class Achievements:
	const description = "Helper functions to fetch achievement and stat data"
	const methods = {
		"__get_achievement_data" : {
			"description":"Fetches information regarding a specific achievement",
			"args":[
				"achievementID -> (String) achievement ID to fetch the data of."
			],
			"return":[
				"Dictionary with the following formatting:",
				" name (String) -> the achievement name. Identical to the achievementID arg.",
				" isUnlocked (bool) -> whether the achievement is registered as unlocked.",
				" stat (String) -> if the achievement has a respective stat. Will be empty if it does not.",
				" limit (float) -> if the achievement has a stat, will be the required value of the stat for the achievement to be earned. Will be -1.0 if it doesn't have a stat",
				" data (Array/Dictionary/null) -> if the achievement has additional information, will be provided through an array. currently only used by playtime achievements to list the required ships/equipment to earn the achievement, and if not will be null",
				" rare (bool) -> whether the achievement is considered to be rare by the game",
				" spoiler (bool) -> whether the achievement is spoilered on Steam",
			],
		},
		"__get_stat_data" : {
			"description":"Fetches information regarding a specific stat.",
			"args":[
				"stat (String) -> The stat to fetch. If it does not start with 'stat:', it will be added to make sure that it can be fetched."
			],
			"return":[
				"Float for the value of the stat"
			]
		},
		"__get_achievement_percentage" : {
			"description":"Provides your current achievement completion percentage",
			"return":[
				"Float for the completion percentage out of 100"
			]
		},
		"__get_current_achievements" : {
			"description":"Provides a dictionary containing all achievement and stat data",
			"return":[
				"Dictionary containing all achievement-adjacent information",
				" allAchievements (Array) -> the names of all achievements currently registered by the game",
				" unlockedAchievements (Array) -> the names of all currently achieved achievements",
				" lockedAchievements (Array) -> the names of all locked achievements",
				" stats (Array) -> the names of all stats currently with earned values. Not all stats may be registered",
			]
		},
		"__get_steam_achievement_percentages" : {
			"description":"Provides a dictionary containing every achievement with the Steam unlock percentage as it's key",
			"return":[
				"Dictionary containing every achievement with the Steam unlock percentage as it's key"
			]
		},
	}
class ConfigDriver:
	const description = "Provides functions that unify and handle a configuration system for mods"
	const methods = {
		"__store_config" : {
			"description":"Stores an entire dictionary's worth of data inside a config. Will override settings if they already exist, otherwise will be added to the config.",
			"args":[
				"configuration -> (Dictionary) providing the configs. Must be at least three levels deep to cover sections, keys, and their values (i.e. {'section':{'setting_1':true,'setting_2':false}})",
				"mod_id -> (String) providing the mod/identifier to store the config behind. Cannot contain forward slashes (/) or spaces ( ), and these will be removed when being processed.",
				"cfg_filename (optional) -> (String) used for the file this config is stored in within the 'user://cfg/' folder. Defaults to 'Mod_Configurations.cfg'"
			],
		},
		"__store_value" : {
			"description":"Stores an individual setting to the config.",
			"args":[
				"mod_id -> (String) providing the mod/identifier to store the config to. Cannot contain forward slashes (/) or spaces ( ), and these will be removed when being processed.",
				"section -> (String) for the config's section to store under",
				"key -> (String) for the setting value to store.",
				"value -> The value being stored to the config.",
				"cfg_filename (optional) -> (String) used for the file this config is stored in within the 'user://cfg/' folder. Defaults to 'Mod_Configurations.cfg'"
			],
		},
		"__get_config" : {
			"description":"Fetches the entire config dictionary for a given mod/identifier",
			"args":[
				"mod_id -> (String) providing the mod/identifier to fetch the config from. Cannot contain forward slashes (/) or spaces ( ), and these will be removed when being processed.",
				"cfg_filename (optional) -> (String) used for the file this config is stored in within the 'user://cfg/' folder. Defaults to 'Mod_Configurations.cfg'"
			],
			"return":[
				"Dictionary containing the entire config."
			]
		},
		"__get_value" : {
			"description":"Fetches an individual setting and returns it's value",
			"args":[
				"mod_id -> (String) providing the mod/identifier to fetch the config from. Cannot contain forward slashes (/) or spaces ( ), and these will be removed when being processed.",
				"section -> (String) for the config's section to fetch from.",
				"key -> (String) for the setting value to get.",
				"default (optional) -> (Variant) a default value to return if the config doesn't exist. Defaults to null",
				"cfg_filename (optional) -> (String) used for the file this config is stored in within the 'user://cfg/' folder. Defaults to 'Mod_Configurations.cfg'"
			],
			"return":[
				"Variant from the setting. Indeterminable from a documentation standpoint."
			]
		},
		"__establish_connection" : {
			"description":"Connects a method within an object to be called whenever the config changes",
			"args":[
				"method -> (String) method name to be called when the config changes",
				"node -> (Object) the object that will be receiving the method call",
				"type (optional) -> (String) for the connection mode. Accepts the following: config -> will update whenever the config changes; input -> will update only whenever an input-type config changes; both -> connects with both type, but has to use a separate method to connect the input type due to technical limitations",
				"input_method (optional) -> (String) for the method name the input change uses when `type` is set to `both`. Even if using the default method name, this should at least be defined when calling this to help readability. Defaults to 'input_changed'.",
			],
		},
		"__remove_connection" : {
			"description":"Disconnects any connections made by __establish_connection, using the same operands",
			"args":[
				"method -> (String) method name that the object has been connected to",
				"node -> (Object) the object that would have been receiving the method call",
				"type (optional) -> (String) for the connection mode. Accepts the following: config -> will update whenever the config changes; input -> will update only whenever an input-type config changes; both -> connects with both type, but has to use a separate method to connect the input type due to technical limitations",
				"input_method (optional) -> (String) for the method name the input change used when connected to the `both` type, and needs to be used if `both` was ever used to connect. Defaults to 'input_changed'",
			],
		},
		"__get_minmax_string_from_dict" : {
			"description":"Creates a string for a mod from a dictionary, with possible versions shown if provided",
			"args":[
				"requirement -> (Dictionary) containing the mod data. MUST have `mod_id` for the mod ID string, can also have `minimum_version`/`min_version` for the minimum mod version, or `maximum_version`/`max_version` for the maximum mod version"
			],
			"return":[
				"String containing the mod's data"
			]
		},
		"__change_made" : {
			"description":"Marks the config as needing to be saved on the next physics frame.",
		},
		"__subscribed_changes" : {
			"description":"Internal method used to process any changes for objects subscribed to a setting change",
		},
		"__input_change_made" : {
			"description":"Internal method used to process any changes made specifically to input type configs",
		},
		"__subscribe_to_setting_change" : {
			"description":"Connects an object to call a method when a specific setting has been changed",
			"args":[
				"method -> (String) for the method to connect to",
				"object -> (Object) to connect to for the method call",
				"id -> (String) mod/identifier for the config to check",
				"section -> (String) the config section to get the setting from",
				"setting -> (String) the specific setting to check against"
			]
		},
		"__disconnect_subscription" : {
			"description":"Disconnects any established subscriptions made for a setting",
			"args":[
				"method -> (String) for the method to connect to",
				"object -> (Object) to connect to for the method call",
				"id -> (String) mod/identifier for the config to check",
				"section -> (String) the config section to get the setting from",
				"setting -> (String) the specific setting to check against"
			]
		},
		"__truncate_mod_id" : {
			"description":"Formats a string as if it were being handled as a config mod/identifier, stripping out all spaces and forward slashes",
			"args":[
				"mod_id -> (String) used for the formatted mod/identifier"
			],
			"return":[
				"String formatted to a mod id"
			]
		},
		"__truncate_section" : {
			"description":"Formats a string for sections by stripping out forward slashes",
			"args":[
				"section -> (String) used for formatting"
			],
			"return":[
				"String formatted to a section name"
			]
		},
		"__truncate_to_setting_entry" : {
			"description":"Converts a mod/identifier and section to fetch the config by it's internal name. Formatting is handled by the method, so inputs do not need to be sanitized",
			"args":[
				"mod_id -> (String) used for the formatted mod/identifier",
				"section -> (String) used for formatting"
			],
			"return":[
				"String formatted by mod_id/section, with all other parts cut out."
			]
		},
		"__validate_dictionary" : {
			"description":"Checks a dictionary for any config and mod limitations to see if it would be permitted",
			"args":[
				"data_dict -> (Dictionary) input data dictionary for checking.",
				"check_config (optional) -> (bool) whether configs should be checked. Defaults to `true`",
				"check_requirements (optional) -> (bool) whether mod requirements should be checked. Defaults to `true`",
				"check_incompatibilities (optional) -> (bool) whether mod incompatibilities should be checked. Defaults to `true`",
				"config_entry_override (optional) -> (String) the entry name that is checked against the dictionary for what it uses to store config data. Defaults to 'config'",
				"mod_requirements_entry_override (optional) -> (String) the entry name that is checked against the dictionary for what it uses to store mod requirements data. Defaults to 'mod_requirements'",
				"mod_incompatibilities_entry_override (optional) -> (String) the entry name that is checked against the dictionary for what it uses to store mod incompatibility data. Defaults to 'mod_incompatibilities'"
			],
			"return":[
				"bool for whether the dictionary is valid for processing"
			]
		},
		"__config_parse" : {
			"description":"Opens a config file and converts it to a dictionary",
			"args":[
				"file_path -> (String) filepath for the config file to open"
			],
			"return":[
				"Dictionary containing the config's data"
			]
		},
		"__config_store" : {
			"description":"Stores a dictionary as a raw config as literally as possible",
			"args":[
				"dictionary -> (Dictionary) the data being stored",
				"file_path -> (String) filepath storing the config to"
			],
		},
	}

class DataFormat:
	const description = "Methods used to assist with the manipulation and loading of data"
	const methods = {
		"__array_to_string" : {
			"description":"Converts an array into a string. Unlike String.join(), accepts any array type and will convert components to a string as best as possible.",
			"args":[
				"arr -> (Array) input array to be concatenated into a string"
			],
			"return":[
				"String containing the concatenated array"
			]
		},
		"__get_vanilla_version" : {
			"description":"Fetches the game's current version. May break if any mods change the version label.",
			"return":[
				"Array containing the major, minor, and bugfix versions"
			]
		},
		"__sift_dictionary" : {
			"description":"Checks a dictionary for any keys matching within an array.",
			"args":[
				"dictionary -> (Dictionary) the dictionary checked for keys",
				"search_keys -> (Array) containing all keys that are being looked for. Note that values for keys will also be checked as well"
			],
			"return":[
				"Array containing all found keys and values matching the searched keys array"
			]
		},
		"__compare_versions" : {
			"description":"Compares two semantically formatted versions. Primary version must be equal or newer than the checked version to return true, otherwise returns false.",
			"args":[
				"primary_major -> (int) major version number of the primary version",
				"primary_minor -> (int) minor version number of the primary version",
				"primary_bugfix -> (int) bugfix version number of the primary version",
				"compare_major -> (int) major version number of the compared version",
				"compare_minor -> (int) minor version number of the compared version",
				"compare_bugfix -> (int) bugfix version number of the compared version",
				"invert (optional) -> (bool) whether the search should be primary <= compare rather than primary >= compare",
			],
			"return":[
				"Bool that's true only when the primary version is equal or higher than the compared version"
			]
		},
		"__compare_version_arrays" : {
			"description":"Compares two semantically formatted versions as PoolIntArrays. Primary version must be equal or newer than the checked version to return true, otherwise returns false. Both arrays must have at least 3 members, or else always returns false",
			"args":[
				"primary -> (PoolIntArray) primary version. Must contain at least 3 members or else the method fails",
				"compare -> (PoolIntArray) compared version. Must contain at least 3 members or else the method fails",
				"invert (optional) -> (bool) whether the search should be primary <= compare rather than primary >= compare",
			],
			"return":[
				"Bool that's true only when the primary version is equal or higher than the compared version"
			]
		},
		"__sift_ship_config" : {
			"description":"Similar to __sift_dictionary, however assumes the dictionary is a ship config and returns the entries in a ship config-like format (i.e. cargo.equipment.SYSTEM_CARGO_MPU_BULK)",
			"args":[
				"dictionary -> (Dictionary) the ship config to sort through",
				"search_keys -> (Array) list of string entries to search for",
				"cfgs_to_ignore -> (Array) any keys within the config to remove from the search. Due to the way this works, it's highly recommended to do a deep duplication of the dictionary before searching.",
				"return_only_system_names (optional) -> (bool) whether the output array should ONLY be system names and not the entire config path. Defaults to false"
			],
			"return":[
				"Array of systems that exist within the dictionary, with the config directory attached."
			]
		},
		"__get_script_constant_map_without_load" : {
			"description":"Similar to the Script.get_script_constant_map() method, however does not load the script and unlike that method is deterministic in the order of constants.",
			"args":[
				"script_path -> (String) for the file path to open"
			],
			"return":[
				"Dictionary containing each constant and it's value"
			]
		},
		"__get_script_variables_without_load" : {
			"description":"Fetches the initial values of a script without loading it. NOTE: There may be issues with some variables that set their value on initialization.",
			"args":[
				"script_path -> (String) for the file path to open"
			],
			"return":[
				"Dictionary containing each variable and it's value"
			]
		},
		"__trim_scripts" : {
			"description":"Opens a script and fetches information regarding variables and nodes without loading it.",
			"args":[
				"file_path -> (String) filepath of the script",
				"get_detailed_operands (optional) -> (bool) Whether any arguments and return types for methods or signals should be checked. Only use if you need it, as it slows down the process a lot. Defaults to `false`",
				"trim_unnecessary_newlines (optional) -> (bool) Whether the returned script should have any multiline variables (i.e. Arrays, Dictionaries, etc.) concatenated into a single line. Defaults to `false`",
				"recurse_through_base_scripts (optional) -> (bool) If the script extends from another script, this allows it to recurse through the extended script(s) to fetch information from those. NOTE: Scripts extended by mods do affect this. Defaults to `true`",
			],
			"return":[
				"Array containing several constituent parts for specific data types",
				" script -> (String) containing source code for the fetched script only containing variables, and constants from the script",
				" variables -> (Array) containing the names of all variables within the script",
				" constants -> (Array) containing the names of all constants within the script",
				" signals -> (Array) containing the names of all signals within the script",
				" methods -> (Array) containing the names of all methods within the script",
				" signal args -> (Array) of arrays containing the names of all arguments for the respective signal. The index of each array is respective of the index of the signal's name, and will be empty if the signal has no arguments",
				" method args -> (Array) of arrays containing the names and types for the respective method. The index of each array is respective of the index of the method's name, and will be empty if the method has no arguments. If an argument uses a specific type, will be formatted as `<arg name>: <arg type>`",
				" method return type -> (Array) of strings for the type that the method will return as. If not specified, will be blank. NOTE: If the method explicitely returns void, then it will state a void return type.",
			]
		},
		"__trim_script_object" : {
			"description":"Identical to __trim_scripts, however file_path is replaced by script_source and uses a script object.",
			"args":[
				"script_source -> (Script) script object to be trimmed",
				"get_detailed_operands (optional) -> (bool) Whether any arguments and return types for methods or signals should be checked. Only use if you need it, as it slows down the process a lot. Defaults to `false`",
				"trim_unnecessary_newlines (optional) -> (bool) Whether the returned script should have any multiline variables (i.e. Arrays, Dictionaries, etc.) concatenated into a single line. Defaults to `false`",
				"recurse_through_base_scripts (optional) -> (bool) If the script extends from another script, this allows it to recurse through the extended script(s) to fetch information from those. NOTE: Scripts extended by mods do affect this. Defaults to `true`",
			],
			"return":[
				"Array containing several constituent parts for specific data types",
				" script -> (String) containing source code for the fetched script only containing variables, and constants from the script",
				" variables -> (Array) containing the names of all variables within the script",
				" constants -> (Array) containing the names of all constants within the script",
				" signals -> (Array) containing the names of all signals within the script",
				" methods -> (Array) containing the names of all methods within the script",
				" signal args -> (Array) of arrays containing the names of all arguments for the respective signal. The index of each array is respective of the index of the signal's name, and will be empty if the signal has no arguments",
				" method args -> (Array) of arrays containing the names and types for the respective method. The index of each array is respective of the index of the method's name, and will be empty if the method has no arguments. If an argument uses a specific type, will be formatted as `<arg name>: <arg type>`",
				" method return type -> (Array) of strings for the type that the method will return as. If not specified, will be blank. NOTE: If the method explicitely returns void, then it will state a void return type.",
			]
		},
		"__compile_script" : {
			"description":"Compiles provided source code into a new script object",
			"args":[
				"source_code -> (String) the source code for the script",
				"use_cache (optional) -> (bool) whether a copy of the script should be stored in cache",
			],
			"return":[
				"Script object using the provided source"
			]
		},
		"__compile_script_object" : {
			"description":"Compiles provided source code into a new script and creates a new object from it. NOTE: This is a cached operation, and the provided object will be the same if generated from previous code unless set to use a new object.",
			"args":[
				"source_code -> (String) the source code for the script.",
				"params (optional) -> Any parameters for the object if needed by it's `_init` method. Multiple arguments can be passed by using an array. Defaults to `[]`",
				"new_object (optional) -> (bool) whether to create a new object instead of fetching the old one from the cache. Defaults to `false`",
				"use_cache (optional) -> (bool) whether a copy of the script should be stored in cache",
			],
			"return":[
				"Object with the new script set as it's script"
			]
		},
		"__extend_script" : {
			"description":"Extends a script from a filepath. Similar to the installScriptExtension method used in ModMain scripts",
			"args":[
				"file_path -> (String) file path for the script extension.",
			],
		},
		"__override_script" : {
			"description":"Overrides a script with another script.",
			"args":[
				"file_path -> (String) file path for the script extension.",
				"original_path -> (String) file path for the script to be overriden",
			],
		},
		"__replace_resource" : {
			"description":"Sets the path for a resource to a specific path, equivalent to the replaceScene methods from modmains.",
			"args":[
				"resource_path -> (String) the file path of the scene or resource to be used to update the resource.",
				"original_path -> (String) the original file path of the scene to be updated.",
			],
		},
		"__convert_var_from_string" : {
			"description":"Converts a string containing a variable in the literal sense (as if it were written in a script) into it's variant form. NOTE: Strings need to have their quotes inside the string quotes to be considered valid. E.g. `\"\"this is a string\"\"`, \"Vector2(1,2)\"",
			"args":[
				"string -> (String) the variable written in the literal sense as a string",
				"constant (optional) -> Whether the variable should use a constant or variant definition for it. Setting this to false can be useful if the desired output cannot be stored as a constant when in a script. Defaults to `true`",
			],
			"return":[
				"Variant from the literal conversion"
			]
		},
		"__load_if_can" : {
			"description":"Loads a resource at the provided filepath and stores it, acting as a boolean to check if it exists or not. Stored objects will be initialized as null, and if the output of this method would be null, will be reflected by the last load.",
			"args":[
				"filepath -> (String) the file path to the desired resource to load",
				"type_hint (optional) -> (String) whether to define a specific resource type that this object has to be. Equivalent to the similar property for ResourceLoader.load(). Defaults to \"\"",
				"override_cache (optional) -> (bool) whether to load the resource anew, ignoring the cache. Equivalent to the similar property for ResourceLoader.load(). NOTE: Setting this true can be problematic with extended scripts. Defaults to false",
			],
			"return":[
				"Bool for whether the object was loaded or not."
			]
		},
		"__get_load" : {
			"description":"Fetches the last object loaded by __load_if_can. Note that if the load failed or if the object is invalid, it will null the object, so make sure to use that method to confirm a load before trying to fetch the object.",
			"args":[
				
			],
			"return":[
				"The loaded object, or null."
			]
		},
		"__is_valid_url" : {
			"description":"Checks a provided URL to see if it's valid.",
			"args":[
				"URL -> (String) the URL to be checked",
			],
			"return":[
				"Bool for whether the URL is valid."
			]
		},
		"__split_array_by_length" : {
			"description":"splits a provided array (or array of any Pool type) into an array containing arrays of the input's type by the splitting ammount. Also lets you return one of these specific sections instead.",
			"args":[
				"arr -> (Array/PoolArray) input array for ",
				"length -> (int) the size of each section to be split into. If the array does not split evenly by this ammount, the last array will be the remainder",
				"specific_section (optional) -> (int) the index of the specific section to be fetched. If this value is out of bounds of the indeces of the usual output array, it will return an empty array. This can be useful to get specific parts of a very large array without needing to hang the game trying to fetch all at once. Defaults to `-1`",
			],
			"return":[
				"Array containing the arrays/pools for each section split by length",
				"If specific_section is set and in bounds of the usual output, will instead return the corresponding array/pool."
			]
		},
		"__stringify_property" : {
			"description":"Converts a property into a string literal that can be used inside a script file.",
			"args":[
				"property -> (Variant) the property to be converted into a string literal.",
				"depth (optional) -> (int) for any array-like or dictionary properties, the base tab depth for the properties. If not doing anything clever, best leaving at default. Defaults to '0'.",
				"stringify (optional) -> (bool) whether the output should be encased in double quotes and ready to be inserted into a script file. Should only be disabled if the returned string is being added to another output. Defaults to 'true'.",
			],
			"return":[
				"String containing the property as could be inserted into a script file. Will still need property identifiers (var, const, etc.)"
			]
		},
		"__reserve_in_array" : {
			"description":"A safer resize method for arrays that works on a relative size change, and initializes blank spaces with a blanked/zeroed value (or null for regular arrays). Can also reduce size safely and ensures the size never goes below zero. Returns null if inputting any non-array property.",
			"args":[
				"array -> (ANY Array/PoolArray) the array to be resized. Returns null if not an array constructor.",
				"count -> (int) the size to change the array by. Can be negative to reduce the size by X indeces.",
				"absolute (optional) -> (bool) whether count acts as the absolute size instead of the relative size change."
			],
			"return":[
				"Array/PoolArray of the respective input type with the readjusted size.",
				"null if `array` was not an array constructor."
			]
		},
		"__to_uint32" : {
			"description":"Converts an integer into an unsigned 32 bit integer",
			"args":[
				"integer -> (int) the input integer"
			],
			"return":[
				"int for the unsigned 32 bit value"
			]
		},
		"__get_crc_32" : {
			"description":"Calculates the 32-bit CRC checksum from a set of bytes",
			"args":[
				"bytes -> (PoolByteArray) bytes to generate the checksum from"
			],
			"return":[
				"int for the 32 bit checksum"
			]
		},
		"__get_uint32_from_buffer" : {
			"description":"Fetches the next 32 bits from a PoolByteArray and provides it as an unsigned 32 bit int",
			"args":[
				"buffer -> (PoolByteArray) bytes to fetch the integer from",
				"offset (optional) -> (int) the position to offset the bytes to fetch. Defaults to 0"
			],
			"return":[
				"int for the unsigned 32 bit value"
			]
		},
		"__get_uint16_from_buffer" : {
			"description":"Fetches the next 16 bits from a PoolByteArray and provides it as an unsigned 16 bit int",
			"args":[
				"buffer -> (PoolByteArray) bytes to fetch the integer from",
				"offset (optional) -> (int) the position to offset the bytes to fetch. Defaults to 0"
			],
			"return":[
				"int for the unsigned 16 bit value"
			]
		},
		"__decompress_raw_deflate_stream" : {
			"description":"Decompresses a DEFLATE data stream without the header or uint32 Adler. PoolByteArray.decompress() requires the proper headers, which can't be created without knowing the decompressed data.",
			"args":[
				"buffer -> (PoolByteArray) bytes that form the DEFLATE stream",
				"max_size (optional) -> (int) if above zero, the maximum size for the output data. Use for potentially untrustworthy data. Defaults to 0"
			],
			"return":[
				"PoolByteArray for the raw, uncompressed data"
			]
		},
		"__compress_to_raw_deflate_stream" : {
			"description":"Compresses a PoolByteArray to form a DEFLATE data stream without the header or uint32 Adler",
			"args":[
				"buffer -> (PoolByteArray) bytes for the raw, uncompressed data."
			],
			"return":[
				"PoolByteArray that form the DEFLATE stream"
			]
		},
		"__ensure_string_is_url" : {
			"description" : "Reformats a provided string to make it a valid URL string.",
			"args" : [
				"URL -> (String) the URL to be converted"
			],
			"return" : [
				"String for the normalized URL"
			]
		},
		"__compress_text" : {
			"description" : "Converts a string into valid GDScript for a PoolByteArray containing the string's data",
			"args" : [
				"txt -> (String) The string to be compressed"
			],
			"return" : [
				"String: The PoolByteArray literal with the decompress call appended."
			]
		},
		"__store_8_in_buffer" : {
			"description" : "Stores an unsigned 8-bit integer in a PoolByteArray",
			"args" : [
				"byte -> (int) The integer to convert to bytes",
				"buffer (optional) -> (PoolByteArray) A PoolByteArray to have the integer appended tp. Defaults to PoolByteArray()",
			],
			"return" : [
				"PoolByteArray: The PoolByteArray with the integer appended"
			]
		},
		"__store_16_in_buffer" : {
			"description" : "Stores an unsigned 16-bit integer in a PoolByteArray",
			"args" : [
				"byte -> (int) The integer to convert to bytes",
				"buffer (optional) -> (PoolByteArray) A PoolByteArray to have the integer appended tp. Defaults to PoolByteArray()",
				"little_endian (optional) -> (bool) Whether to format as little-endian (lowest byte first). Defaults to true"
			],
			"return" : [
				"PoolByteArray: The PoolByteArray with the integer appended"
			]
		},
		"__store_32_in_buffer" : {
			"description" : "Stores an unsigned 32-bit integer in a PoolByteArray",
			"args" : [
				"byte -> (int) The integer to convert to bytes",
				"buffer (optional) -> (PoolByteArray) A PoolByteArray to have the integer appended tp. Defaults to PoolByteArray()",
				"little_endian (optional) -> (bool) Whether to format as little-endian (lowest byte first). Defaults to true"
			],
			"return" : [
				"PoolByteArray: The PoolByteArray with the integer appended"
			]
		},
		"__store_64_in_buffer" : {
			"description" : "Stores a signed 64-bit integer in a PoolByteArray",
			"args" : [
				"byte -> (int) The integer to convert to bytes",
				"buffer (optional) -> (PoolByteArray) A PoolByteArray to have the integer appended tp. Defaults to PoolByteArray()",
				"little_endian (optional) -> (bool) Whether to format as little-endian (lowest byte first). Defaults to true"
			],
			"return" : [
				"PoolByteArray: The PoolByteArray with the integer appended"
			]
		},
	}

class DriverManagement:
	const description = "Contains methods used to fetch driver information from mods"
	const methods = {
		"__get_drivers" : {
			"description":"Fetches driver data from the filesystem",
			"args":[
				"get_ids (optional) -> (Array) mod IDs to fetch specific drivers from. If left empty, fetches all drivers. Defaults to `[]`"
			],
			"return":[
				"Array of dictionaries for each mod's drivers, with each dictionary being formatted as such:",
				" drivers -> dictionary containing all drivers for the specific mod, with each entry formatted as such: {<driver name (String, e.g. ADD_EQUIPMENT_ITEMS.gd)>:<driver contents (Dictionary)>}",
				" id -> (String) ID of this mod. Not present if the mod doesn't have an ID.",
				" priority -> (int) mod's priority. Will be zero if not defined in the mod main.",
				" mod_directory -> (String) the path to the mod's directory, or where the ModMain.gd file exists in",
			]
		},
		"__get_drivers_from_modmain_path" : {
			"description":"Fetches drivers from a ModMain.gd filepath",
			"args":[
				"file_path -> (String) the filepath to the ModMain.gd file",
			],
			"return":[
				"Dictionary with each driver script name as a key, with a dictionary containing it's constant map as the respective value."
			]
		},
		"__is_driver_file" : {
			"description":"Checks a provided filepath to see if it's a driver file or not",
			"args":[
				"file_path -> (String) the filepath to check. Does not need to exist, rather just if it could be a valid driver."
			],
			"return":[
				"bool for whether the filepath is a valid driver or not"
			]
		},
		"__get_specific_driver_type" : {
			"description" : "Fetches all registered drivers of the provided type.",
			"args" : [
				"desired_driver -> (String) the driver type to fetch."
			],
			"return" : [
				"Array: all driver data for the desired driver, or an empty array if it's unused or is not a registered driver."
			]
		},
		"__compile_driver" : {
			"description" : "Compiles a driver from file to a HLZ PoolByteArray",
			"args" : [
				"file_path -> (String) the filepath of the driver file."
			],
			"return" : [
				"PoolByteArray: The HLZ bytes of the compiled driver."
			]
		},
		"__decompile_driver" : {
			"description" : "Extracts driver data from a HLZ-formatted .hldriver file",
			"args" : [
				"file_path -> (String) the filepath of the compiled .hldriver file."
			],
			"return" : [
				"Dictionary: The content of the driver."
			]
		},
	}

class Equipment:
	const description = "Contains internal methods used for creating equipment scenes. Use at your own discretion"
	const methods = {
		"__make_equipment_for_scene" : {
			"description":"Internal method for creating a scene string for an equipment item to be added to an Upgrades.tscn scene package.",
			"args":[
				"equipment_data -> (Dictionary) the dictionary containing equipment item data",
				"slot_node_name -> (String) the node name for the slot the equipment is being added to",
				"system_slot -> (String) the ship slot the equipment is being added to"
			],
			"return":[
				"String containing a full equipment item"
			]
		},
		"__make_slot_for_scene" : {
			"description":"Internal method for creating a scene string for a slot to be added to an Upgrades.tscn scene package.",
			"args":[
				"slot_data -> (Dictionary) dictionary containing slot data"
			],
			"return":[
				"Array containing a full slot item"
			]
		},
	}

class Events:
	const description = "Contains methods to help spawn or clear events in the ring"
	const methods = {
		"__spawn_event" : {
			"description":"Spawns an event in the rings",
			"args":[
				"event -> (String) the event name to be spawned",
				"ring -> TheRing node. Must be present to work.",
				"parameters (optional) -> (Dictionary) Any parameters used for spawning events. Defaults to `{}`. Currently supports:",
				"	legacy -> (bool) whether it should use a very old hacky method of hijacking the testSpecificStoryElement property to spawn the event. Has to wait at least 0.1 seconds inbetween spawns. Defaults to `false`",
				"	inject -> (bool) whether the event should be placed directly in the ring, bypassing any event handling methods. Has issues with POI-based events. Defaults to `false`",
#				"	x_direction -> (float) horizontal direction which the event will be spawned in. Will be clamped if it exceeds -1 or 1. Defaults to a random range between -1 and 1.",
#				"	y_direction -> (float) vertical direction which the event will be spawned in. Will be clamped if it exceeds -1 or 1. Defaults to a random range between -1 and 1.",
#				"	spawn_direction_scale -> (float) how much your ship's velocity will be scaled by when calculating the offset added by your velocity. Defaults to 0.75",
#				"	oddity_spawn_radius_min -> (int) minimum distance the event will spawn under normal conditions. NOTE: 1 unit represents 100 cm. Defaults to 24000",
#				"	oddity_spawn_radius_min_cutscene -> (int) minimum distance the event will spawn while in a cutscene (which only happens during astrogation in the vanilla game to make POI events close to the ship when travelling). NOTE: 1 unit represents 100 cm. Defaults to 6000",
#				"	oddity_spawn_radius_max -> (int) maximum distance the event is allowed to spawn at under normal conditions",
				"delay_seconds (optional) -> (float) if set above zero, the number of seconds before the event is spawned",
			],
		},
		"__clear_event" : {
			"description":"Clears all objects related to a defined event from the ring",
			"args":[
				"event -> (String) the event name to be removed",
				"ring -> TheRing node. Must be present to work.",
				"clear_related_poi -> (bool) Whether any POI with the same event name near deleted objects should be deleted as well. Defaults to `true`",
				"clear_in_cargo -> (bool) Whether to remove any event-related oddities considered inside the cargo bay of or attached to other ships. Defaults to `false`"
			],
		},
	}

class FileAccess:
	const description = "Methods to aide with file interactions"
	const methods = {
		"__get_file_content" : {
			"description":"Method that simplifies the usual process of File.get_as_text()",
			"args":[
				"file_path -> (String) the file path to be read"
			],
			"return":[
				"String with the contents of the file"
			]
		},
		"__copy_file" : {
			"description":"Copies a file to a folder, overriding files without warning. Automatically handles conversion of file path formatting.",
			"args":[
				"file_path -> (String) the path to the file to be copied",
				"folder -> (String) the directory to copy the file to",
			],
			"return":[
				"Error code for the copy operation"
			]
		},
		"__load_png" : {
			"description":"Reads and parses a PNG file during runtime, without the need to precompile to STEX. Also supports JPG/JPEG, BMP, and WEBP formats.",
			"args":[
				"filepath -> (String) the file path to the PNG file",
				"fallback (optional) -> (Image) an image resource to use as a fallback if the image file provided by filepath fails to load."
			],
			"return":[
				"ImageTexture containing the image."
			]
		},
		"__precache_mod_file" : {
			"description":"Prepares a file to be copied to the mod folder. This will mark the game for needing a restart, which Mod Menu 2 will start requesting upon opening it.",
			"args":[
				"filepath -> (String) the file path to the mod.",
				"recompile (optional) -> (bool) whether to compile all scripts within the zip file."
			],
		},
		"__load_precached_mods" : {
			"description":"Copies any prepared mods to the mod folder, and reboots if there are mods to copy. Normally this is done on game boot to provide a reliable experience for players. NOTE: Rebooting will happen at all cases with mods existing, even if it's safe to copy.",
		},
		"__save_stex(image:Image, file_path:String, flags:int=0)" : {
			"description":"Saves a provided image resource as a .stex file",
			"args":[
				"image -> (Image) the image data to be saved.",
				"file_path -> (String) the file path to save the .stex file to. Note that this always changes the extension to .stex",
				"flags (optional) -> (int) the texture flags for the image. Check the Texture.Flags enum for reference."
			]
		},
		"__get_uid_of_file" : {
			"description":"Returns a unique identifier string for the provided file.",
			"args":[
				"file_path -> (String) file path to check."
			],
			"return":[
				"String for the file uid. Will be an empty string if the file does not exist."
			]
		},
		"__file_output_to_buffer" : {
			"description":"Ensures a file input is a PoolByteArray.",
			"args":[
				"content -> (String/PoolByteArray) file content. Can be either a string or PoolByteArray"
			],
			"return":[
				"PoolByteArray for the output buffer."
			]
		},
		"__file_exists" : {
			"description":"An all-encompassing method to determine if a file exists in the filesystem, without the need to query File and ResourceLoader directly",
			"args":[
				"file_path -> (String) the file path to the desired resource to check. Can be both relative, global, or OS-global",
			],
			"return":[
				"Bool for whether the file at file_path exists or not."
			]
		},
		"__get_real_filename_from_compiled_resource" : {
			"description":"If the provided filepath would match a compiled resource (extension is .gdc or .converted.res), matches an appropriate filepath where the actual resource exists for it.",
			"args":[
				"file_path -> (String) Filepath for the file to check"
			],
			"return":[
				"Actual resource path for the file. Returns the provided filepath if it doesn't match."
			]
		},
		"__get_dependancies_for_file" : {
			"description":"Fetches all resource dependancies for the provided filepath, including compiled .res and .gdc files found within the .pck file. Can optionally perform a deep check for res:// filepaths not exposed by ResourceLoader.",
			"args":[
				"file_path -> (String) the resource's filepath to check.",
				"deep_search (optional) -> (bool) whether to perform a deep search for all res:// file paths within the resource. Defaults to false"
			],
			"return":[
				"PoolStringArray containing all dependancy file paths."
			]
		},
		"__store_default_if_file_missing" : {
			"description" : "Stores content if a file doesn't exist",
			"args" : [
				"file_path -> (String) the filepath for the file to check.",
				"data -> (PoolByteArray) The data to be set as the file's content if it doesn't exist."
			],
			"return" : [
				"bool: true if the file didn't exist, false if otherwise"
			]
		},
		"__save_file_content" : {
			"description" : "Stores a string in a file",
			"args" : [
				"file_path -> (String) The filepath to save the string to",
				"data -> (String) The content to store."
			],
			"return" : [
				
			]
		},
		"__save_file_buffer" : {
			"description" : "Stores a buffer in a file",
			"args" : [
				"file_path -> (String) The filepath to save the content to",
				"data -> (PoolByteArray) The buffer to store."
			],
			"return" : [
				
			]
		},
		"__save_stex" : {
			"description" : "Stores an image resource as a compiled STEX file.",
			"args" : [
				"image -> (Image) The image resource.",
				"file_path -> (String) The file to save the image to.",
				"flags (optional) -> (int) The texture flags to use. Refer to the Texture.Flags enum. Defaults to 0"
			],
			"return" : [
				
			]
		},
	}

class FolderAccess:
	const description = "Methods used to help with directory management"
	const methods = {
		"__check_folder_exists" : {
			"description":"Checks whether a directory exists, and creates it if it doesn't.",
			"args":[
				"folder -> (String) the path to the directory",
				"status_array -> (bool) Whether the output value should be an array containing more verbose information. Defaults to `false`"
			],
			"return":[
				"Bool for whether the directory exists after running this method",
				"If status_array is true, instead returns an array containing two values. First value is whether the directory exists after running the method, and the second is whether it existed before running the method."
			]
		},
		"__recursive_delete" : {
			"description":"Removes a folder and all of it's contents if it's not empty.",
			"args":[
				"path -> (String) path to the folder to be deleted"
			],
			"return":[
				"Bool whether the base directory could be accessed."
			]
		},
		"__fetch_folder_files" : {
			"description":"Fetches a folder's contents",
			"args":[
				"folder -> (String) path to the directory to fetch the contents of",
				"show_folders (optional) -> (bool) Whether to display any subdirectories, which will have a forward slash at the end of the name to differentiate them. Defaults to `false`",
				"return_full_path (optional) -> (bool) Whether to show the full directory path of the file/folder, instead of just the name. Defaults to `false`",
				"globalize_path (optional) -> (bool) Whether to globalize the path with ProjectSettings.globalize_path() Defaults to `false`",
				"recursive_search (optional) -> (bool) whether files would be searched from within subdirectories. Folder paths still respect `show_folders`, and file paths will be relative to the base directory if `return_full_path` is false",
			],
			"return":[
				"Array containing strings for the names of all files and/or folders within the provided directory."
			]
		},
		"__get_first_file" : {
			"description":"Fetches the first file within a directory.",
			"args":[
				"folder -> (String) the path to the directory"
			],
			"return":[
				"String for the first file. If no files exist, string will be empty."
			]
		},
		"__get_folder_structure" : {
			"description":"Fetches the folder structure of a given directory as a dictionary.",
			"args":[
				"folder -> (String)",
				"store_file_content (optional) -> (bool) Whether to store the file content as the value of a file's entry instead of just 'FILE'. Defaults to `false`",
				"recache (optional) -> (bool) whether the directory cache should be re-fetched. Defaults to true"
			],
			"return":[
				"Dictionary containing the entire directory's structure"
			]
		},
		"__get_files_with_extensions" : {
			"description":"Fetches all files within the provided subfolder with an extension that matches one of the contents of the extensions PoolStringArray",
			"args":[
				"folder -> (String) directory path to fetch the files from.",
				"extensions -> (PoolStringArray) extensions to skip. Must not include the period prefix.",
				"recurse_depth (optional) -> (int) how far this operation will search into subfolders. -1 will search indefinitely, and 0 will stick to the provided directory only."
			],
			"return":[
				"Array containing all valid file paths that match the extensions criteria."
			]
		},
		"__get_vanilla_script_and_scenes" : {
			"description":"Fetches all vanilla scripts and scenes from the PCK file. NOTE: editor builds MUST keep GDRE's .autoconverted directory since no PCK file is readily available to source data from. To get PCK data in-editor, use Zip.__load_pck.",
			"return":[
				"PoolStringArray containing all valid scripts and scenes"
			]
		},
	}

class Keymapping:
	const description = "Methods used to manipulate keybinds and other inputs."
	const methods = {
		"__load_inputs_from_string_array" : {
			"description":"Creates input action events for a specific action based on an array of strings for key names",
			"args":[
				"key -> (String) used for the action event name to add the events behind",
				"strings -> (PoolStringArray) used for the input events. Mouse events are prefixed with `Mouse X`; joy button events are prefixed with `JoyButton X`, and joy axis events are prefixed with `JoyAxis X`. Joy axis events can have their number be negative to trigger it in the opposite direction. Anything not using those prefixes will be handled as keyboard inputs.",
			],
		},
		"__load_input_data" : {
			"description" : "Adds input events to a desired input action.",
			"args" : [
				"input_action -> (String) The action the events will be added to",
				"controls -> (Array) Array of strings/Arrays/PoolStringArrays for the binds to add.",
				"opts -> (Dictionary) Additional bind options to alter how they behave when multi-binds is enabled."
			],
			"return" : [
				
			]
		},
		"__define_vanilla_binds" : {
			"description" : "Fetches the default vanilla binds for all input events, based on the ProjectSettings entries",
			"args" : [
				
			],
			"return" : [
				"Dictionary: The action list, with the actions as the keys, and the stringified keys in a PoolStringArray as the values."
			]
		},
		"__get_formatted_vanilla_binds" : {
			"description" : "Provides the vanilla bind schema as formatted for multi-binds",
			"args" : [
				
			],
			"return" : [
				"Dictionary: the bind list, with the actions as the keys, and the respective options dictionaries as the values."
			]
		},
		"__event_to_string" : {
			"description" : "Converts the input event into a regular input event string.",
			"args" : [
				"event -> (InputEvent) The input event. Must be InputEventKey, InputEventMouseButton, InputEventJoypadButton, or InputEventJoypadMotion"
			],
			"return" : [
				"String: the input event string, or an empty string if there isn't a valid InputEvent"
			]
		},
		"__string_to_scancode" : {
			"description" : "Converts the provided input event into a formatted scancode with offsets for non-keyboard types. InputEventMouseButton has an offset of 10_000, InputEventJoypadButton has an offset of 11_000, and InputEventJoypadMotion has an offset of 12_000",
			"args" : [
				"event -> (String) Input event string"
			],
			"return" : [
				"int: Scancode integer for the input event string."
			]
		},
		"__scancode_type_from_string" : {
			"description" : "Equivalent to __string_to_scancode, however inside a PoolIntArray with the second index marking the type. 0 is InputEventKey, 1 is InputEventMouseButton, 2 is InputEventJoypadButton, and 3 is InputEventJoypadMotion",
			"args" : [
				"event -> (String) Input event string"
			],
			"return" : [
				"PoolIntArray: data for the input event string. idx 0 is the event's scancode, and idx 1 is the event type."
			]
		},
		"__match_event_type" : {
			"description" : "Creates a PoolStringArray containing the InputEvent types contained within the event",
			"args" : [
				"event -> (InputEvent) the event to check"
			],
			"return" : [
				"PoolStringArray: the type names of all sub-InputEvent type names"
			]
		},
		"__simulate_input_press" : {
			"description" : "Creates an input event press for the desired action",
			"args" : [
				"action -> (String) The action to call.",
				"continuous (optional) -> (bool) Whether to use Input.parse_input_event instead of Input.action_press. Note: this setting must be true for _input() to receive the input. Defaults to true"
			],
			"return" : [
				
			]
		},
		"__simulate_input_depress" : {
			"description" : "Inverse of __simulate_input_press, creates an input event depress for the desired action",
			"args" : [
				"action -> (String) The action to call.",
				"continuous (optional) -> (bool) Whether to use Input.parse_input_event instead of Input.action_press. Note: this setting must be true for _input() to receive the input. Defaults to true"
			],
			"return" : [
				
			]
		},
		"__get_vanilla_action_list" : {
			"description" : "Gets the names of all Vanilla input events",
			"args" : [
				
			],
			"return" : [
				"PoolStringArray: the input action list"
			]
		},
		"__get_built_in_action_list" : {
			"description" : "Returns a list of all engine built-in input actions",
			"args" : [
				
			],
			"return" : [
				"PoolStringArray: the input action list"
			]
		},
		"__get_opts_from_key_data" : {
			"description" : "Creates an opts dictionary from a keybind dictionary. See method directly for usage.",
			"args" : [
				"key_data -> (Dictionary) The keybind data."
			],
			"return" : [
				"Dictionary: the opts dictionary."
			]
		},
		"__create_input_event" : {
			"description" : "Creates input events from complex action data",
			"args" : [
				"action -> (String) The input action to add events to.",
				"event -> (Array) The input event data",
				"opts -> (Dictionary) Additional options for the keybind."
			],
			"return" : [
				
			]
		},
	}

class ManifestV2:
	const description = ""
	const methods = {
		"__get_mod_data" : {
			"description" : "Returns the dictionary containing all mod data. NOTE: This is not duplicated, and manipulating this without duplication will manipulate it for everything else.",
			"args" : [
				
			],
			"return" : [
				"Dictionary: Contains all mod data by file path."
			]
		},
		"__get_mod_list_keys" : {
			"description" : "Fetches all loaded mod filepaths",
			"args" : [
				
			],
			"return" : [
				"PoolStringArray: the mod filepaths"
			]
		},
		"__get_mod_statistics" : {
			"description" : "Returns some basic statistics for the loaded mods",
			"args" : [
				
			],
			"return" : [
				"Dictionary: The dict containing statistics."
			]
		},
		"__match_mod_path_to_zip" : {
			"description" : "Returns the zip filepath for the desired mod.",
			"args" : [
				"mod_main_path -> (String) The mod filepath to get the zip for"
			],
			"return" : [
				"String: The zip filepath, or a blank string if the zip file couldn't be identified."
			]
		},
		"__concat_mod_info" : {
			"description" : "Creates a simplified dictionary that contains basic information regarding a mod's manifest and modmain (if one exists)",
			"args" : [
				"mod_path -> (String) the filepath of the mod (modmain, or manifest if a modlet)"
			],
			"return" : [
				"Dictionary: A dictionary that contains the mod name, mod path, and regular constants found in a ModMain script."
			]
		},
		"__make_mod_entry" : {
			"description" : "Creates a full dictionary containing information regarding a mod from the output of __concat_mod_info.",
			"args" : [
				"mod -> (Dictionary) the mod's simplified dictionary"
			],
			"return" : [
				"Dictionary: the full mod data dictionary."
			]
		},
		"__get_mod_data_from_files" : {
			"description" : "Creates a dictionary containing common information for a mod. This includes name, priority, version, icon info, library info, and manifest info and data",
			"args" : [
				"script_path -> (String) the filepath for the mod."
			],
			"return" : [
				"Dictionary: Dictionary for the mod. Note that the mod's filepath is the singular key, with the dictionary as the value."
			]
		},
		"__parse_file_as_manifest" : {
			"description" : "Parses an ini-formatted file as a manifest",
			"args" : [
				"file_path -> (String) the filepath of the manifest",
			],
			"return" : [
				"Dictionary: The dictionary containing the manifest's data, with the manifest structure matched to the latest manifest version for standardization."
			]
		},
		"__get_mod_by_id" : {
			"description" : "Gets a mod's data dictionary from it's ID",
			"args" : [
				"id -> (String) the mod ID to fetch.",
				"case_sensitive (optional) -> (bool) whether the ID should be checked in a case-sensitive manner. Defaults to true"
			],
			"return" : [
				"Dictionary: The mod's data dictionary, or a blank dictionary if it couldn't be found."
			]
		},
		"__get_tags" : {
			"description" : "Fetches all tag data",
			"args" : [
				
			],
			"return" : [
				"Dictionary: Dictionary containing all tag data, nested as tag -> mod ID -> tag data"
			]
		},
		"__get_mod_tags" : {
			"description" : "Fetches the tags for a specific mod ID",
			"args" : [
				"mod_id -> (String) the mod ID to fetch."
			],
			"return" : [
				"Dictionary: tag data for the mod, or a blank dictionary if no tags exist or the mod couldn't be found"
			]
		},
		"__get_mods_from_tag" : {
			"description" : "Fetches a list of mods using a specific tag",
			"args" : [
				"tag_name -> (String) The tag to search for "
			],
			"return" : [
				"PoolStringArray: the list of mods with the given tag"
			]
		},
		"__parse_tags" : {
			"description" : "Parses tag data from a manifest to normalize it.",
			"args" : [
				"tag_data -> (Dictionary) tag data to be parsed"
			],
			"return" : [
				"Dictionary: Dictionary that has the tags for the keys, and their raw values for the values."
			]
		},
		"__get_manifest_section" : {
			"description" : "Fetches the manifest section of all manifests, or a specific manifest if desired.",
			"args" : [
				"section -> (String) the manifest section to fetch",
				"mod_id (optional) -> (String) The specific mod to fetch if desired. Defaults to ''"
			],
			"return" : [
				"Dictionary: Dictionary containing the sections by mod name (if all are fetched), the raw section (if a mod's manifest was fetched), or a blank dictionary if the specified mod ID wasn't found"
			]
		},
		"__get_manifest_entry" : {
			"description" : "Similar to __get_manifest_section, fetches a specific manifest entry from all manifests or a specific manifest if desired",
			"args" : [
				"section -> (String) the section to fetch",
				"entry -> (String) the entry to fetch",
				"mod_id (optional) -> (String) the mod ID if a specific mod is desired. Defaults to ''"
			],
			"return" : [
				"Variant: Dictionary containing all manifest values if all are fetched, the value of the entry for a specific entry, or null if the entry wasn't found."
			]
		},
		"__get_mod_ids" : {
			"description" : "Fetches all mod IDs the library is currently aware of",
			"args" : [
				
			],
			"return" : [
				"PoolStringArray: all mod IDs"
			]
		},
		"__check_complementary" : {
			"description" : "Returns a dictionary of all complementary interactions between installed mods",
			"args" : [
				
			],
			"return" : [
				"Dictionary: dictionary containing all complementaries. Keys are mod IDs, and values are PoolStringArrays for all mods they add functionality when installed with."
			]
		},
		"__check_mod_complementary" : {
			"description" : "Gets complementary interactions for a specific mod",
			"args" : [
				"mod_id -> (String) the mod's ID"
			],
			"return" : [
				"PoolStringArray: All mods, with data depending on any that have complementary actions or not."
			]
		},
		"__check_dependancies" : {
			"description" : "Returns a dictionary of all mods with missing dependancies.",
			"args" : [
				
			],
			"return" : [
				"Dictionary: dict containing dependancy data."
			]
		},
		"__check_mod_dependancies" : {
			"description" : "Gets missing dependancies for a specific mod",
			"args" : [
				"mod_id -> (String) the mod's ID"
			],
			"return" : [
				"PoolStringArray: the mods that are required but not installed."
			]
		},
		"__check_conflicts" : {
			"description" : "Returns a dictionary of all mods that conflict with other installed mods.",
			"args" : [
				
			],
			"return" : [
				"Dictionary: Dict containing conflict data."
			]
		},
		"__check_mod_conflicts" : {
			"description" : "Gets a list of conflicting installed mods for a specific mod.",
			"args" : [
				"mod_id -> (String) the mod's ID"
			],
			"return" : [
				"PoolStringArray: the mods that are installed but marked as conflicting."
			]
		},
		"__have_mods_updated" : {
			"description" : "Returns a dictionary of mods that have updated",
			"args" : [
				
			],
			"return" : [
				"Dictionary: data for updated mods, containing 'name', 'version', 'path', and 'changelog'"
			]
		},
		"__get_mod_versions" : {
			"description" : "Gets information on mods, with name and version being matched to ID. This also checks for mods that have updated on first run.",
			"args" : [
				
			],
			"return" : [
				"Dictionary: mod information, with mod IDs being the keys and the data dictionaries being the values."
			]
		},
		"__parse_changelogs" : {
			"description" : "Parses a changelog file to a dictionary",
			"args" : [
				"file_path -> (String) the changelog file's path"
			],
			"return" : [
				"Dictionary: changelog data, formatted as version -> entry -> entry text"
			]
		},
		"__get_manifest_cache" : {
			"description" : "Provides the current manifest cache. Note that this is mutatable.",
			"args" : [
				
			],
			"return" : [
				"Dictionary: the manifest cache dictionary. Manifest filepaths are the keys, and the manifest dictionaries are the values"
			]
		},
		"__get_modmain_files" : {
			"description" : "Provides all modmain file paths loaded by the game",
			"args" : [
				
			],
			"return" : [
				"PoolStringArray: the modmain file paths"
			]
		},
		"__get_all_modlets" : {
			"description" : "Returns data for all modlets that have been detected.",
			"args" : [
				"only_show_installed (optional) -> (bool) Whether disabled modlets should be omitted from the output. Defaults to true",
				"recache (optional) -> (bool) Whether the modlet cache should be rebuilt. Defaults to false"
			],
			"return" : [
				"Dictionary: dict containing modlets."
			]
		},
		"__get_modlet_files" : {
			"description" : "Returns a list of manifest filepaths that are specifically modlets.",
			"args" : [
				
			],
			"return" : [
				"PoolStringArray: modlet filepaths"
			]
		},
		"__get_mod_files" : {
			"description" : "Returns all mod-specific files. This includes modmains, manifests, and valid icon files.",
			"args" : [
				
			],
			"return" : [
				"PoolStringArray: detected mod files"
			]
		},
		"__get_manifest_files" : {
			"description" : "Returns a list of all detected manifest files.",
			"args" : [
				
			],
			"return" : [
				"PoolStringArray: the detected manifest files"
			]
		},
		"__get_icon_files" : {
			"description" : "Returns a list of all detected icon files bound to a mod or modlet",
			"args" : [
				
			],
			"return" : [
				"PoolStringArray: the list of valid icons."
			]
		},
		"__get_disabled_modlets" : {
			"description" : "Returns data for all disabled modlets",
			"args" : [
				
			],
			"return" : [
				"Dictionary: disabled modlets, with the manifest filepaths as the keys, and the mod data as the dictionary."
			]
		},
		"__mod_exists" : {
			"description":"Checks if a mod exists based on mod ID, with optional version check parameters.",
			"args":[
				"check_data -> (Variant) the data used to check if the mod exists. See the following lines for acceptable inputs:",
				" -> (String) mod ID for the mod to check for. Performs no version checking, and will return purely if a mod with the ID exists.",
				" -> (Array) assumes it contains multiple entries to check. If any one of these entries exist, the entire check passes",
				" -> (Dictionary) must contain `mod_id` for the mod ID, and can have either minimum_version or min_version represent the minimum version, and either maximum_version or max_version represent the maximum version.",
				"   -> min/max version entries can either be an Array/PoolIntArray with 3 indeces for the major, minor, and bugfix versions, a Vector3 with the versions in each respective index, or a dictionary with `major`, `minor`, and `bugfix` keys containing each respective version.",
			],
			"return":[
				"bool for whether the mod exists based on the provided criteria"
			]
		},
		"__match_mod_file_path_to_id" : {
			"description" : "Gets a mod ID from a mod's filepath",
			"args" : [
				"file_path -> (String) the mod's ID"
			],
			"return" : [
				"String: the mod's ID, or a blank string if the mod filepath didn't match a registered mod"
			]
		},
	}

class Math:
	const description = "Methods intended to handle common mathematical operations"
	const methods = {
		"__rotate_point" : {
			"description":"Provides a Vector2 point after being rotated around (0,0)",
			"args":[
				"point -> (Vector2) point that is being rotated around (0,0)",
				"angle -> (float) angles to rotate by",
				"degrees (optional) -> (bool) for whether 'angle' should be treated as degree angles, and uses radians if not. Defaults to `true`"
			],
			"return":[
				"Vector2 for the rotated point"
			]
		},
		"__factorial" : {
			"description":"Calculates the factorial of the provided integer",
			"args":[
				"n -> (int) the number to be set to it's factorial"
			],
			"return":[
				"int for the output factorial"
			]
		},
		"__get_unique_pairs" : {
			"description":"Provides an array of PoolIntArrays of all pairs of numbers in a range from zero to the provided integer (not inclusive). E.g. 3 = [[0,1],[0,2],[1,2]]",
			"args":[
				"max_value -> (int) the range of the pairs, non-inclusive"
			],
			"return":[
				"Array of PoolIntArrays for each pair."
			]
		},
		"__mirror_vector" : {
			"description" : "Mirrors a vec2 against an angle",
			"args" : [
				"point -> (Vector2) The point to be mirrored",
				"reflection_angle (optional) -> (float) the angle at which the point is mirrored against. Defaults to 0.0",
				"use_degrees (optional) -> (bool) whether angles should be treated as degrees. Defaults to false",
				"angle_offset (optional) -> (Vector2) the offset for the reflection line. Defaults to Vector2( 0, 0 )",
				"scale (optional) -> (Vector2) the scale to treat the vector at. Defaults to Vector2( 1, 1 )"
			],
			"return" : [
				"Vector2: the mirrored point"
			]
		},
		"__mirror_vector_array" : {
			"description" : "Passes a PoolVectorArray through __mirror_vector",
			"args" : [
				"points -> (PoolVector2Array) the array to pass through",
				"reflection_angle (optional) -> (float) the angle at which the point is mirrored against. Defaults to 0.0",
				"use_degrees (optional) -> (bool) whether angles should be treated as degrees. Defaults to false",
				"angle_offset (optional) -> (Vector2) the offset for the reflection line. Defaults to Vector2( 0, 0 )",
				"scale (optional) -> (Vector2) the scale to treat the vector at. Defaults to Vector2( 1, 1 )"
			],
			"return" : [
				"PoolVector2Array: the mirrored points"
			]
		},
		"__rand_string" : {
			"description" : "Creates a string of truly random characters. NOTE: this may produce characters that are not printable ASCII or UTF-8",
			"args" : [
				"length (optional) -> (int) the number of characters to produce. Defaults to 16"
			],
			"return" : [
				"String: the output string"
			]
		},
		"__convert_arr_to_vec2arr" : {
			"description":"Converts an array containing integers and/or floats into a PoolVector2Array",
			"args":[
				"array -> (Array) for the data being converted into a PoolVector2Arr."
			],
			"return":[
				"PoolVector2Array for the output variables.",
				"NOTE: If the input array has an odd length, or contains any variables that are not of int/float type, the returning PoolVector2Array will be empty."
			]
		},
		"__imax" : {
			"description" : "Integer-safe equivalent to max()",
			"args" : [
				"a -> (int) value 1",
				"b -> (int) value 2"
			],
			"return" : [
				"int: the largest of the provided values"
			]
		},
		"__imin" : {
			"description" : "Integer-safe equivalent to min()",
			"args" : [
				"a -> (int) value 1",
				"b -> (int) value 2"
			],
			"return" : [
				"int: the smallest of the provided values"
			]
		},
		"__iclamp" : {
			"description" : "Integer-safe equivalent to clamp()",
			"args" : [
				"value -> (int) the value to clamp",
				"minimum -> (int) the minimum value",
				"maximum -> (int) the maximum value"
			],
			"return" : [
				"int: value clamped between minimum and maximum"
			]
		},
		"__idivide" : {
			"description" : "Integer-safe division that doesn't produce errors. This is slower than regular division for numbers, but will only use the complex operation for values above 2^53",
			"args" : [
				"num -> (int) the numerator",
				"denom -> (int) the denomenator"
			],
			"return" : [
				"int: the divided value with the remainder removed"
			]
		},
		"__is_float_integer_equivalent" : {
			"description" : "Checks if a floating-point value can be accurately mapped to an integer (below 2^53 or not)",
			"args" : [
				"num -> (float) the float to check"
			],
			"return" : [
				"bool: whether the value is small enough to be accurate."
			]
		},
		"__are_float_operands_integer_equivalent" : {
			"description" : "Two-operand equivalent of __is_float_integer_equivalent. Both must be below to mark as true",
			"args" : [
				"a -> (int) float a to check.",
				"b -> (int) float b to check."
			],
			"return" : [
				"bool: whether both values are below 2^53."
			]
		},
		"__make_semicircle" : {
			"description" : "Creates a semicircle with vectors. NOTE: This will break when at or above 360 degrees, prefer CircleShape2D as that is performant enough to not need to support full circles.",
			"args" : [
				"radius -> (float) the radius of the circle",
				"start -> (float) the starting angle for the semicircle",
				"end -> (float) the ending angle for the semicircle",
				"step -> (float) the angular distance between two points in the semicircle.",
				"degrees (optional) -> (bool) Whether the angules provided should be treated as degrees. Defaults to true",
				"anticlockwise (optional) -> (bool) whether the direction of the semicircle should head anticlockwise. Defaults to true",
				"include_center (optional) -> (bool) whether to include a point at the circle's center to prevent weird inside shapes. Defaults to true"
			],
			"return" : [
				"PoolVector2Array: the vector array for the semicircle"
			]
		},
		"__normalize_special_numbers" : {
			"description" : "Checks a number for special numbers (INF, INF_NEG, NAN) and normalizes it if so. NAN converts to 0.0, and INF is converted into the nearest floating point to the s64 min/max value",
			"args" : [
				"number -> (int/float) the value to check"
			],
			"return" : [
				"int/float: the provided value, or a normalized version for a special number."
			]
		},
	}

class NetIO:
	const description = "Handles some more advanced networking capabilities."
	const methods = {
		"__parse_url" : {
			"description" : "Handles an input URL and creates a dictionay that can be used for granular requests via HTTPClients",
			"args" : [
				"url -> (String) The URL to process"
			],
			"return" : [
				"Dictionary: contains the `host`, `port`, `path`, and `use_ssl` properties of the URL"
			]
		},
		"__resolve_url" : {
			"description" : "This normalizes a url dictionary for handling redirects",
			"args" : [
				"base -> (Dictionary) the base URL dictionary from __parse_url",
				"location -> (String) the sub-location to resolve to"
			],
			"return" : [
				"Dictionary: the fixed url dictionary."
			]
		},
		"__request_async" : {
			"description" : "Makes a request through HevLib's connection pool. This handles most parts directly, including multithreading requests.",
			"args" : [
				"url -> (String) The URL for the request",
				"headers (optional) -> (Dictionary) All headers for the request, formatted as `{<header> : <content>}`. Defaults to Dictionary()",
				"validate_ssl (optional) -> (bool) Whether to verify the SSL identity of the host. Defaults to true",
				"method (optional) -> (int) The request method, using the HTTPClient.Method enumeration. Defaults to HTTPClient.METHOD_GET",
				"body (optional) -> (PoolByteArray) Data to be sent to the host. This data will be unencrypted and sent as-is. Defaults to PoolByteArray()"
			],
			"return" : [
				"HevLibPointers._NetIO.Response: the response object"
			]
		},
		"__get_net_client" : {
			"description" : "Creates a NetClient object, similarly to what `__request_async` produces but hands total control to the programming. Unlike HTTPRequest nodes, this provides the option to keep the connection open with a host after a request.",
			"args" : [
				
			],
			"return" : [
				"HevLibPointers._NetIO.NetClient: the NetClient object"
			]
		},
	}

class NodeAccess:
	const description = ""
	const methods = {
		"__claim_child_ownership" : {
			"description" : "Marks all children of the given node as owned by it",
			"args" : [
				"node -> (Node) the node to set as parent"
			],
			"return" : [
				
			]
		},
		"__is_instanced_from_scene" : {
			"description" : "Checks if a node is instanced from somewhere",
			"args" : [
				"node -> (Node) the node to check"
			],
			"return" : [
				
			]
		},
		"__remove_scripts" : {
			"description" : "Removes all scripts from a node and its children",
			"args" : [
				"node -> (Node) the node to scan and remove scripts from."
			],
			"return" : [
				
			]
		},
		"__exit" : {
			"description" : "Handles a simple means of exiting the game.",
			"args" : [
				"restart (optional) -> (bool) whether the game should be restarted. Defaults to false",
				"exit_message (optional) -> (String) a message to log for the exit/restart. Defaults to ''",
				"exit_header (optional) -> (String) a header string to use for the message log. Defaults to ''",
				"delay (optional) -> (float) whether to delay exiting/restarting. Defaults to 0.0",
				"exit_url (optional) -> (String) a URL to open upon exit. Defaults to ''",
				"use_os_error_message (optional) -> (bool) whether to use the OS alert box right before exit/restart. Defaults to false"
			],
			"return" : [
				
			]
		},
		"__save_node_to_scene" : {
			"description" : "Saves a node to file. Note that the node must be owner of all children to save them.",
			"args" : [
				"node -> (Node) the node to save",
				"file_path -> (String) the filepath to save the PackedScene to"
			],
			"return" : [
				
			]
		},
	}

class RingInfo:
	const description = "Provides methods that can get information regarding the ring"
	const methods = {
		"__get_pixel_at" : {
			"description" : "Gets a calculated ring pixel at a given ring position.",
			"args" : [
				"pos -> (Vector2) the position to grab the data from."
			],
			"return" : [
				"Color: The calculated color data of the pixel."
			]
		},
		"__get_vein_pixel_at" : {
			"description" : "Gets the raw vein information at a ring position.",
			"args" : [
				"pos -> (Vector2) the position to grab the data from."
			],
			"return" : [
				"Color: The calculated vein color data of the pixel."
			]
		},
		"__get_vein_at" : {
			"description" : "Gets a mineral from a ring position.",
			"args" : [
				"pos -> (Vector2) the position to grab data from.",
				"only_vanilla (optional) -> (bool) whether only vanilla minerals can be found. NOTE: having this disabled only can read MineralDriver-sourced minerals. Defaults to false"
			],
			"return" : [
				"String: the mineral identifier"
			]
		},
	}

class RPC:
	const description = "Provides methods that can change the current RPC implementation."
	const methods = {
		"__set_icon" : {
			"description" : "Sets the main icon of the RPC instance",
			"args" : [
				"icon -> (String) the icon name to set.",
				"force_this_icon (optional) -> (bool) whether checks should be skipped and the provided icon should be set verbatim. Defaults to false"
			],
		},
		"__set_icon_text" : {
			"description" : "Sets the tooltip text of the main icon.",
			"args" : [
				"text -> (String) the tooltip to set. Can be a translation string."
			]
		},
		"__set_small_icon" : {
			"description" : "Sets the small icon in the corner of the RPC display to the DV logo.",
			"args" : [
				"icon -> (String) the string to use for the icon. Always defaults to 'icon' if not being forced.",
				"force_this_icon (optional) -> (bool) whether checks should be skipped and the icon string should be set verbatim. Defaults to false"
			]
		},
		"__set_small_icon_text" : {
			"description" : "Sets the tooltip text of the small icon",
			"args" : [
				"text -> (String) the tooltip to set. Can be a translation string."
			]
		},
		"__set_start_timer" : {
			"description" : "Sets the 'elapsed time' counter to be visible.",
			"args" : [
				"time (optional) -> (int) UNIX timestamp for the start point of the timer. Defaults to Time.get_unix_time()"
			]
		},
		"__set_end_timer" : {
			"description" : "Sets the 'remaining time' counter to be visible.",
			"args" : [
				"time (optional) -> (int) UNIX timestamp for the end point of the timer. Defaults to 0"
			]
		},
		"__set_details" : {
			"description" : "Sets the main details text for the RPC.",
			"args" : [
				"text -> (String) the text to set. Can be a translation string."
			]
		},
		"__set_state" : {
			"description" : "Sets the state subtext text for the RPC.",
			"args" : [
				"text -> (String) the text to set. Can be a translation string. NOTE: if this is the same as the details text, it will be cleared."
			]
		},
	}

class SafeMode:
	const description = "Provides methods that help keep mod loading safe."
	const methods = {
		"__check_file" : {
			"description" : "Checks a file to see if it conflicts with a Vanilla script or resource",
			"args" : [
				"file_path -> (String) the filepath to check",
				"zip_path -> (String) the zip path the file is sourced from",
				"crash (optional) -> (bool) whether a failure for this check should mark for exit. Defaults to true"
			],
			"return" : [
				
			]
		},
		"__lookup_vanilla_file_dependancies" : {
			"description" : "Fetches dependancies for a Vanilla file",
			"args" : [
				"dependancy -> (String) the file to check"
			],
			"return" : [
				"PoolStringArray: list of all files that are dependancies"
			]
		},
		"__lookup_file_dependancies" : {
			"description" : "Fetches dependancies for any given file",
			"args" : [
				"dependancy -> (String) the file to check"
			],
			"return" : [
				"PoolStringArray: list of all files that are dependancies"
			]
		},
	}

class Threading:
	const description = "Provides methods that simplify multithreaded operations."
	const methods = {
		"__request_multiple_threads" : {
			"description" : "Request a set of multiple operations and wait for them all to finish.",
			"args" : [
				"operations -> (Array) Array of dictionaries for operations. Each dict must have an 'object' (the object to run functions from), 'method' (the function to call), and 'args' (Array of arguments to supply to the function)",
				"log_info (optional) -> (bool) whether verbose logging should be enabled. Defaults to false",
				"expect_value (optional) -> (bool) whether the functions are not expected to return null. Used to detect when something has gone wrong, as Godot does not use debugging tools in threads. Defaults to false"
			],
			"return" : [
				"Array: an array of the outputs of the threads (which will include null for void operations)"
			]
		},
		"__request_single_thread" : {
			"description" : "Request a single operation and wait for it to finish.",
			"args" : [
				"operation -> (Dictionary) The dict must have an 'object' (the object to run functions from), 'method' (the function to call), and 'args' (Array of arguments to supply to the function)",
				"log_info (optional) -> (bool) whether verbose logging should be enabled. Defaults to false",
				"expect_value (optional) -> (bool) whether the functions are not expected to return null. Used to detect when something has gone wrong, as Godot does not use debugging tools in threads. Defaults to false"
			],
			"return" : [
				"Array: the output in an array (to normalize outputs with __request_multiple_threads). Index zero is the output"
			]
		},
		"__run_multiple_async_operations" : {
			"description" : "Sets several operations to run on threads and continue execution without it. Used if you need to execute thread-safe code as soon as possible. Useful for render or server facing code.",
			"args" : [
				"operations -> (Array) Array of dictionaries for operations. Each dict must have an 'object' (the object to run functions from), 'method' (the function to call), and 'args' (Array of arguments to supply to the function)",
				"log_info (optional) -> (bool) whether verbose logging should be enabled. Defaults to false"
			],
			"return" : [
				"int: Returns `ERR_UNCONFIGURED` if the thread queue has reached the max size in the config, and `OK` in every other instance."
			]
		},
		"__run_single_async_operation" : {
			"description" : "Set an operation to run on a thread and continue execution without it. Used if you need to execute thread-safe code as soon as possible. Useful for render or server facing code.",
			"args" : [
				"operation -> (Dictionary) The dict must have an 'object' (the object to run functions from), 'method' (the function to call), and 'args' (Array of arguments to supply to the function)",
				"log_info (optional) -> (bool) whether verbose logging should be enabled. Defaults to false"
			],
			"return" : [
				"int: Returns `ERR_UNCONFIGURED` if the thread queue has reached the max size in the config, and `OK` in every other instance."
			]
		},
	}

class TimeAccess:
	const description = "Provides methods that help with time processing"
	const methods = {
		"__compare_dates" : {
			"description" : "Checks two dates to see how they compare",
			"args" : [
				"date -> (String) the date to check.",
				"compare_to_this_date -> (String) the date to be compared to."
			],
			"return" : [
				"String: 'newer' if date is the newer date, 'older' if it is older, and 'equal' otherwise"
			]
		},
		"__get_time_in_seconds" : {
			"description" : "Roughly converts time into seconds. Months are always treated as 30 days, and years as 365 days.",
			"args" : [
				"datetime_dict -> (Dictionary) the datetime dict to read time from."
			],
			"return" : [
				"int: the seconds passed"
			]
		},
		"__get_dos_datetime" : {
			"description":"Converts a datetime dictionary into a dictionary containing DOS date and time values",
			"args":[
				"datetime (optional) -> (Dictionary) a date time dictionary. Defaults to Time.get_datetime_dict_from_system() for the current local timestamp."
			],
			"return":[
				"Dictionary: dict with a 'time' and 'date' key/value pair."
			]
		},
	}

class Translations:
	const description = "Provides helper functions to aide with translations"
	const methods = {
		"__updateTL" : {
			"description" : "Adds translations from a csv-formatted file.",
			"args" : [
				"path -> (String) the filepath to load translations from.",
				"delim (optional) -> (String) the delimiter used to separate translation lines. Defaults to '|'",
				"fullLogging (optional) -> (bool) whether logging should be performed. Defaults to true"
			],
			"return" : [
				
			]
		},
		"__updateTL_from_dictionary" : {
			"description" : "Adds translations from a translation dictionary.",
			"args" : [
				"dictionary -> (Dictionary) the translation dictionary. Formatted as locale -> translation identifier -> String/dict. Also accepts loading files through the 'file' locale",
				"fullLogging (optional) -> (bool) whether logging should be performed. Defaults to true"
			],
			"return" : [
				
			]
		},
		"__translation_file_to_dictionary" : {
			"description" : "Converts a csv-formatted translation file into a translation dictionary.",
			"args" : [
				"path -> (String) the filepath of the translation file.",
				"delimiter (optional) -> (String) the delimiter used to separate translation lines. Defaults to '|'",
				"fullLogging (optional) -> (bool) whether logging should be performed. Defaults to true"
			],
			"return" : [
				"Dictionary: the translation dictionary."
			]
		},
	}

class Zip:
	const description = "Adds methods that extend ZIP and PCK functionality that is missing from Godot 3.x"
	const methods = {
		"__load_pck" : {
			"description" : "Reads the content of a PCK file",
			"args" : [
				"file_path -> (String) the filepath of the PCK file",
				"only_filenames (optional) -> (bool) whether only filenames in the PCK should be fetched. Defaults to false"
			],
			"return" : [
				"Dictionary/PoolStringArray: Dictionary containing the PCK's content, or a PoolStringArray of files if 'only_filenames' is enabled."
			]
		},
		"__write_pck" : {
			"description" : "Wrapper for the PCKPacker class to write files directly from a dictionary.",
			"args" : [
				"file_path -> (String) the filepath to save the PCK to",
				"files -> (Dictionary) the file content to save in the PCK. Filepaths are keys, and the values are PoolByteArrays for the data."
			],
			"return" : [
				"int: Error code for whether the file saved correctly or not."
			]
		},
		"__get_zip_content" : {
			"description" : "Fetches the list of files from a zip file.",
			"args" : [
				"path -> (String) the filepath to the zip file"
			],
			"return" : [
				"PoolStringArray: the list of files relative to the zip root."
			]
		},
		"__fetch_file_from_zip" : {
			"description" : "Returns a desired set of files from a zip file",
			"args" : [
				"path -> (String) the filepath to the zip file",
				"desired_file_names -> (PoolStringArray) the list of desired filenames to fetch",
				"output_directory -> (String) the directory to output the files to"
			],
			"return" : [
				"PoolStringArray: the list of raw filenames that were stored in the output directory."
			]
		},
		"__get_miniz_object" : {
			"description" : "Provides a copy of the MINIZ zip library. Equivalent to calling MINIZ.new()",
			"args" : [

			],
			"return" : [
				"MINIZ: the miniz object"
			]
		},
		"__get_miniz_library" : {
			"description" : "Fetches a new copy of the NativeScript library MINIZ uses",
			"args" : [

			],
			"return" : [
				"Reference: the miniz library"
			]
		},
		"__extract_zip_to_dir" : {
			"description" : "Extracts a zip file into a directory.",
			"args" : [
				"zip_path -> (String) the filepath to the zip file",
				"dir_path -> (String) the output directory path"
			],
			"return" : [
				
			]
		},
		"__write_hlz" : {
			"description" : "Stores data into a HLZ-formatted PoolByteArray. This is non-persistent data that is intended to break and need to be rebuilt across different game versions, library versions, and devices. It is recommended to not store a value as null, as this is typiclly used as a notification that the archive is old and is now broken. THIS BY DESIGN SHOULD NOT BE USED FOR IMPORTANT DATA",
			"args" : [
				"data -> (Variant) the data to store.",
				"salt (optional) -> (PoolByteArray) An optional salt if data needs to be more static or break under other specific conditions. Defaults to PoolByteArray()"
			],
			"return" : [
				"PoolByteArray: the compiled data for the HLZ format."
			]
		},
		"__read_hlz" : {
			"description" : "Reads HLZ data and returns it. NOTE: failing to read this will output null.",
			"args" : [
				"data -> (PoolByteArray) the compiled HLZ data",
				"permit_objects (optional) -> (bool) whether full objects can be extracted from HLZ. Defaults to false",
				"salt (optional) -> (PoolByteArray) An optional salt if data needs to be more static or break under other specific conditions. Defaults to PoolByteArray()",
			],
			"return" : [
				"Variant: the output data."
			]
		},
		"__recompile_mod_zip" : {
			"description" : "Recompiles a mod zip with scripts and drivers compiled to their binary formats.",
			"args" : [
				"zip_path -> (String) the filepath of the zip file"
			],
			"return" : [
				"bool: if the zip could be written"
			]
		},
		"__recompile_mod_zip_async" : {
			"description" : "An asynchronous version of __recompile_mod_zip",
			"args" : [
				"zip_path -> (String) the filepath of the zip file"
			],
			"return" : [
				"GDScriptFunctionState: this function yields, so expect this value."
			]
		},
	}
