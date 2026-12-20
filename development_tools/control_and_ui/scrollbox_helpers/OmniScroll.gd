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

extends ScrollContainer

# Helper script that extends off of Vanilla's res://enceladus/ScrollWithAnalog.gd script with omni-directional
# support for both arrow keys and gamepad axes

# Toggles for horizontal & vertical controls
export (bool) var use_horizontal = true
export (bool) var use_vertical = true

# Input control types
export (bool) var scrollWithGamepad = true								# Use gamepad joysticks for input
export (bool) var scrollWithKeyboard = false							# Use arrow keys for input

# Horizontal control variables
export (float) var minHorizontalSpeed = 0.1								# Minimum speed for h-scrolling to happen
export (float) var horizontalScrollSpeed = 800.0						# Max speed for a single input
export (float) var horizontalSmoothScrollSpeed = 5.0					# Modifier for smooth scrolling behaviour
export (bool) var growHorizontalBottom = false							# Whether the scrolling should move to the horizontal end (right) of the scrolling area when the list size changes
export (bool) var absoluteHorizontalBottom = false						# Horizontal end should be absolute (far end) rather than relative to the default end

# H-scroll values
onready var horizontalScrollFloat : float = float(scroll_horizontal) # initial scroll value
var hspeed : float = 0.0 # current horizontal speed
onready var hscrollbar : HScrollBar = get_h_scrollbar() # horizontal scrollbar
onready var hscrollMax : float = hscrollbar.max_value # initial horizontal scrollbar max

# Vertical control variables
export (float) var minVerticalSpeed = 0.1								# Minimum speed for v-scrolling to happen
export (float) var verticalScrollSpeed = 800.0							# Max speed for a single input
export (float) var verticalSmoothScrollSpeed = 5.0						# Modifier for smooth scrolling behaviour
export (bool) var growVerticalBottom = false							# Whether the scrolling should move to the vertical end (bottom) of the scrolling area when the list size changes
export (bool) var absoluteVerticalBottom = false						# Vertical end should be absolute (far end) rather than relative to the default end

# V-scroll values
onready var verticalScrollFloat : float = float(scroll_vertical) # initial scroll value
var vspeed : float = 0.0 # current vertical speed
onready var vscrollbar : VScrollBar = get_v_scrollbar() # vertical scrollbar
onready var vscrollMax : float = vscrollbar.max_value # initial vertical scrollbar max

# Restrictions to use specific gamepad sticks for scrolling
export (bool) var left_stick_scroll_enabled = true
export (bool) var right_stick_scroll_enabled = true

# helper variables
var supressScroll : bool = false
var smoothScrollToHorizontal = null
var smoothScrollToVertical = null

# handler for scrolling to the end of the scroll container
func skipToEnd():
	# Horizontal handler
	if use_horizontal and growHorizontalBottom:
		if absoluteHorizontalBottom:
			if hscrollbar.max_value != hscrollMax:
				scroll_horizontal = hscrollbar.max_value
				hscrollMax = hscrollbar.max_value
		else:
			var d : float = hscrollbar.max_value - hscrollMax
			if d > 0:
				scroll_horizontal += d
			hscrollMax = hscrollbar.max_value
	# Vertical handler
	if use_vertical and growVerticalBottom:
		if absoluteVerticalBottom:
			if vscrollbar.max_value != vscrollMax:
				scroll_vertical = vscrollbar.max_value
				vscrollMax = vscrollbar.max_value
		else:
			var d : float = vscrollbar.max_value - vscrollMax
			if d > 0:
				scroll_vertical += d
			vscrollMax = vscrollbar.max_value

# Pauses process until onready has finished
var not_setup : bool = true

func _ready():
	# initialize
	var connected = is_connected("scroll_started", self, "scrollStarted")
	if not connected:
		connect("scroll_started", self, "scrollStarted")
	scroll_horizontal_enabled = use_horizontal
	scroll_vertical_enabled = use_vertical
	
	if use_horizontal:
		horizontalScrollFloat = float(scroll_horizontal)
		hscrollbar = get_h_scrollbar()
		hscrollMax = hscrollbar.max_value
		if not hscrollbar.is_connected("changed", self, "skipToEnd"):
			hscrollbar.connect("changed", self, "skipToEnd")
	if use_vertical:
		verticalScrollFloat = float(scroll_vertical)
		vscrollbar = get_v_scrollbar()
		vscrollMax = vscrollbar.max_value
		if not vscrollbar.is_connected("changed", self, "skipToEnd"):
			vscrollbar.connect("changed", self, "skipToEnd")
	
	not_setup = false
	
	# Automatic scroll to children with the `newChild` signal
	# This is used by the dialogue system
	for i in get_children():
		if i is Container:
			if i.has_signal("newChild"):
				i.connect("newChild", self, "scrollTo")
				break

# Process actual scrolling
func _process(delta : float):
	delta /= Engine.time_scale
	if not_setup:
		return
	# Horizontal
	if use_horizontal:
		if abs(float(scroll_horizontal) - horizontalScrollFloat) > 2:
			horizontalScrollFloat = float(scroll_horizontal)
			set_process(false)
			smoothScrollToHorizontal = null
		else:
			horizontalScrollFloat += hspeed * delta * horizontalScrollSpeed
			if smoothScrollToHorizontal != null:
				horizontalScrollFloat = lerp(horizontalScrollFloat, smoothScrollToHorizontal, clamp(delta * horizontalSmoothScrollSpeed, 0, 1))
				if abs(horizontalScrollFloat - smoothScrollToHorizontal) < 1:
					set_process(false)
					smoothScrollToHorizontal = null
			else:
				if hspeed == 0:
					set_process(false)
			scroll_horizontal = int(horizontalScrollFloat)
	# Vertical
	if use_vertical:
		if abs(float(scroll_vertical) - verticalScrollFloat) > 2:
			verticalScrollFloat = float(scroll_vertical)
			set_process(false)
			smoothScrollToVertical = null
		else:
			verticalScrollFloat += vspeed * delta * verticalScrollSpeed
			if smoothScrollToVertical != null:
				verticalScrollFloat = lerp(verticalScrollFloat, smoothScrollToVertical, clamp(delta * verticalSmoothScrollSpeed, 0, 1))
				if abs(verticalScrollFloat - smoothScrollToVertical) < 1:
					set_process(false)
					smoothScrollToVertical = null
			else:
				if vspeed == 0:
					set_process(false)
			scroll_vertical = int(verticalScrollFloat)

# Process input to control scrolling
func _input(event : InputEvent):
	# Vertical
	if use_vertical:
		if scrollWithGamepad:
			if Settings.controlScheme == Settings.control.gamepad or Settings.controlScheme == Settings.control.auto:
				var down : float = 0.0
				if left_stick_scroll_enabled:
					down += Input.get_action_strength("ui_scroll_down", true) 
				if right_stick_scroll_enabled:
					down += Input.get_action_strength("ui_scroll_down2", true)
				var up : float = 0.0
				if left_stick_scroll_enabled:
					up += Input.get_action_strength("ui_scroll_up", true) 
				if right_stick_scroll_enabled:
					up += Input.get_action_strength("ui_scroll_up2", true)
				vspeed = down - up
				if abs(vspeed) > minHorizontalSpeed and is_visible_in_tree():
					set_process(true)
					smoothScrollToVertical = null
		if scrollWithKeyboard:
			if Settings.controlScheme == Settings.control.keyMouse or Settings.controlScheme == Settings.control.auto:
				var down : float = Input.get_action_strength("ui_down", true)
				var up : float = Input.get_action_strength("ui_up", true)
				vspeed = down - up
				if abs(vspeed) > minHorizontalSpeed and is_visible_in_tree():
					set_process(true)
					smoothScrollToVertical = null
	# Horizontal
	if use_horizontal:
		if scrollWithGamepad:
			if Settings.controlScheme == Settings.control.gamepad or Settings.controlScheme == Settings.control.auto:
				var down : float = 0.0
				if left_stick_scroll_enabled:
					down += Input.get_action_strength("hl_ui_scroll_left", true) 
				if right_stick_scroll_enabled:
					down += Input.get_action_strength("hl_ui_scroll_left2", true)
				var up : float = 0.0
				if left_stick_scroll_enabled:
					up += Input.get_action_strength("hl_ui_scroll_right", true) 
				if right_stick_scroll_enabled:
					up += Input.get_action_strength("hl_ui_scroll_right2", true)
				hspeed = down - up
				if abs(hspeed) > minVerticalSpeed and is_visible_in_tree():
					set_process(true)
					smoothScrollToHorizontal = null
		if scrollWithKeyboard:
			if Settings.controlScheme == Settings.control.keyMouse or Settings.controlScheme == Settings.control.auto:
				var down : float = Input.get_action_strength("ui_left", true)
				var up : float = Input.get_action_strength("ui_right", true)
				hspeed = down - up
				if abs(hspeed) > minVerticalSpeed and is_visible_in_tree():
					set_process(true)
					smoothScrollToHorizontal = null
	if event is InputEventMouseButton:
		supressScroll = event.pressed

# Handler to scroll to controls that are newly focused within the scroll container
func scrollTo(item : Control):
	if not supressScroll:
		follow_focus = false
		var p : Vector2 = item.get_global_transform().origin - get_global_transform().origin
		# Horizontal
		if use_horizontal:
			if item.rect_size.x > 1 and item.rect_size.x < rect_size.x:
				var ys : float = (rect_size.x - item.rect_size.x) / 2.0
				smoothScrollToHorizontal = p.x - ys + scroll_horizontal
				if is_visible_in_tree():
					set_process(true)
				else:
					horizontalScrollFloat = smoothScrollToHorizontal
					scroll_horizontal = int(horizontalScrollFloat)
		# Vertical
		if use_vertical:
			if item.rect_size.y > 1 and item.rect_size.y < rect_size.y:
				var ys : float = (rect_size.y - item.rect_size.y) / 2.0
				smoothScrollToVertical = p.y - ys + scroll_vertical
				if is_visible_in_tree():
					set_process(true)
				else:
					verticalScrollFloat = smoothScrollToVertical
					scroll_vertical = int(verticalScrollFloat)
