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

# Constructs a full script shadowing intermediary from a script path
# This is intended for cases where the interaction between two objects needs to be modified
# but cannot be done through traditional means
# 
# This script MUST be rand through the editor, as it has undefined behaviour in release builds.

func __make_shadow_of_script(script_path : String) -> String:
	if not builtin_classes:
		builtin_classes = ClassDB.get_class_list() + PoolStringArray(pointers.type_index.keys())
		for i in builtin_classes.size():
			var cn : String = builtin_classes[i]
			if cn.begins_with("_"):
				builtin_classes[i] = cn.trim_prefix("_")
	
	var is_tool : bool = false
	
	var extension_type : int = 0
	var extension_class : String = ""
	var functions : Dictionary = Dictionary()
	var variables : Dictionary = Dictionary()
	var enumerations : PoolStringArray = PoolStringArray()
	var signals : Dictionary = Dictionary()
	var constants : PoolStringArray = PoolStringArray()
	var classes : Array = Array()
	
	var has_extended : bool = false
	
	while extension_type != 1:
		has_extended = false
		if not (file.file_exists(script_path) or ResourceLoader.exists(script_path)):
			return ""
		file.open(script_path,File.READ)
		var source_code : String = file.get_as_text()
		file.close()
		pointers.__source_to_tokens(source_code)
		type_store.clear()
		args_store.clear()
		line_store.clear()
		type_store.append_array(pointers.type_store)
		args_store.append_array(pointers.args_store)
		line_store.append_array(pointers.line_store)
		extension_type = 1
		extension_class = "Object"
		var current_indent : int = 0
		var idx : int = 0
		var token_count : int = type_store.size()
		while idx < token_count:
			var token : int = type_store[idx]
			if token == TK_NEWLINE:
				current_indent = args_store[idx]
			if current_indent > 0:
				idx += 1
				continue
			var arg = args_store[idx]
			match token:
				TK_PR_EXTENDS:
					idx += 1
					if not has_extended:
						extension_type = type_store[idx]
						extension_class = args_store[idx]
						if extension_type == TK_CONSTANT:
							script_path = extension_class
						has_extended = true
				TK_PR_CLASS_NAME:
					idx += 1
				TK_PR_FUNCTION:
					idx += 1
					var v : Array = get_function_data(idx)
					idx = v[1]
					var func_data : Dictionary = v[0]
					functions[func_data.name] = func_data
				TK_PR_VAR:
					var v : Array = get_var_data(idx)
					idx = v[1]
					var data : Dictionary = v[0]
					variables[data["name"]] = data["type_cast"]
				TK_PR_CONST:
					idx += 1
					var const_str : String = "const " + args_store[idx]
					idx += 1
					if type_store[idx] == TK_COLON:
						idx += 1
						var c : Array = get_property_type_cast(idx)
						const_str += ":" + c[0]
						idx = c[1]
					var r : Array = get_expression(idx)
					idx = r[1]
					const_str += r[0]
					constants.append(const_str)
				TK_PR_SIGNAL:
					idx += 1
					var sig_string : String = args_store[idx]
					var signal_args : PoolStringArray = PoolStringArray()
					idx += 1
					var has_parenthesis : bool = false
					while true:
						match type_store[idx]:
							TK_PARENTHESIS_CLOSE:
								break
							TK_IDENTIFIER:
								signal_args.append(args_store[idx])
								idx += 1
							TK_COMMA:
								idx += 1
							TK_PARENTHESIS_OPEN:
								has_parenthesis = true
								idx += 1
							TK_NEWLINE,TK_SEMICOLON:
								if has_parenthesis:
									idx += 1
								else:
									break
							TK_SEMICOLON:
								pass
							var tok:
								var tx = token_lookup[tok]
								breakpoint
					signals[sig_string] = signal_args
				TK_PR_ENUM:
					idx += 1
					var enum_str : String = "enum "
					if type_store[idx] == TK_IDENTIFIER:
						enum_str += args_store[idx]
						idx += 1
					var r : Array = get_expression(idx)
					idx = r[1]
					enum_str += r[0]
					enumerations.append(enum_str)
				TK_PR_CLASS:
					idx += 1
					classes.append(args_store[idx])
			idx += 1
	var compile : String = ""
	if is_tool:
		compile = "tool\n"
	compile += "extends %s\n\n" % extension_class
	
	var passthrough_object_name : String = "__objref_%d__" % randi()
	
	compile += "var %s\n" % passthrough_object_name
	compile += ("""
func _init(obj_to_ref):
	%s = obj_to_ref

""") % [passthrough_object_name]
	var setGet_template : String = ("""
var {var_name}{class_cast} setget __set__{var_name}__,__get__{var_name}__
func __set__{var_name}__(how):
	%s.{var_name} = how
func __get__{var_name}__():
	return %s.{var_name}

""") % [passthrough_object_name,passthrough_object_name]
	var class_template : String = ("""
var {var_name}=null setget,__get__{var_name}__
func __get__{var_name}__():
	return %s.{var_name}

""") % passthrough_object_name
	
	var signal_emitters : String = ""
	
	for i in signals.keys():
		var data : PoolStringArray = signals[i]
		compile += "\t%s.connect(\"%s\",self,\"%s\")\n" % [passthrough_object_name,i,"__emit_%s_signal__"%i]
		var combined : String = ",".join(data)
		var cr : String = ""
		if combined:
			cr = "," + combined
		signal_emitters += "\nsignal %s(%s)\nfunc __emit_%s_signal__(%s):\n\temit_signal(\"%s\"%s)\n" % [i,combined,i,combined,i,cr]

	compile += signal_emitters
	for i in constants:
		compile += i + "\n"
	
	var builtin_identifiers : PoolStringArray = PoolStringArray(pointers.static_tokens.values())
	
	for i in enumerations:
		compile += i + "\n"
	functions.erase("_init")
	for i in functions.keys():
		var content : Dictionary = functions[i]
		var args_default : String = ""
		var cast : String = ""
		var fCast : String = content["type"]
		if fCast:
			if fCast.split(".").size() < 2 and fCast in builtin_classes:
				cast = " -> " + fCast
		var args : String = ""
		for r in content["args"]:
			var aName : String = r[0]
			if aName in builtin_identifiers:
				aName += "_id_name"
			var aCast : String = r[1]
			if aCast:
				if aCast.split(".").size() < 2:
					aCast = ":" + aCast
				else:
					aCast = ""
			var aDefault : String = r[2]
			if aDefault:
				aDefault = "=" + aDefault
			if args_default:
				args_default += "," + aName + aCast + aDefault
				args += "," + aName
			else:
				args_default = aName + aCast + aDefault
				args = aName
		
		compile += ("""
func %s(%s)%s:
	
	return %s.%s(%s)
""") % [i,args_default,cast,passthrough_object_name,i,args]
	
	
	for i in variables.keys():
		var cast : String = variables[i]
		if cast:
			cast = ":" + cast
		compile += setGet_template.format({"var_name":i,"class_cast":cast})
	
	for i in classes:
		compile += class_template.format({"var_name":i})
	
	return compile







enum{
	TK_EMPTY,TK_IDENTIFIER,TK_CONSTANT,TK_SELF,TK_BUILT_IN_TYPE,TK_BUILT_IN_FUNC,TK_OP_IN,TK_OP_EQUAL,
	TK_OP_NOT_EQUAL,TK_OP_LESS,TK_OP_LESS_EQUAL,TK_OP_GREATER,TK_OP_GREATER_EQUAL,TK_OP_AND,TK_OP_OR,
	TK_OP_NOT,TK_OP_ADD,TK_OP_SUB,TK_OP_MUL,TK_OP_DIV,TK_OP_MOD,TK_OP_SHIFT_LEFT,TK_OP_SHIFT_RIGHT,TK_OP_ASSIGN,
	TK_OP_ASSIGN_ADD,TK_OP_ASSIGN_SUB,TK_OP_ASSIGN_MUL,TK_OP_ASSIGN_DIV,TK_OP_ASSIGN_MOD,TK_OP_ASSIGN_SHIFT_LEFT,
	TK_OP_ASSIGN_SHIFT_RIGHT,TK_OP_ASSIGN_BIT_AND,TK_OP_ASSIGN_BIT_OR,TK_OP_ASSIGN_BIT_XOR,TK_OP_BIT_AND,
	TK_OP_BIT_OR,TK_OP_BIT_XOR,TK_OP_BIT_INVERT,TK_CF_IF,TK_CF_ELIF,TK_CF_ELSE,TK_CF_FOR,TK_CF_WHILE,TK_CF_BREAK,
	TK_CF_CONTINUE,TK_CF_PASS,TK_CF_RETURN,TK_CF_MATCH,TK_PR_FUNCTION,TK_PR_CLASS,TK_PR_CLASS_NAME,TK_PR_EXTENDS,
	TK_PR_IS,TK_PR_ONREADY,TK_PR_TOOL,TK_PR_STATIC,TK_PR_EXPORT,TK_PR_SETGET,TK_PR_CONST,TK_PR_VAR,TK_PR_AS,
	TK_PR_VOID,TK_PR_ENUM,TK_PR_PRELOAD,TK_PR_ASSERT,TK_PR_YIELD,TK_PR_SIGNAL,TK_PR_BREAKPOINT,TK_PR_REMOTE,
	TK_PR_SYNC,TK_PR_MASTER,TK_PR_SLAVE,TK_PR_PUPPET,TK_PR_REMOTESYNC,TK_PR_MASTERSYNC,TK_PR_PUPPETSYNC,
	TK_BRACKET_OPEN,TK_BRACKET_CLOSE,TK_CURLY_BRACKET_OPEN,TK_CURLY_BRACKET_CLOSE,TK_PARENTHESIS_OPEN,
	TK_PARENTHESIS_CLOSE,TK_COMMA,TK_SEMICOLON,TK_PERIOD,TK_QUESTION_MARK,TK_COLON,TK_DOLLAR,TK_FORWARD_ARROW,
	TK_NEWLINE,TK_CONST_PI,TK_CONST_TAU,TK_WILDCARD,TK_CONST_INF,TK_CONST_NAN,TK_ERROR,TK_EOF,TK_CURSOR,}

const token_lookup = {
	TK_EMPTY:"TK_EMPTY",
	TK_IDENTIFIER:"TK_IDENTIFIER",
	TK_CONSTANT:"TK_CONSTANT",
	TK_SELF:"TK_SELF",
	TK_BUILT_IN_TYPE:"TK_BUILT_IN_TYPE",
	TK_BUILT_IN_FUNC:"TK_BUILT_IN_FUNC",
	TK_OP_IN:"TK_OP_IN",
	TK_OP_EQUAL:"TK_OP_EQUAL",
	TK_OP_NOT_EQUAL:"TK_OP_NOT_EQUAL",
	TK_OP_LESS:"TK_OP_LESS",
	TK_OP_LESS_EQUAL:"TK_OP_LESS_EQUAL",
	TK_OP_GREATER:"TK_OP_GREATER",
	TK_OP_GREATER_EQUAL:"TK_OP_GREATER_EQUAL",
	TK_OP_AND:"TK_OP_AND",
	TK_OP_OR:"TK_OP_OR",
	TK_OP_NOT:"TK_OP_NOT",
	TK_OP_ADD:"TK_OP_ADD",
	TK_OP_SUB:"TK_OP_SUB",
	TK_OP_MUL:"TK_OP_MUL",
	TK_OP_DIV:"TK_OP_DIV",
	TK_OP_MOD:"TK_OP_MOD",
	TK_OP_SHIFT_LEFT:"TK_OP_SHIFT_LEFT",
	TK_OP_SHIFT_RIGHT:"TK_OP_SHIFT_RIGHT",
	TK_OP_ASSIGN:"TK_OP_ASSIGN",
	TK_OP_ASSIGN_ADD:"TK_OP_ASSIGN_ADD",
	TK_OP_ASSIGN_SUB:"TK_OP_ASSIGN_SUB",
	TK_OP_ASSIGN_MUL:"TK_OP_ASSIGN_MUL",
	TK_OP_ASSIGN_DIV:"TK_OP_ASSIGN_DIV",
	TK_OP_ASSIGN_MOD:"TK_OP_ASSIGN_MOD",
	TK_OP_ASSIGN_SHIFT_LEFT:"TK_OP_ASSIGN_SHIFT_LEFT",
	TK_OP_ASSIGN_SHIFT_RIGHT:"TK_OP_ASSIGN_SHIFT_RIGHT",
	TK_OP_ASSIGN_BIT_AND:"TK_OP_ASSIGN_BIT_AND",
	TK_OP_ASSIGN_BIT_OR:"TK_OP_ASSIGN_BIT_OR",
	TK_OP_ASSIGN_BIT_XOR:"TK_OP_ASSIGN_BIT_XOR",
	TK_OP_BIT_AND:"TK_OP_BIT_AND",
	TK_OP_BIT_OR:"TK_OP_BIT_OR",
	TK_OP_BIT_XOR:"TK_OP_BIT_XOR",
	TK_OP_BIT_INVERT:"TK_OP_BIT_INVERT",
	TK_CF_IF:"TK_CF_IF",
	TK_CF_ELIF:"TK_CF_ELIF",
	TK_CF_ELSE:"TK_CF_ELSE",
	TK_CF_FOR:"TK_CF_FOR",
	TK_CF_WHILE:"TK_CF_WHILE",
	TK_CF_BREAK:"TK_CF_BREAK",
	TK_CF_CONTINUE:"TK_CF_CONTINUE",
	TK_CF_PASS:"TK_CF_PASS",
	TK_CF_RETURN:"TK_CF_RETURN",
	TK_CF_MATCH:"TK_CF_MATCH",
	TK_PR_FUNCTION:"TK_PR_FUNCTION",
	TK_PR_CLASS:"TK_PR_CLASS",
	TK_PR_CLASS_NAME:"TK_PR_CLASS_NAME",
	TK_PR_EXTENDS:"TK_PR_EXTENDS",
	TK_PR_IS:"TK_PR_IS",
	TK_PR_ONREADY:"TK_PR_ONREADY",
	TK_PR_TOOL:"TK_PR_TOOL",
	TK_PR_STATIC:"TK_PR_STATIC",
	TK_PR_EXPORT:"TK_PR_EXPORT",
	TK_PR_SETGET:"TK_PR_SETGET",
	TK_PR_CONST:"TK_PR_CONST",
	TK_PR_VAR:"TK_PR_VAR",
	TK_PR_AS:"TK_PR_AS",
	TK_PR_VOID:"TK_PR_VOID",
	TK_PR_ENUM:"TK_PR_ENUM",
	TK_PR_PRELOAD:"TK_PR_PRELOAD",
	TK_PR_ASSERT:"TK_PR_ASSERT",
	TK_PR_YIELD:"TK_PR_YIELD",
	TK_PR_SIGNAL:"TK_PR_SIGNAL",
	TK_PR_BREAKPOINT:"TK_PR_BREAKPOINT",
	TK_PR_REMOTE:"TK_PR_REMOTE",
	TK_PR_SYNC:"TK_PR_SYNC",
	TK_PR_MASTER:"TK_PR_MASTER",
	TK_PR_SLAVE:"TK_PR_SLAVE",
	TK_PR_PUPPET:"TK_PR_PUPPET",
	TK_PR_REMOTESYNC:"TK_PR_REMOTESYNC",
	TK_PR_MASTERSYNC:"TK_PR_MASTERSYNC",
	TK_PR_PUPPETSYNC:"TK_PR_PUPPETSYNC",
	TK_BRACKET_OPEN:"TK_BRACKET_OPEN",
	TK_BRACKET_CLOSE:"TK_BRACKET_CLOSE",
	TK_CURLY_BRACKET_OPEN:"TK_CURLY_BRACKET_OPEN",
	TK_CURLY_BRACKET_CLOSE:"TK_CURLY_BRACKET_CLOSE",
	TK_PARENTHESIS_OPEN:"TK_PARENTHESIS_OPEN",
	TK_PARENTHESIS_CLOSE:"TK_PARENTHESIS_CLOSE",
	TK_COMMA:"TK_COMMA",
	TK_SEMICOLON:"TK_SEMICOLON",
	TK_PERIOD:"TK_PERIOD",
	TK_QUESTION_MARK:"TK_QUESTION_MARK",
	TK_COLON:"TK_COLON",
	TK_DOLLAR:"TK_DOLLAR",
	TK_FORWARD_ARROW:"TK_FORWARD_ARROW",
	TK_NEWLINE:"TK_NEWLINE",
	TK_CONST_PI:"TK_CONST_PI",
	TK_CONST_TAU:"TK_CONST_TAU",
	TK_WILDCARD:"TK_WILDCARD",
	TK_CONST_INF:"TK_CONST_INF",
	TK_CONST_NAN:"TK_CONST_NAN",
	TK_ERROR:"TK_ERROR",
	TK_EOF:"TK_EOF",
	TK_CURSOR:"TK_CURSOR",
}

var type_store : PoolIntArray = PoolIntArray()
var args_store : Array = Array()
var line_store : PoolIntArray = PoolIntArray()

var pointers : Reference = load("res://HevLib/scripts/tokenizer/tokenizer.gd").new()
var builtin_classes : PoolStringArray = PoolStringArray()
var file : File = File.new()

const casting_escapes = PoolIntArray([TK_OP_ASSIGN,TK_NEWLINE,TK_SEMICOLON,TK_COMMA,TK_PARENTHESIS_CLOSE])
const expression_ends = PoolIntArray([TK_NEWLINE,TK_SEMICOLON,TK_COMMA])

func get_function_data(idx : int):
	var func_data : Dictionary = {"name":args_store[idx],"args":Array(),"type":""}
	idx += 2
	var op : Array = ["","",""]
	while true:
		match type_store[idx]:
			TK_IDENTIFIER:
				op[0] = args_store[idx]
				idx += 1
			TK_CONSTANT:
				var cs = args_store[idx]
				if cs is String:
					op[2] = var2str(cs).replace("\a","\\a").replace("\b","\\b").replace("\f","\\f").replace("\n","\\n").replace("\r","\\r").replace("\t","\\t").replace("\v","\\v")
				else:
					op[2] = var2str(cs)
				idx += 1
			TK_COLON:
				idx += 1
				var c : Array = get_property_type_cast(idx)
				idx = c[1]
				op[1] = c[0]
			TK_PARENTHESIS_CLOSE:
				idx += 1
				func_data["args"].append(op)
				op = ["","",""]
				break
			TK_COMMA:
				idx += 1
				func_data["args"].append(op)
				op = ["","",""]
			TK_OP_ASSIGN:
				idx += 1
				var v : Array = get_expression(idx)
				idx = v[1]
				op[2] = v[0]
			TK_NEWLINE:
				idx += 1
			var tok:
				var tx : String = token_lookup[tok]
				breakpoint
	
	return [func_data, idx]

func get_var_data(idx : int):
	idx += 1
	var operands : Dictionary = {"name":args_store[idx],"type_cast":"","expression":""}
	idx += 1
	if type_store[idx] == TK_COLON:
		idx += 1
		var r : Array = get_property_type_cast(idx)
		operands["type_cast"] = r[0]
		idx = r[1]
		if type_store[idx] == TK_OP_ASSIGN:
			var expr : Array = get_expression(idx + 1)
			idx = expr[1]
			operands["expression"] = expr[0]
	elif type_store[idx] == TK_OP_ASSIGN:
		var expr : Array = get_expression(idx + 1)
		idx = expr[1]
		operands["expression"] = expr[0]
	return [operands, idx]

const depth_increase = PoolIntArray([TK_CURLY_BRACKET_OPEN,TK_BRACKET_OPEN,TK_PARENTHESIS_OPEN])
const depth_decrease = PoolIntArray([TK_CURLY_BRACKET_CLOSE,TK_BRACKET_CLOSE,TK_PARENTHESIS_CLOSE])

func get_expression(idx : int) -> Array:
	var out : String = ""
	var depth : int = 0
	while depth > 0 or (depth == 0 and not type_store[idx] in expression_ends):
		var tok : int = type_store[idx]
		var tok_str : String = token_lookup[tok]
		if tok in depth_increase:
			depth += 1
		elif tok in depth_decrease:
			depth -= 1
		if depth < 0:
			idx -= 1
			break
		if pointers.__is_static_token(tok):
			if out and pointers.word_is_tex(ord(out[-1])):
				out += " "
			var nex : String = pointers.__get_static_token(tok)
			out += nex
			if pointers.word_is_tex(ord(nex[-1])):
				out += " "
		else:
			match tok:
				TK_IDENTIFIER:
					out += args_store[idx]
				TK_CONSTANT:
					var cs = args_store[idx]
					if cs is String:
						out += var2str(cs).replace("\a","\\a").replace("\b","\\b").replace("\f","\\f").replace("\n","\\n").replace("\r","\\r").replace("\t","\\t").replace("\v","\\v")
					else:
						out += var2str(cs)
				TK_BUILT_IN_TYPE:
					out += pointers.type_index.keys()[pointers.type_index.values().find(args_store[idx])]
				TK_BUILT_IN_FUNC:
					out += pointers.func_index.keys()[pointers.func_index.values().find(args_store[idx])]
				_:
					breakpoint
		if tok == TK_NEWLINE:
			out += "\t".repeat(args_store[idx])
		idx += 1


	return [out, idx]

func get_property_type_cast(idx : int) -> Array:
	var cast : String = ""
	while not type_store[idx] in casting_escapes:
		match type_store[idx]:
			TK_IDENTIFIER:
				var id : String = args_store[idx]
				if cast.empty():
					if id and not id.split(".")[0] in builtin_classes:
						id = "Object"
				cast += id
			TK_BUILT_IN_TYPE:
				cast += pointers.type_index.keys()[pointers.type_index.values().find(args_store[idx])]
			_:
				var tx : String = token_lookup[type_store[idx]]
				breakpoint
		idx += 1
	return [cast,idx]

