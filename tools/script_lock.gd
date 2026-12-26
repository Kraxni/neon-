@tool
extends Node
## Scripts are read-only in the Godot editor until somebody asks to write in them.
## When the game stops on an error the editor opens a script with the cursor in
## it. The keys meant for the game were typed into it and saved by the next Play:
## that broke the sound script three times. Project > Tools holds the switch.
const SWITCH = "Allow typing in scripts"
var writing = false
var plugin
var desk
var pages = []

func _enter_tree():
	if plugin: plugin.add_tool_menu_item(SWITCH,switch)

func _exit_tree():
	if plugin: plugin.remove_tool_menu_item(SWITCH)

func switch():
	writing = not writing
	print("Scripts can be edited now, until you close Godot." if writing else "Scripts are locked again.")

func _process(_dt):
	if plugin==null: return
	desk = EditorInterface.get_script_editor()
	settle(desk.get_open_script_editors().map(func(tab): return tab.get_base_editor()))

func settle(open):
	pages = open.filter(func(page): return page is TextEdit)
	for page in pages:
		if not writing and page.editable:
			page.editable = false
			page.set_meta("locked",true)
		elif writing and page.has_meta("locked"):
			page.editable = true
			page.remove_meta("locked")

# A read-only page still obeys shortcuts such as "delete line". They stop here.
func _input(event):
	if event is InputEventKey and guarded() and not harmless(event): get_viewport().set_input_as_handled()

func guarded():
	if writing or not pages.any(func(page): return is_instance_valid(page) and page.is_visible_in_tree()): return false
	var at = get_viewport().gui_get_focus_owner()
	# The search and filter boxes beside the page are for typing.
	return at==null or at in pages or (desk!=null and desk.is_ancestor_of(at) and not at is LineEdit)

# Moving about, copying, searching, saving and the function keys change nothing.
func harmless(key):
	if key.keycode in [KEY_UP,KEY_DOWN]: return not key.alt_pressed
	return key.keycode>=KEY_HOME or key.keycode==KEY_ESCAPE or (key.is_command_or_control_pressed() and not key.shift_pressed and not key.alt_pressed and key.keycode in [KEY_A,KEY_C,KEY_F,KEY_S])
