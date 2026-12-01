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

extends PanelContainer

var link_button : PackedScene = load("res://HevLib/ui/mod_menu/urls/URL_BUTTON.tscn")

var MOD_INFO : Dictionary = Dictionary()

var pointers : HevLibPointers = ModLoader._savedObjects[0]

export (NodePath) var link_list_path
onready var link_list : GridContainer = get_node_or_null(link_list_path)

func update():
	for object in link_list.get_children():
		Tool.remove(object)
	var manifestData : Dictionary = MOD_INFO["manifest"]["manifest_data"]
	if manifestData:
		var links : Dictionary = manifestData["links"]
		for link in links.keys():
			var link_data : Dictionary = links[link]
			var URL : String = link_data.get("URL","")
			if URL and pointers.DataFormat.__is_valid_url(URL):
				var node : HBoxContainer = link_button.instance()
				node.url = URL
				node.name = link
				node.icon_path = match_builtin_icon(link,link_data.get("ICON","res://HevLib/ui/themes/icons/alias.stex"))
				node.tooltip = match_builtin_tooltip(link,link_data.get("TOOLTIP",""))
				node.text = link
				link_list.add_child(node)

func match_builtin_icon(link_name : String, icon : String = "res://HevLib/ui/themes/icons/alias.stex") -> String:
	match link_name:
		"HEVLIB_GITHUB":
			return "res://HevLib/ui/themes/icons/github.stex"
		"HEVLIB_DISCORD":
			return "res://HevLib/ui/themes/icons/discord.stex"
		"HEVLIB_NEXUS":
			return "res://HevLib/ui/themes/icons/nexus.stex"
		"HEVLIB_DONATIONS":
			return "res://HevLib/ui/themes/icons/donations.stex"
		"HEVLIB_WIKI":
			return "res://HevLib/ui/themes/icons/wiki.stex"
		"HEVLIB_BUGREPORTS":
			return "res://HevLib/ui/themes/icons/bug.stex"
	return icon

func match_builtin_tooltip(link_name : String, tooltip : String) -> String:
	match link_name:
		"HEVLIB_GITHUB":
			return "HEVLIB_GITHUB_TOOLTIP"
		"HEVLIB_DISCORD":
			return "HEVLIB_DISCORD_TOOLTIP"
		"HEVLIB_NEXUS":
			return "HEVLIB_NEXUS_TOOLTIP"
		"HEVLIB_DONATIONS":
			return "HEVLIB_DONATIONS_TOOLTIP"
		"HEVLIB_WIKI":
			return "HEVLIB_WIKI_TOOLTIP"
		"HEVLIB_BUGREPORTS":
			return "HEVLIB_BUGREPORTS_TOOLTIP"
	return tooltip
