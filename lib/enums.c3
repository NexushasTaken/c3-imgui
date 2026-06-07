module imgui;

// Flags for ImGui::Begin()
// (Those are per-window flags. There are shared flags in ImGuiIO: io.ConfigWindowsResizeFromEdges and io.ConfigWindowsMoveFromTitleBarOnly)
constdef ImGuiWindowFlags : inline CInt {
  NONE = 0,
  NO_TITLE_BAR = 1<<0, // Disable title-bar
  NO_RESIZE = 1<<1, // Disable user resizing with the lower-right grip
  NO_MOVE = 1<<2, // Disable user moving the window
  NO_SCROLLBAR = 1<<3, // Disable scrollbars (window can still scroll with mouse or programmatically)
  NO_SCROLL_WITH_MOUSE = 1<<4, // Disable user vertically scrolling with mouse wheel. On child window, mouse wheel will be forwarded to the parent unless NoScrollbar is also set.
  NO_COLLAPSE = 1<<5, // Disable user collapsing window by double-clicking on it. Also referred to as Window Menu Button (e.g. within a docking node).
  ALWAYS_AUTO_RESIZE = 1<<6, // Resize every window to its content every frame
  NO_BACKGROUND = 1<<7, // Disable drawing background color (WindowBg, etc.) and outside border. Similar as using SetNextWindowBgAlpha(0.0f).
  NO_SAVED_SETTINGS = 1<<8, // Never load/save settings in .ini file
  NO_MOUSE_INPUTS = 1<<9, // Disable catching mouse, hovering test with pass through.
  MENU_BAR = 1<<10, // Has a menu-bar
  HORIZONTAL_SCROLLBAR = 1<<11, // Allow horizontal scrollbar to appear (off by default). You may use SetNextWindowContentSize(ImVec2(width,0.0f)); prior to calling Begin() to specify width. Read code in imgui_demo in the "Horizontal Scrolling" section.
  NO_FOCUS_ON_APPEARING = 1<<12, // Disable taking focus when transitioning from hidden to visible state
  NO_BRING_TO_FRONT_ON_FOCUS = 1<<13, // Disable bringing window to front when taking focus (e.g. clicking on it or programmatically giving it focus)
  ALWAYS_VERTICAL_SCROLLBAR = 1<<14, // Always show vertical scrollbar (even if ContentSize.y < Size.y)
  ALWAYS_HORIZONTAL_SCROLLBAR = 1<<15, // Always show horizontal scrollbar (even if ContentSize.x < Size.x)
  NO_NAV_INPUTS = 1<<16, // No keyboard/gamepad navigation within the window
  NO_NAV_FOCUS = 1<<17, // No focusing toward this window with keyboard/gamepad navigation (e.g. skipped by Ctrl+Tab)
  UNSAVED_DOCUMENT = 1<<18, // Display a dot next to the title. When used in a tab/docking context, tab is selected when clicking the X + closure is not assumed (will wait for user to stop submitting the tab). Otherwise closure is assumed when pressing the X, so if you keep submitting the tab may reappear at end of tab bar.
  NO_NAV = NO_NAV_INPUTS | NO_NAV_FOCUS,
  NO_DECORATION = NO_TITLE_BAR | NO_RESIZE | NO_SCROLLBAR | NO_COLLAPSE,
  NO_INPUTS = NO_MOUSE_INPUTS | NO_NAV_INPUTS | NO_NAV_FOCUS,

  // [Internal]
  CHILD_WINDOW = 1<<24, // Don't use! For internal use by BeginChild()
  TOOLTIP = 1<<25, // Don't use! For internal use by BeginTooltip()
  POPUP = 1<<26, // Don't use! For internal use by BeginPopup()
  MODAL = 1<<27, // Don't use! For internal use by BeginPopupModal()
  CHILD_MENU = 1<<28, // Don't use! For internal use by BeginMenu()
}

// Flags for ImGui::BeginChild()
// (Legacy: bit 0 must always correspond to ImGuiChildFlags_Borders to be backward compatible with old API using 'bool border = false'.)
// About using AutoResizeX/AutoResizeY flags:
// - May be combined with SetNextWindowSizeConstraints() to set a min/max size for each axis (see "Demo->Child->Auto-resize with Constraints").
// - Size measurement for a given axis is only performed when the child window is within visible boundaries, or is just appearing.
//   - This allows BeginChild() to return false when not within boundaries (e.g. when scrolling), which is more optimal. BUT it won't update its auto-size while clipped.
//     While not perfect, it is a better default behavior as the always-on performance gain is more valuable than the occasional "resizing after becoming visible again" glitch.
//   - You may also use ImGuiChildFlags_AlwaysAutoResize to force an update even when child window is not in view.
//     HOWEVER PLEASE UNDERSTAND THAT DOING SO WILL PREVENT BeginChild() FROM EVER RETURNING FALSE, disabling benefits of coarse clipping.
constdef ImGuiChildFlags : inline CInt {
  NONE = 0,
  BORDERS = 1<<0, // Show an outer border and enable WindowPadding. (IMPORTANT: this is always == 1 == true for legacy reason)
  ALWAYS_USE_WINDOW_PADDING = 1<<1, // Pad with style.WindowPadding even if no border are drawn (no padding by default for non-bordered child windows because it makes more sense)
  RESIZE_X = 1<<2, // Allow resize from right border (layout direction). Enable .ini saving (unless ImGuiWindowFlags_NoSavedSettings passed to window flags)
  RESIZE_Y = 1<<3, // Allow resize from bottom border (layout direction). "
  AUTO_RESIZE_X = 1<<4, // Enable auto-resizing width. Read "IMPORTANT: Size measurement" details above.
  AUTO_RESIZE_Y = 1<<5, // Enable auto-resizing height. Read "IMPORTANT: Size measurement" details above.
  ALWAYS_AUTO_RESIZE = 1<<6, // Combined with AutoResizeX/AutoResizeY. Always measure size even when child is hidden, always return true, always disable clipping optimization! NOT RECOMMENDED.
  FRAME_STYLE = 1<<7, // Style the child window like a framed item: use FrameBg, FrameRounding, FrameBorderSize, FramePadding instead of ChildBg, ChildRounding, ChildBorderSize, WindowPadding.
  NAV_FLATTENED = 1<<8, // [BETA] Share focus scope, allow keyboard/gamepad navigation to cross over parent border to this child or between sibling child windows.
}

// Flags for ImGui::PushItemFlag()
// (Those are shared by all submitted items)
constdef ImGuiItemFlags : inline CInt {
  NONE = 0, // (Default)
  NO_TAB_STOP = 1<<0, // false    // Disable keyboard tabbing. This is a "lighter" version of ImGuiItemFlags_NoNav.
  NO_NAV = 1<<1, // false    // Disable any form of focusing (keyboard/gamepad directional navigation and SetKeyboardFocusHere() calls).
  NO_NAV_DEFAULT_FOCUS = 1<<2, // false    // Disable item being a candidate for default focus (e.g. used by title bar items).
  BUTTON_REPEAT = 1<<3, // false    // Any button-like behavior will have repeat mode enabled (based on io.KeyRepeatDelay and io.KeyRepeatRate values). Note that you can also call IsItemActive() after any button to tell if it is being held.
  AUTO_CLOSE_POPUPS = 1<<4, // true     // MenuItem()/Selectable() automatically close their parent popup window.
  ALLOW_DUPLICATE_ID = 1<<5, // false    // Allow submitting an item with the same identifier as an item already submitted this frame without triggering a warning tooltip if io.ConfigDebugHighlightIdConflicts is set.
  DISABLED = 1<<6, // false    // [Internal] Disable interactions. DOES NOT affect visuals. This is used by BeginDisabled()/EndDisabled() and only provided here so you can read back via GetItemFlags().
}

// Flags for ImGui::InputText()
// (Those are per-item flags. There are shared flags in ImGuiIO: io.ConfigInputTextCursorBlink and io.ConfigInputTextEnterKeepActive)
constdef ImGuiInputTextFlags : inline CInt {
  // Basic filters (also see ImGuiInputTextFlags_CallbackCharFilter)
  NONE = 0,
  CHARS_DECIMAL = 1<<0, // Allow 0123456789.+-*/
  CHARS_HEXADECIMAL = 1<<1, // Allow 0123456789ABCDEFabcdef
  CHARS_SCIENTIFIC = 1<<2, // Allow 0123456789.+-*/eE (Scientific notation input)
  CHARS_UPPERCASE = 1<<3, // Turn a..z into A..Z
  CHARS_NO_BLANK = 1<<4, // Filter out spaces, tabs

  // Inputs
  ALLOW_TAB_INPUT = 1<<5, // Pressing TAB input a '\t' character into the text field
  ENTER_RETURNS_TRUE = 1<<6, // Return 'true' when Enter is pressed (as opposed to every time the value was modified). Consider using IsItemDeactivatedAfterEdit() instead!
  ESCAPE_CLEARS_ALL = 1<<7, // Escape key clears content if not empty, and deactivate otherwise (contrast to default behavior of Escape to revert)
  CTRL_ENTER_FOR_NEW_LINE = 1<<8, // In multi-line mode: validate with Enter, add new line with Ctrl+Enter (default is opposite: validate with Ctrl+Enter, add line with Enter). Note that Shift+Enter always enter a new line either way.

  // Other options
  READ_ONLY = 1<<9, // Read-only mode
  PASSWORD = 1<<10, // Password mode, display all characters as '*', disable copy
  ALWAYS_OVERWRITE = 1<<11, // Overwrite mode
  AUTO_SELECT_ALL = 1<<12, // Select entire text when first taking mouse focus
  PARSE_EMPTY_REF_VAL = 1<<13, // InputFloat(), InputInt(), InputScalar() etc. only: parse empty string as zero value.
  DISPLAY_EMPTY_REF_VAL = 1<<14, // InputFloat(), InputInt(), InputScalar() etc. only: when value is zero, do not display it. Generally used with ImGuiInputTextFlags_ParseEmptyRefVal.
  NO_HORIZONTAL_SCROLL = 1<<15, // Disable following the cursor horizontally
  NO_UNDO_REDO = 1<<16, // Disable undo/redo. Note that input text owns the text data while active, if you want to provide your own undo/redo stack you need e.g. to call ClearActiveID().

  // Elide display / Alignment
  ELIDE_LEFT = 1<<17, // When text doesn't fit, elide left side to ensure right side stays visible. Useful for path/filenames. Single-line only!

  // Callback features
  CALLBACK_COMPLETION = 1<<18, // Callback on pressing TAB (for completion handling)
  CALLBACK_HISTORY = 1<<19, // Callback on pressing Up/Down arrows (for history handling)
  CALLBACK_ALWAYS = 1<<20, // Callback on each iteration. User code may query cursor position, modify text buffer.
  CALLBACK_CHAR_FILTER = 1<<21, // Callback on character inputs to replace or discard them. Modify 'EventChar' to replace or discard, or return 1 in callback to discard.
  CALLBACK_RESIZE = 1<<22, // Callback on buffer capacity changes request (beyond 'buf_size' parameter value), allowing the string to grow. Notify when the string wants to be resized (for string types which hold a cache of their Size). You will be provided a new BufSize in the callback and NEED to honor it. (see misc/cpp/imgui_stdlib.h for an example of using this)
  CALLBACK_EDIT = 1<<23, // Callback on any edit. Note that InputText() already returns true on edit + you can always use IsItemEdited(). The callback is useful to manipulate the underlying buffer while focus is active.

  // Multi-line Word-Wrapping [BETA]
  // - Not well tested yet. Please report any incorrect cursor movement, selection behavior etc. bug to https://github.com/ocornut/imgui/issues/3237.
  // - Wrapping style is not ideal. Wrapping of long words/sections (e.g. words larger than total available width) may be particularly unpleasing.
  // - Wrapping width needs to always account for the possibility of a vertical scrollbar.
  // - It is much slower than regular text fields.
  //   Ballpark estimate of cost on my 2019 desktop PC: for a 100 KB text buffer: +~0.3 ms (Optimized) / +~1.0 ms (Debug build).
  //   The CPU cost is very roughly proportional to text length, so a 10 KB buffer should cost about ten times less.
  WORD_WRAP = 1<<24, // InputTextMultiline(): word-wrap lines that are too long.
}

// Flags for ImGui::TreeNodeEx(), ImGui::CollapsingHeader*()
constdef ImGuiTreeNodeFlags : inline CInt {
  NONE = 0,
  SELECTED = 1<<0, // Draw as selected
  FRAMED = 1<<1, // Draw frame with background (e.g. for CollapsingHeader)
  ALLOW_OVERLAP = 1<<2, // Hit testing will allow subsequent widgets to overlap this one. Require previous frame HoveredId to match before being usable. Shortcut to calling SetNextItemAllowOverlap().
  NO_TREE_PUSH_ON_OPEN = 1<<3, // Don't do a TreePush() when open (e.g. for CollapsingHeader) = no extra indent nor pushing on ID stack
  NO_AUTO_OPEN_ON_LOG = 1<<4, // Don't automatically and temporarily open node when Logging is active (by default logging will automatically open tree nodes)
  DEFAULT_OPEN = 1<<5, // Default node to be open
  OPEN_ON_DOUBLE_CLICK = 1<<6, // Open on double-click instead of simple click (default for multi-select unless any _OpenOnXXX behavior is set explicitly). Both behaviors may be combined.
  OPEN_ON_ARROW = 1<<7, // Open when clicking on the arrow part (default for multi-select unless any _OpenOnXXX behavior is set explicitly). Both behaviors may be combined.
  LEAF = 1<<8, // No collapsing, no arrow (use as a convenience for leaf nodes). Note: will always open a tree/id scope and return true. If you never use that scope, add ImGuiTreeNodeFlags_NoTreePushOnOpen.
  BULLET = 1<<9, // Display a bullet instead of arrow. IMPORTANT: node can still be marked open/close if you don't set the _Leaf flag!
  FRAME_PADDING = 1<<10, // Use FramePadding (even for an unframed text node) to vertically align text baseline to regular widget height. Equivalent to calling AlignTextToFramePadding() before the node.
  SPAN_AVAIL_WIDTH = 1<<11, // Extend hit box to the right-most edge, even if not framed. This is not the default in order to allow adding other items on the same line without using AllowOverlap mode.
  SPAN_FULL_WIDTH = 1<<12, // Extend hit box to the left-most and right-most edges (cover the indent area).
  SPAN_LABEL_WIDTH = 1<<13, // Narrow hit box + narrow hovering highlight, will only cover the label text.
  SPAN_ALL_COLUMNS = 1<<14, // Frame will span all columns of its container table (label will still fit in current column)
  LABEL_SPAN_ALL_COLUMNS = 1<<15, // Label will span all columns of its container table

  //ImGuiTreeNodeFlags_NoScrollOnOpen     = 1 << 16,  // FIXME: TODO: Disable automatic scroll on TreePop() if node got just open and contents is not visible
  NAV_LEFT_JUMPS_TO_PARENT = 1<<17, // Nav: left arrow moves back to parent. This is processed in TreePop() when there's an unfulfilled Left nav request remaining.
  COLLAPSING_HEADER = FRAMED | NO_TREE_PUSH_ON_OPEN | NO_AUTO_OPEN_ON_LOG,

  // [EXPERIMENTAL] Draw lines connecting TreeNode hierarchy. Discuss in GitHub issue #2920.
  // Default value is pulled from style.TreeLinesFlags. May be overridden in TreeNode calls.
  DRAW_LINES_NONE = 1<<18, // No lines drawn
  DRAW_LINES_FULL = 1<<19, // Horizontal lines to child nodes. Vertical line drawn down to TreePop() position: cover full contents. Faster (for large trees).
  DRAW_LINES_TO_NODES = 1<<20, // Horizontal lines to child nodes. Vertical line drawn down to bottom-most child node. Slower (for large trees).
  NAV_LEFT_JUMPS_BACK_HERE = NAV_LEFT_JUMPS_TO_PARENT, // Renamed in 1.92.0
  SPAN_TEXT_WIDTH = SPAN_LABEL_WIDTH, // Renamed in 1.90.7
}

// Flags for OpenPopup*(), BeginPopupContext*(), IsPopupOpen() functions.
// - IMPORTANT: If you ever used the left mouse button with BeginPopupContextXXX() helpers before 1.92.6: Read "API BREAKING CHANGES" 2026/01/07 (1.92.6) entry in imgui.cpp or GitHub topic #9157.
// - Multiple buttons currently cannot be combined/or-ed in those functions (we could allow it later).
constdef ImGuiPopupFlags : inline CInt {
  NONE = 0,
  MOUSE_BUTTON_LEFT = 1<<2, // For BeginPopupContext*(): open on Left Mouse release. Only one button allowed!
  MOUSE_BUTTON_RIGHT = 2<<2, // For BeginPopupContext*(): open on Right Mouse release. Only one button allowed! (default)
  MOUSE_BUTTON_MIDDLE = 3<<2, // For BeginPopupContext*(): open on Middle Mouse release. Only one button allowed!
  NO_REOPEN = 1<<5, // For OpenPopup*(), BeginPopupContext*(): don't reopen same popup if already open (won't reposition, won't reinitialize navigation)

  //ImGuiPopupFlags_NoReopenAlwaysNavInit = 1 << 6,   // For OpenPopup*(), BeginPopupContext*(): focus and initialize navigation even when not reopening.
  NO_OPEN_OVER_EXISTING_POPUP = 1<<7, // For OpenPopup*(), BeginPopupContext*(): don't open if there's already a popup at the same level of the popup stack
  NO_OPEN_OVER_ITEMS = 1<<8, // For BeginPopupContextWindow(): don't return true when hovering items, only when hovering empty space
  ANY_POPUP_ID = 1<<10, // For IsPopupOpen(): ignore the ImGuiID parameter and test for any popup.
  ANY_POPUP_LEVEL = 1<<11, // For IsPopupOpen(): search/test at any level of the popup stack (default test in the current level)
  ANY_POPUP = ANY_POPUP_ID | ANY_POPUP_LEVEL,
  MOUSE_BUTTON_SHIFT = 2, // [Internal]
  MOUSE_BUTTON_MASK = 0x0C, // [Internal]
  INVALID_MASK = 0x03, // [Internal] Reserve legacy bits 0-1 to detect incorrectly passing 1 or 2 to the function.
}

// Flags for ImGui::Selectable()
constdef ImGuiSelectableFlags : inline CInt {
  NONE = 0,
  NO_AUTO_CLOSE_POPUPS = 1<<0, // Clicking this doesn't close parent popup window (overrides ImGuiItemFlags_AutoClosePopups)
  SPAN_ALL_COLUMNS = 1<<1, // Frame will span all columns of its container table (text will still fit in current column)
  ALLOW_DOUBLE_CLICK = 1<<2, // Generate press events on double clicks too
  DISABLED = 1<<3, // Cannot be selected, display grayed out text
  ALLOW_OVERLAP = 1<<4, // Hit testing will allow subsequent widgets to overlap this one. Require previous frame HoveredId to match before being usable. Shortcut to calling SetNextItemAllowOverlap().
  HIGHLIGHT = 1<<5, // Make the item be displayed as if it is hovered
  SELECT_ON_NAV = 1<<6, // Auto-select when moved into, unless Ctrl is held. Automatic when in a BeginMultiSelect() block.
  DONT_CLOSE_POPUPS = NO_AUTO_CLOSE_POPUPS, // Renamed in 1.91.0
}

// Flags for ImGui::BeginCombo()
constdef ImGuiComboFlags : inline CInt {
  NONE = 0,
  POPUP_ALIGN_LEFT = 1<<0, // Align the popup toward the left by default
  HEIGHT_SMALL = 1<<1, // Max ~4 items visible. Tip: If you want your combo popup to be a specific size you can use SetNextWindowSizeConstraints() prior to calling BeginCombo()
  HEIGHT_REGULAR = 1<<2, // Max ~8 items visible (default)
  HEIGHT_LARGE = 1<<3, // Max ~20 items visible
  HEIGHT_LARGEST = 1<<4, // As many fitting items as possible
  NO_ARROW_BUTTON = 1<<5, // Display on the preview box without the square arrow button
  NO_PREVIEW = 1<<6, // Display only a square arrow button
  WIDTH_FIT_PREVIEW = 1<<7, // Width dynamically calculated from preview contents
  HEIGHT_MASK = HEIGHT_SMALL | HEIGHT_REGULAR | HEIGHT_LARGE | HEIGHT_LARGEST,
}

// Flags for ImGui::BeginTabBar()
constdef ImGuiTabBarFlags : inline CInt {
  NONE = 0,
  REORDERABLE = 1<<0, // Allow manually dragging tabs to re-order them + New tabs are appended at the end of list
  AUTO_SELECT_NEW_TABS = 1<<1, // Automatically select new tabs when they appear
  TAB_LIST_POPUP_BUTTON = 1<<2, // Disable buttons to open the tab list popup
  NO_CLOSE_WITH_MIDDLE_MOUSE_BUTTON = 1<<3, // Disable behavior of closing tabs (that are submitted with p_open != NULL) with middle mouse button. You may handle this behavior manually on user's side with if (IsItemHovered() && IsMouseClicked(2)) *p_open = false.
  NO_TAB_LIST_SCROLLING_BUTTONS = 1<<4, // Disable scrolling buttons (apply when fitting policy is ImGuiTabBarFlags_FittingPolicyScroll)
  NO_TOOLTIP = 1<<5, // Disable tooltips when hovering a tab
  DRAW_SELECTED_OVERLINE = 1<<6, // Draw selected overline markers over selected tab

  // Fitting/Resize policy
  FITTING_POLICY_MIXED = 1<<7, // Shrink down tabs when they don't fit, until width is style.TabMinWidthShrink, then enable scrolling. Setting TabMinWidthShrink to FLT_MAX makes this behave like ImGuiTabBarFlags_FittingPolicyScroll.
  FITTING_POLICY_SHRINK = 1<<8, // Shrink down tabs when they don't fit
  FITTING_POLICY_SCROLL = 1<<9, // Enable scrolling buttons when tabs don't fit
  FITTING_POLICY_MASK = FITTING_POLICY_MIXED | FITTING_POLICY_SHRINK | FITTING_POLICY_SCROLL,
  FITTING_POLICY_DEFAULT = FITTING_POLICY_MIXED,
  FITTING_POLICY_RESIZE_DOWN = FITTING_POLICY_SHRINK, // Renamed in 1.92.2
}

// Flags for ImGui::BeginTabItem()
constdef ImGuiTabItemFlags : inline CInt {
  NONE = 0,
  UNSAVED_DOCUMENT = 1<<0, // Display a dot next to the title + set ImGuiTabItemFlags_NoAssumedClosure.
  SET_SELECTED = 1<<1, // Trigger flag to programmatically make the tab selected when calling BeginTabItem()
  NO_CLOSE_WITH_MIDDLE_MOUSE_BUTTON = 1<<2, // Disable behavior of closing tabs (that are submitted with p_open != NULL) with middle mouse button. You may handle this behavior manually on user's side with if (IsItemHovered() && IsMouseClicked(2)) *p_open = false.
  NO_PUSH_ID = 1<<3, // Don't call PushID()/PopID() on BeginTabItem()/EndTabItem()
  NO_TOOLTIP = 1<<4, // Disable tooltip for the given tab
  NO_REORDER = 1<<5, // Disable reordering this tab or having another tab cross over this tab
  LEADING = 1<<6, // Enforce the tab position to the left of the tab bar (after the tab list popup button)
  TRAILING = 1<<7, // Enforce the tab position to the right of the tab bar (before the scrolling buttons)
  NO_ASSUMED_CLOSURE = 1<<8, // Tab is selected when trying to close + closure is not immediately assumed (will wait for user to stop submitting the tab). Otherwise closure is assumed when pressing the X, so if you keep submitting the tab may reappear at end of tab bar.
}

// Flags for ImGui::IsWindowFocused()
constdef ImGuiFocusedFlags : inline CInt {
  NONE = 0,
  CHILD_WINDOWS = 1<<0, // Return true if any children of the window is focused
  ROOT_WINDOW = 1<<1, // Test from root window (top most parent of the current hierarchy)
  ANY_WINDOW = 1<<2, // Return true if any window is focused. Important: If you are trying to tell how to dispatch your low-level inputs, do NOT use this. Use 'io.WantCaptureMouse' instead! Please read the FAQ!
  NO_POPUP_HIERARCHY = 1<<3, // Do not consider popup hierarchy (do not treat popup emitter as parent of popup) (when used with _ChildWindows or _RootWindow)

  //ImGuiFocusedFlags_DockHierarchy               = 1 << 4,   // Consider docking hierarchy (treat dockspace host as parent of docked window) (when used with _ChildWindows or _RootWindow)
  ROOT_AND_CHILD_WINDOWS = ROOT_WINDOW | CHILD_WINDOWS,
}

// Flags for ImGui::IsItemHovered(), ImGui::IsWindowHovered()
// Note: if you are trying to check whether your mouse should be dispatched to Dear ImGui or to your app, you should use 'io.WantCaptureMouse' instead! Please read the FAQ!
// Note: windows with the ImGuiWindowFlags_NoInputs flag are ignored by IsWindowHovered() calls.
constdef ImGuiHoveredFlags : inline CInt {
  NONE = 0, // Return true if directly over the item/window, not obstructed by another window, not obstructed by an active popup or modal blocking inputs under them.
  CHILD_WINDOWS = 1<<0, // IsWindowHovered() only: Return true if any children of the window is hovered
  ROOT_WINDOW = 1<<1, // IsWindowHovered() only: Test from root window (top most parent of the current hierarchy)
  ANY_WINDOW = 1<<2, // IsWindowHovered() only: Return true if any window is hovered
  NO_POPUP_HIERARCHY = 1<<3, // IsWindowHovered() only: Do not consider popup hierarchy (do not treat popup emitter as parent of popup) (when used with _ChildWindows or _RootWindow)

  //ImGuiHoveredFlags_DockHierarchy               = 1 << 4,   // IsWindowHovered() only: Consider docking hierarchy (treat dockspace host as parent of docked window) (when used with _ChildWindows or _RootWindow)
  ALLOW_WHEN_BLOCKED_BY_POPUP = 1<<5, // Return true even if a popup window is normally blocking access to this item/window

  //ImGuiHoveredFlags_AllowWhenBlockedByModal     = 1 << 6,   // Return true even if a modal popup window is normally blocking access to this item/window. FIXME-TODO: Unavailable yet.
  ALLOW_WHEN_BLOCKED_BY_ACTIVE_ITEM = 1<<7, // Return true even if an active item is blocking access to this item/window. Useful for Drag and Drop patterns.
  ALLOW_WHEN_OVERLAPPED_BY_ITEM = 1<<8, // IsItemHovered() only: Return true even if the item uses AllowOverlap mode and is overlapped by another hoverable item.
  ALLOW_WHEN_OVERLAPPED_BY_WINDOW = 1<<9, // IsItemHovered() only: Return true even if the position is obstructed or overlapped by another window.
  ALLOW_WHEN_DISABLED = 1<<10, // IsItemHovered() only: Return true even if the item is disabled
  NO_NAV_OVERRIDE = 1<<11, // IsItemHovered() only: Disable using keyboard/gamepad navigation state when active, always query mouse
  ALLOW_WHEN_OVERLAPPED = ALLOW_WHEN_OVERLAPPED_BY_ITEM | ALLOW_WHEN_OVERLAPPED_BY_WINDOW,
  RECT_ONLY = ALLOW_WHEN_BLOCKED_BY_POPUP | ALLOW_WHEN_BLOCKED_BY_ACTIVE_ITEM | ALLOW_WHEN_OVERLAPPED,
  ROOT_AND_CHILD_WINDOWS = ROOT_WINDOW | CHILD_WINDOWS,

  // Tooltips mode
  // - typically used in IsItemHovered() + SetTooltip() sequence.
  // - this is a shortcut to pull flags from 'style.HoverFlagsForTooltipMouse' or 'style.HoverFlagsForTooltipNav' where you can reconfigure desired behavior.
  //   e.g. 'HoverFlagsForTooltipMouse' defaults to 'ImGuiHoveredFlags_Stationary | ImGuiHoveredFlags_DelayShort | ImGuiHoveredFlags_AllowWhenDisabled'.
  // - for frequently actioned or hovered items providing a tooltip, you want may to use ImGuiHoveredFlags_ForTooltip (stationary + delay) so the tooltip doesn't show too often.
  // - for items which main purpose is to be hovered, or items with low affordance, or in less consistent apps, prefer no delay or shorter delay.
  FOR_TOOLTIP = 1<<12, // Shortcut for standard flags when using IsItemHovered() + SetTooltip() sequence.

  // (Advanced) Mouse Hovering delays.
  // - generally you can use ImGuiHoveredFlags_ForTooltip to use application-standardized flags.
  // - use those if you need specific overrides.
  STATIONARY = 1<<13, // Require mouse to be stationary for style.HoverStationaryDelay (~0.15 sec) _at least one time_. After this, can move on same item/window. Using the stationary test tends to reduces the need for a long delay.
  DELAY_NONE = 1<<14, // IsItemHovered() only: Return true immediately (default). As this is the default you generally ignore this.
  DELAY_SHORT = 1<<15, // IsItemHovered() only: Return true after style.HoverDelayShort elapsed (~0.15 sec) (shared between items) + requires mouse to be stationary for style.HoverStationaryDelay (once per item).
  DELAY_NORMAL = 1<<16, // IsItemHovered() only: Return true after style.HoverDelayNormal elapsed (~0.40 sec) (shared between items) + requires mouse to be stationary for style.HoverStationaryDelay (once per item).
  NO_SHARED_DELAY = 1<<17, // IsItemHovered() only: Disable shared delay system where moving from one item to the next keeps the previous timer for a short time (standard for tooltips with long delays)
}

// Flags for ImGui::BeginDragDropSource(), ImGui::AcceptDragDropPayload()
constdef ImGuiDragDropFlags : inline CInt {
  NONE = 0,

  // BeginDragDropSource() flags
  SOURCE_NO_PREVIEW_TOOLTIP = 1<<0, // Disable preview tooltip. By default, a successful call to BeginDragDropSource opens a tooltip so you can display a preview or description of the source contents. This flag disables this behavior.
  SOURCE_NO_DISABLE_HOVER = 1<<1, // By default, when dragging we clear data so that IsItemHovered() will return false, to avoid subsequent user code submitting tooltips. This flag disables this behavior so you can still call IsItemHovered() on the source item.
  SOURCE_NO_HOLD_TO_OPEN_OTHERS = 1<<2, // Disable the behavior that allows to open tree nodes and collapsing header by holding over them while dragging a source item.
  SOURCE_ALLOW_NULL_ID = 1<<3, // Allow items such as Text(), Image() that have no unique identifier to be used as drag source, by manufacturing a temporary identifier based on their window-relative position. This is extremely unusual within the dear imgui ecosystem and so we made it explicit.
  SOURCE_EXTERN = 1<<4, // External source (from outside of dear imgui), won't attempt to read current item/window info. Will always return true. Only one Extern source can be active simultaneously.
  PAYLOAD_AUTO_EXPIRE = 1<<5, // Automatically expire the payload if the source cease to be submitted (otherwise payloads are persisting while being dragged)
  PAYLOAD_NO_CROSS_CONTEXT = 1<<6, // Hint to specify that the payload may not be copied outside current dear imgui context.
  PAYLOAD_NO_CROSS_PROCESS = 1<<7, // Hint to specify that the payload may not be copied outside current process.

  // AcceptDragDropPayload() flags
  ACCEPT_BEFORE_DELIVERY = 1<<10, // AcceptDragDropPayload() will returns true even before the mouse button is released. You can then call IsDelivery() to test if the payload needs to be delivered.
  ACCEPT_NO_DRAW_DEFAULT_RECT = 1<<11, // Do not draw the default highlight rectangle when hovering over target.
  ACCEPT_NO_PREVIEW_TOOLTIP = 1<<12, // Request hiding the BeginDragDropSource tooltip from the BeginDragDropTarget site.
  ACCEPT_DRAW_AS_HOVERED = 1<<13, // Accepting item will render as if hovered. Useful for e.g. a Button() used as a drop target.
  ACCEPT_PEEK_ONLY = ACCEPT_BEFORE_DELIVERY | ACCEPT_NO_DRAW_DEFAULT_RECT, // For peeking ahead and inspecting the payload before delivery.
  SOURCE_AUTO_EXPIRE_PAYLOAD = PAYLOAD_AUTO_EXPIRE, // Renamed in 1.90.9
}

// A primary data type
constdef ImGuiDataType : inline CInt {
  S8 = 0, // signed char / char (with sensible compilers)
  U8 = 1, // unsigned char
  S16 = 2, // short
  U16 = 3, // unsigned short
  S32 = 4, // int
  U32 = 5, // unsigned int
  S64 = 6, // long long / __int64
  U64 = 7, // unsigned long long / unsigned __int64
  FLOAT = 8, // float
  DOUBLE = 9, // double
  BOOL = 10, // bool (provided for user convenience, not supported by scalar widgets)
  STRING = 11, // char* (provided for user convenience, not supported by scalar widgets)
  COUNT = 12,
}

// A cardinal direction
constdef ImGuiDir : inline CInt {
  NONE = -1,
  LEFT = 0,
  RIGHT = 1,
  UP = 2,
  DOWN = 3,
  COUNT = 4,
}

// A sorting direction
constdef ImGuiSortDirection : inline ImU8 {
  NONE = 0,
  ASCENDING = 1, // Ascending = 0->9, A->Z etc.
  DESCENDING = 2, // Descending = 9->0, Z->A etc.
}

// A key identifier (ImGuiKey_XXX or ImGuiMod_XXX value): can represent Keyboard, Mouse and Gamepad values.
// All our named keys are >= 512. Keys value 0 to 511 are left unused and were legacy native/opaque key values (< 1.87).
// Support for legacy keys was completely removed in 1.91.5.
// Read details about the 1.87+ transition : https://github.com/ocornut/imgui/issues/4921
// Note that "Keys" related to physical keys and are not the same concept as input "Characters", the latter are submitted via io.AddInputCharacter().
// The keyboard key enum values are named after the keys on a standard US keyboard, and on other keyboard types the keys reported may not match the keycaps.
constdef ImGuiKey : inline CInt {
  // Keyboard
  NONE = 0,
  NAMED_KEY_BEGIN = 512, // First valid key value (other than 0)
  TAB = 512, // == ImGuiKey_NamedKey_BEGIN
  LEFT_ARROW = 513,
  RIGHT_ARROW = 514,
  UP_ARROW = 515,
  DOWN_ARROW = 516,
  PAGE_UP = 517,
  PAGE_DOWN = 518,
  HOME = 519,
  END = 520,
  INSERT = 521,
  DELETE = 522,
  BACKSPACE = 523,
  SPACE = 524,
  ENTER = 525,
  ESCAPE = 526,
  LEFT_CTRL = 527,
  LEFT_SHIFT = 528,
  LEFT_ALT = 529,
  LEFT_SUPER = 530, // Also see ImGuiMod_Ctrl, ImGuiMod_Shift, ImGuiMod_Alt, ImGuiMod_Super below!
  RIGHT_CTRL = 531,
  RIGHT_SHIFT = 532,
  RIGHT_ALT = 533,
  RIGHT_SUPER = 534,
  MENU = 535,
  KEY_0 = 536,
  KEY_1 = 537,
  KEY_2 = 538,
  KEY_3 = 539,
  KEY_4 = 540,
  KEY_5 = 541,
  KEY_6 = 542,
  KEY_7 = 543,
  KEY_8 = 544,
  KEY_9 = 545,
  A = 546,
  B = 547,
  C = 548,
  D = 549,
  E = 550,
  F = 551,
  G = 552,
  H = 553,
  I = 554,
  J = 555,
  K = 556,
  L = 557,
  M = 558,
  N = 559,
  O = 560,
  P = 561,
  Q = 562,
  R = 563,
  S = 564,
  T = 565,
  U = 566,
  V = 567,
  W = 568,
  X = 569,
  Y = 570,
  Z = 571,
  F1 = 572,
  F2 = 573,
  F3 = 574,
  F4 = 575,
  F5 = 576,
  F6 = 577,
  F7 = 578,
  F8 = 579,
  F9 = 580,
  F10 = 581,
  F11 = 582,
  F12 = 583,
  F13 = 584,
  F14 = 585,
  F15 = 586,
  F16 = 587,
  F17 = 588,
  F18 = 589,
  F19 = 590,
  F20 = 591,
  F21 = 592,
  F22 = 593,
  F23 = 594,
  F24 = 595,
  APOSTROPHE = 596, // '
  COMMA = 597, // ,
  MINUS = 598, // -
  PERIOD = 599, // .
  SLASH = 600, // /
  SEMICOLON = 601, // ;
  EQUAL = 602, // =
  LEFT_BRACKET = 603, // [
  BACKSLASH = 604, // \ (this text inhibit multiline comment caused by backslash)
  RIGHT_BRACKET = 605, // ]
  GRAVE_ACCENT = 606, // `
  CAPS_LOCK = 607,
  SCROLL_LOCK = 608,
  NUM_LOCK = 609,
  PRINT_SCREEN = 610,
  PAUSE = 611,
  KEYPAD0 = 612,
  KEYPAD1 = 613,
  KEYPAD2 = 614,
  KEYPAD3 = 615,
  KEYPAD4 = 616,
  KEYPAD5 = 617,
  KEYPAD6 = 618,
  KEYPAD7 = 619,
  KEYPAD8 = 620,
  KEYPAD9 = 621,
  KEYPAD_DECIMAL = 622,
  KEYPAD_DIVIDE = 623,
  KEYPAD_MULTIPLY = 624,
  KEYPAD_SUBTRACT = 625,
  KEYPAD_ADD = 626,
  KEYPAD_ENTER = 627,
  KEYPAD_EQUAL = 628,
  APP_BACK = 629, // Available on some keyboard/mouses. Often referred as "Browser Back"
  APP_FORWARD = 630,
  OEM102 = 631, // Non-US backslash.

  // Gamepad
  // (analog values are 0.0f to 1.0f)
  // (download controller mapping PNG/PSD at http://dearimgui.com/controls_sheets)
  //                              // XBOX        | SWITCH  | PLAYSTA. | -> ACTION
  GAMEPAD_START = 632, // Menu        | +       | Options  |
  GAMEPAD_BACK = 633, // View        | -       | Share    |
  GAMEPAD_FACE_LEFT = 634, // X           | Y       | Square   | Toggle Menu. Hold for Windowing mode (Focus/Move/Resize windows)
  GAMEPAD_FACE_RIGHT = 635, // B           | A       | Circle   | Cancel / Close / Exit
  GAMEPAD_FACE_UP = 636, // Y           | X       | Triangle | Open Context Menu
  GAMEPAD_FACE_DOWN = 637, // A           | B       | Cross    | Activate / Open / Toggle. Hold for 0.60f to Activate in Text Input mode (e.g. wired to an on-screen keyboard).
  GAMEPAD_DPAD_LEFT = 638, // D-pad Left  | "       | "        | Move / Tweak / Resize Window (in Windowing mode)
  GAMEPAD_DPAD_RIGHT = 639, // D-pad Right | "       | "        | Move / Tweak / Resize Window (in Windowing mode)
  GAMEPAD_DPAD_UP = 640, // D-pad Up    | "       | "        | Move / Tweak / Resize Window (in Windowing mode)
  GAMEPAD_DPAD_DOWN = 641, // D-pad Down  | "       | "        | Move / Tweak / Resize Window (in Windowing mode)
  GAMEPAD_L1 = 642, // L Bumper    | L       | L1       | Tweak Slower / Focus Previous (in Windowing mode)
  GAMEPAD_R1 = 643, // R Bumper    | R       | R1       | Tweak Faster / Focus Next (in Windowing mode)
  GAMEPAD_L2 = 644, // L Trigger   | ZL      | L2       | [Analog]
  GAMEPAD_R2 = 645, // R Trigger   | ZR      | R2       | [Analog]
  GAMEPAD_L3 = 646, // L Stick     | L3      | L3       |
  GAMEPAD_R3 = 647, // R Stick     | R3      | R3       |
  GAMEPAD_L_STICK_LEFT = 648, //             |         |          | [Analog] Move Window (in Windowing mode)
  GAMEPAD_L_STICK_RIGHT = 649, //             |         |          | [Analog] Move Window (in Windowing mode)
  GAMEPAD_L_STICK_UP = 650, //             |         |          | [Analog] Move Window (in Windowing mode)
  GAMEPAD_L_STICK_DOWN = 651, //             |         |          | [Analog] Move Window (in Windowing mode)
  GAMEPAD_R_STICK_LEFT = 652, //             |         |          | [Analog]
  GAMEPAD_R_STICK_RIGHT = 653, //             |         |          | [Analog]
  GAMEPAD_R_STICK_UP = 654, //             |         |          | [Analog]
  GAMEPAD_R_STICK_DOWN = 655, //             |         |          | [Analog]

  // Aliases: Mouse Buttons (auto-submitted from AddMouseButtonEvent() calls)
  // - This is mirroring the data also written to io.MouseDown[], io.MouseWheel, in a format allowing them to be accessed via standard key API.
  MOUSE_LEFT = 656,
  MOUSE_RIGHT = 657,
  MOUSE_MIDDLE = 658,
  MOUSE_X1 = 659,
  MOUSE_X2 = 660,
  MOUSE_WHEEL_X = 661,
  MOUSE_WHEEL_Y = 662,

  // [Internal] Reserved for mod storage
  RESERVED_FOR_MOD_CTRL = 663,
  RESERVED_FOR_MOD_SHIFT = 664,
  RESERVED_FOR_MOD_ALT = 665,
  RESERVED_FOR_MOD_SUPER = 666,

  // [Internal] If you need to iterate all keys (for e.g. an input mapper) you may use ImGuiKey_NamedKey_BEGIN..ImGuiKey_NamedKey_END.
  NAMED_KEY_END = 667,
  NAMED_KEY_COUNT = NAMED_KEY_END - NAMED_KEY_BEGIN,

  // Keyboard Modifiers (explicitly submitted by backend via AddKeyEvent() calls)
  // - Any functions taking a ImGuiKeyChord parameter can binary-or those with regular keys, e.g. Shortcut(ImGuiMod_Ctrl | ImGuiKey_S).
  // - Those are written back into io.KeyCtrl, io.KeyShift, io.KeyAlt, io.KeySuper for convenience,
  //   but may be accessed via standard key API such as IsKeyPressed(), IsKeyReleased(), querying duration etc.
  // - Code polling every key (e.g. an interface to detect a key press for input mapping) might want to ignore those
  //   and prefer using the real keys (e.g. ImGuiKey_LeftCtrl, ImGuiKey_RightCtrl instead of ImGuiMod_Ctrl).
  // - In theory the value of keyboard modifiers should be roughly equivalent to a logical or of the equivalent left/right keys.
  //   In practice: it's complicated; mods are often provided from different sources. Keyboard layout, IME, sticky keys and
  //   backends tend to interfere and break that equivalence. The safer decision is to relay that ambiguity down to the end-user...
  // - On macOS, we swap Cmd(Super) and Ctrl keys at the time of the io.AddKeyEvent() call.
  IM_GUI_MOD_NONE = 0,
  IM_GUI_MOD_CTRL = 1<<12, // Ctrl (non-macOS), Cmd (macOS)
  IM_GUI_MOD_SHIFT = 1<<13, // Shift
  IM_GUI_MOD_ALT = 1<<14, // Option/Menu
  IM_GUI_MOD_SUPER = 1<<15, // Windows/Super (non-macOS), Ctrl (macOS)
  IM_GUI_MOD_MASK = 0xF000, // 4-bits
  COUNT = NAMED_KEY_END, // Obsoleted in 1.91.5 because it was misleading (since named keys don't start at 0 anymore)
  IM_GUI_MOD_SHORTCUT = IM_GUI_MOD_CTRL, // Removed in 1.90.7, you can now simply use ImGuiMod_Ctrl
}

// Flags for Shortcut(), SetNextItemShortcut(),
// (and for upcoming extended versions of IsKeyPressed(), IsMouseClicked(), Shortcut(), SetKeyOwner(), SetItemKeyOwner() that are still in imgui_internal.h)
// Don't mistake with ImGuiInputTextFlags! (which is for ImGui::InputText() function)
constdef ImGuiInputFlags : inline CInt {
  NONE = 0,
  REPEAT = 1<<0, // Enable repeat. Return true on successive repeats. Default for legacy IsKeyPressed(). NOT Default for legacy IsMouseClicked(). MUST BE == 1.

  // Flags for Shortcut(), SetNextItemShortcut()
  // - Routing policies: RouteGlobal+OverActive >> RouteActive or RouteFocused (if owner is active item) >> RouteGlobal+OverFocused >> RouteFocused (if in focused window stack) >> RouteGlobal.
  // - Default policy is RouteFocused. Can select only 1 policy among all available.
  ROUTE_ACTIVE = 1<<10, // Route to active item only.
  ROUTE_FOCUSED = 1<<11, // Route to windows in the focus stack (DEFAULT). Deep-most focused window takes inputs. Active item takes inputs over deep-most focused window.
  ROUTE_GLOBAL = 1<<12, // Global route (unless a focused window or active item registered the route).
  ROUTE_ALWAYS = 1<<13, // Do not register route, poll keys directly.

  // - Routing options
  ROUTE_OVER_FOCUSED = 1<<14, // Option: global route: higher priority than focused route (unless active item in focused route).
  ROUTE_OVER_ACTIVE = 1<<15, // Option: global route: higher priority than active item. Unlikely you need to use that: will interfere with every active items, e.g. Ctrl+A registered by InputText will be overridden by this. May not be fully honored as user/internal code is likely to always assume they can access keys when active.
  ROUTE_UNLESS_BG_FOCUSED = 1<<16, // Option: global route: will not be applied if underlying background/void is focused (== no Dear ImGui windows are focused). Useful for overlay applications.
  ROUTE_FROM_ROOT_WINDOW = 1<<17, // Option: route evaluated from the point of view of root window rather than current window.

  // Flags for SetNextItemShortcut()
  TOOLTIP = 1<<18, // Automatically display a tooltip when hovering item [BETA] Unsure of right api (opt-in/opt-out)
}

// Configuration flags stored in io.ConfigFlags. Set by user/application.
// Note that nowadays most of our configuration options are in other ImGuiIO fields, e.g. io.ConfigWindowsMoveFromTitleBarOnly.
constdef ImGuiConfigFlags : inline CInt {
  NONE = 0,
  NAV_ENABLE_KEYBOARD = 1<<0, // Master keyboard navigation enable flag. Enable full Tabbing + directional arrows + Space/Enter to activate. Note: some features such as basic Tabbing and CtrL+Tab are enabled by regardless of this flag (and may be disabled via other means, see #4828, #9218).
  NAV_ENABLE_GAMEPAD = 1<<1, // Master gamepad navigation enable flag. Backend also needs to set ImGuiBackendFlags_HasGamepad.
  NO_MOUSE = 1<<4, // Instruct dear imgui to disable mouse inputs and interactions.
  NO_MOUSE_CURSOR_CHANGE = 1<<5, // Instruct backend to not alter mouse cursor shape and visibility. Use if the backend cursor changes are interfering with yours and you don't want to use SetMouseCursor() to change mouse cursor. You may want to honor requests from imgui by reading GetMouseCursor() yourself instead.
  NO_KEYBOARD = 1<<6, // Instruct dear imgui to disable keyboard inputs and interactions. This is done by ignoring keyboard events and clearing existing states.

  // [Unused] User storage (to allow your backend/engine to communicate to code that may be shared between multiple projects. Those flags are NOT used by core Dear ImGui)
  IS_SRGB = 1<<20, // Application is SRGB-aware.
  IS_TOUCH_SCREEN = 1<<21, // Application is using a touch screen instead of a mouse.
  NAV_ENABLE_SET_MOUSE_POS = 1<<2, // [moved/renamed in 1.91.4] -> use bool io.ConfigNavMoveSetMousePos
  NAV_NO_CAPTURE_KEYBOARD = 1<<3, // [moved/renamed in 1.91.4] -> use bool io.ConfigNavCaptureKeyboard
}

// Backend capabilities flags stored in io.BackendFlags. Set by imgui_impl_xxx or custom backend.
constdef ImGuiBackendFlags : inline CInt {
  NONE = 0,
  HAS_GAMEPAD = 1<<0, // Backend Platform supports gamepad and currently has one connected.
  HAS_MOUSE_CURSORS = 1<<1, // Backend Platform supports honoring GetMouseCursor() value to change the OS cursor shape.
  HAS_SET_MOUSE_POS = 1<<2, // Backend Platform supports io.WantSetMousePos requests to reposition the OS mouse position (only used if io.ConfigNavMoveSetMousePos is set).
  RENDERER_HAS_VTX_OFFSET = 1<<3, // Backend Renderer supports ImDrawCmd::VtxOffset. This enables output of large meshes (64K+ vertices) while still using 16-bit indices.
  RENDERER_HAS_TEXTURES = 1<<4, // Backend Renderer supports ImTextureData requests to create/update/destroy textures. This enables incremental texture updates and texture reloads. See https://github.com/ocornut/imgui/blob/master/docs/BACKENDS.md for instructions on how to upgrade your custom backend.
}

// Enumeration for PushStyleColor() / PopStyleColor()
constdef ImGuiCol : inline CInt {
  TEXT = 0,
  TEXT_DISABLED = 1,
  WINDOW_BG = 2, // Background of normal windows
  CHILD_BG = 3, // Background of child windows
  POPUP_BG = 4, // Background of popups, menus, tooltips windows
  BORDER = 5,
  BORDER_SHADOW = 6,
  FRAME_BG = 7, // Background of checkbox, radio button, plot, slider, text input
  FRAME_BG_HOVERED = 8,
  FRAME_BG_ACTIVE = 9,
  TITLE_BG = 10, // Title bar
  TITLE_BG_ACTIVE = 11, // Title bar when focused
  TITLE_BG_COLLAPSED = 12, // Title bar when collapsed
  MENU_BAR_BG = 13,
  SCROLLBAR_BG = 14,
  SCROLLBAR_GRAB = 15,
  SCROLLBAR_GRAB_HOVERED = 16,
  SCROLLBAR_GRAB_ACTIVE = 17,
  CHECK_MARK = 18, // Checkbox tick and RadioButton circle
  CHECKBOX_SELECTED_BG = 19, // Checkbox background when Selected, otherwise use FrameBg
  SLIDER_GRAB = 20,
  SLIDER_GRAB_ACTIVE = 21,
  BUTTON = 22,
  BUTTON_HOVERED = 23,
  BUTTON_ACTIVE = 24,
  HEADER = 25, // Header* colors are used for CollapsingHeader, TreeNode, Selectable, MenuItem
  HEADER_HOVERED = 26,
  HEADER_ACTIVE = 27,
  SEPARATOR = 28,
  SEPARATOR_HOVERED = 29,
  SEPARATOR_ACTIVE = 30,
  RESIZE_GRIP = 31, // Resize grip in lower-right and lower-left corners of windows.
  RESIZE_GRIP_HOVERED = 32,
  RESIZE_GRIP_ACTIVE = 33,
  INPUT_TEXT_CURSOR = 34, // InputText cursor/caret
  TAB_HOVERED = 35, // Tab background, when hovered
  TAB = 36, // Tab background, when tab-bar is focused & tab is unselected
  TAB_SELECTED = 37, // Tab background, when tab-bar is focused & tab is selected
  TAB_SELECTED_OVERLINE = 38, // Tab horizontal overline, when tab-bar is focused & tab is selected
  TAB_DIMMED = 39, // Tab background, when tab-bar is unfocused & tab is unselected
  TAB_DIMMED_SELECTED = 40, // Tab background, when tab-bar is unfocused & tab is selected
  TAB_DIMMED_SELECTED_OVERLINE = 41, //..horizontal overline, when tab-bar is unfocused & tab is selected
  PLOT_LINES = 42,
  PLOT_LINES_HOVERED = 43,
  PLOT_HISTOGRAM = 44,
  PLOT_HISTOGRAM_HOVERED = 45,
  TABLE_HEADER_BG = 46, // Table header background
  TABLE_BORDER_STRONG = 47, // Table outer and header borders (prefer using Alpha=1.0 here)
  TABLE_BORDER_LIGHT = 48, // Table inner borders (prefer using Alpha=1.0 here)
  TABLE_ROW_BG = 49, // Table row background (even rows)
  TABLE_ROW_BG_ALT = 50, // Table row background (odd rows)
  TEXT_LINK = 51, // Hyperlink color
  TEXT_SELECTED_BG = 52, // Selected text inside an InputText
  TREE_LINES = 53, // Tree node hierarchy outlines when using ImGuiTreeNodeFlags_DrawLines
  DRAG_DROP_TARGET = 54, // Rectangle border highlighting a drop target
  DRAG_DROP_TARGET_BG = 55, // Rectangle background highlighting a drop target
  UNSAVED_MARKER = 56, // Unsaved Document marker (in window title and tabs)
  NAV_CURSOR = 57, // Color of keyboard/gamepad navigation cursor/rectangle, when visible
  NAV_WINDOWING_HIGHLIGHT = 58, // Highlight window when using Ctrl+Tab
  NAV_WINDOWING_DIM_BG = 59, // Darken/colorize entire screen behind the Ctrl+Tab window list, when active
  MODAL_WINDOW_DIM_BG = 60, // Darken/colorize entire screen behind a modal window, when one is active
  COUNT = 61,
  TAB_ACTIVE = TAB_SELECTED, // [renamed in 1.90.9]
  TAB_UNFOCUSED = TAB_DIMMED, // [renamed in 1.90.9]
  TAB_UNFOCUSED_ACTIVE = TAB_DIMMED_SELECTED, // [renamed in 1.90.9]
  NAV_HIGHLIGHT = NAV_CURSOR, // [renamed in 1.91.4]
}

// Enumeration for PushStyleVar() / PopStyleVar() to temporarily modify the ImGuiStyle structure.
// - The enum only refers to fields of ImGuiStyle which makes sense to be pushed/popped inside UI code.
//   During initialization or between frames, feel free to just poke into ImGuiStyle directly.
// - Tip: Use your programming IDE navigation facilities on the names in the _second column_ below to find the actual members and their description.
//   - In Visual Studio: Ctrl+Comma ("Edit.GoToAll") can follow symbols inside comments, whereas Ctrl+F12 ("Edit.GoToImplementation") cannot.
//   - In Visual Studio w/ Visual Assist installed: Alt+G ("VAssistX.GoToImplementation") can also follow symbols inside comments.
//   - In VS Code, CLion, etc.: Ctrl+Click can follow symbols inside comments.
// - When changing this enum, you need to update the associated internal table GStyleVarInfo[] accordingly. This is where we link enum values to members offset/type.
constdef ImGuiStyleVar : inline CInt {
  // Enum name -------------------------- // Member in ImGuiStyle structure (see ImGuiStyle for descriptions)
  ALPHA = 0, // float     Alpha
  DISABLED_ALPHA = 1, // float     DisabledAlpha
  WINDOW_PADDING = 2, // ImVec2    WindowPadding
  WINDOW_ROUNDING = 3, // float     WindowRounding
  WINDOW_BORDER_SIZE = 4, // float     WindowBorderSize
  WINDOW_MIN_SIZE = 5, // ImVec2    WindowMinSize
  WINDOW_TITLE_ALIGN = 6, // ImVec2    WindowTitleAlign
  CHILD_ROUNDING = 7, // float     ChildRounding
  CHILD_BORDER_SIZE = 8, // float     ChildBorderSize
  POPUP_ROUNDING = 9, // float     PopupRounding
  POPUP_BORDER_SIZE = 10, // float     PopupBorderSize
  FRAME_PADDING = 11, // ImVec2    FramePadding
  FRAME_ROUNDING = 12, // float     FrameRounding
  FRAME_BORDER_SIZE = 13, // float     FrameBorderSize
  ITEM_SPACING = 14, // ImVec2    ItemSpacing
  ITEM_INNER_SPACING = 15, // ImVec2    ItemInnerSpacing
  INDENT_SPACING = 16, // float     IndentSpacing
  CELL_PADDING = 17, // ImVec2    CellPadding
  SCROLLBAR_SIZE = 18, // float     ScrollbarSize
  SCROLLBAR_ROUNDING = 19, // float     ScrollbarRounding
  SCROLLBAR_PADDING = 20, // float     ScrollbarPadding
  GRAB_MIN_SIZE = 21, // float     GrabMinSize
  GRAB_ROUNDING = 22, // float     GrabRounding
  IMAGE_ROUNDING = 23, // float     ImageRounding
  IMAGE_BORDER_SIZE = 24, // float     ImageBorderSize
  TAB_ROUNDING = 25, // float     TabRounding
  TAB_BORDER_SIZE = 26, // float     TabBorderSize
  TAB_MIN_WIDTH_BASE = 27, // float     TabMinWidthBase
  TAB_MIN_WIDTH_SHRINK = 28, // float     TabMinWidthShrink
  TAB_BAR_BORDER_SIZE = 29, // float     TabBarBorderSize
  TAB_BAR_OVERLINE_SIZE = 30, // float     TabBarOverlineSize
  TABLE_ANGLED_HEADERS_ANGLE = 31, // float     TableAngledHeadersAngle
  TABLE_ANGLED_HEADERS_TEXT_ALIGN = 32, // ImVec2  TableAngledHeadersTextAlign
  TREE_LINES_SIZE = 33, // float     TreeLinesSize
  TREE_LINES_ROUNDING = 34, // float     TreeLinesRounding
  DRAG_DROP_TARGET_ROUNDING = 35, // float     DragDropTargetRounding
  BUTTON_TEXT_ALIGN = 36, // ImVec2    ButtonTextAlign
  SELECTABLE_TEXT_ALIGN = 37, // ImVec2    SelectableTextAlign
  SEPARATOR_SIZE = 38, // float     SeparatorSize
  SEPARATOR_TEXT_BORDER_SIZE = 39, // float     SeparatorTextBorderSize
  SEPARATOR_TEXT_ALIGN = 40, // ImVec2    SeparatorTextAlign
  SEPARATOR_TEXT_PADDING = 41, // ImVec2    SeparatorTextPadding
  COUNT = 42,
}

// Flags for InvisibleButton() [extended in imgui_internal.h]
constdef ImGuiButtonFlags : inline CInt {
  NONE = 0,
  MOUSE_BUTTON_LEFT = 1<<0, // React on left mouse button (default)
  MOUSE_BUTTON_RIGHT = 1<<1, // React on right mouse button
  MOUSE_BUTTON_MIDDLE = 1<<2, // React on center mouse button
  MOUSE_BUTTON_MASK = MOUSE_BUTTON_LEFT | MOUSE_BUTTON_RIGHT | MOUSE_BUTTON_MIDDLE, // [Internal]
  ENABLE_NAV = 1<<3, // InvisibleButton(): do not disable navigation/tabbing. Otherwise disabled by default.
  ALLOW_OVERLAP = 1<<12, // Hit testing will allow subsequent widgets to overlap this one. Require previous frame HoveredId to match before being usable. Shortcut to calling SetNextItemAllowOverlap().
}

// Flags for ColorEdit3() / ColorEdit4() / ColorPicker3() / ColorPicker4() / ColorButton()
constdef ImGuiColorEditFlags : inline CInt {
  NONE = 0,
  NO_ALPHA = 1<<1, //              // ColorEdit, ColorPicker, ColorButton: ignore Alpha component (will only read 3 components from the input pointer).
  NO_PICKER = 1<<2, //              // ColorEdit: disable picker when clicking on color square.
  NO_OPTIONS = 1<<3, //              // ColorEdit: disable toggling options menu when right-clicking on inputs/small preview.
  NO_SMALL_PREVIEW = 1<<4, //              // ColorEdit, ColorPicker: disable color square preview next to the inputs. (e.g. to show only the inputs)
  NO_INPUTS = 1<<5, //              // ColorEdit, ColorPicker: disable inputs sliders/text widgets (e.g. to show only the small preview color square).
  NO_TOOLTIP = 1<<6, //              // ColorEdit, ColorPicker, ColorButton: disable tooltip when hovering the preview.
  NO_LABEL = 1<<7, //              // ColorEdit, ColorPicker: disable display of inline text label (the label is still forwarded to the tooltip and picker).
  NO_SIDE_PREVIEW = 1<<8, //              // ColorPicker: disable bigger color preview on right side of the picker, use small color square preview instead.
  NO_DRAG_DROP = 1<<9, //              // ColorEdit: disable drag and drop target/source. ColorButton: disable drag and drop source.
  NO_BORDER = 1<<10, //              // ColorButton: disable border (which is enforced by default)
  NO_COLOR_MARKERS = 1<<11, //              // ColorEdit: disable rendering R/G/B/A color marker. May also be disabled globally by setting style.ColorMarkerSize = 0.

  // Alpha preview
  // - Prior to 1.91.8 (2025/01/21): alpha was made opaque in the preview by default using old name ImGuiColorEditFlags_AlphaPreview.
  // - We now display the preview as transparent by default. You can use ImGuiColorEditFlags_AlphaOpaque to use old behavior.
  // - The new flags may be combined better and allow finer controls.
  ALPHA_OPAQUE = 1<<12, //              // ColorEdit, ColorPicker, ColorButton: disable alpha in the preview,. Contrary to _NoAlpha it may still be edited when calling ColorEdit4()/ColorPicker4(). For ColorButton() this does the same as _NoAlpha.
  ALPHA_NO_BG = 1<<13, //              // ColorEdit, ColorPicker, ColorButton: disable rendering a checkerboard background behind transparent color.
  ALPHA_PREVIEW_HALF = 1<<14, //              // ColorEdit, ColorPicker, ColorButton: display half opaque / half transparent preview.

  // User Options (right-click on widget to change some of them).
  ALPHA_BAR = 1<<18, //              // ColorEdit, ColorPicker: show vertical alpha bar/gradient in picker.
  HDR = 1<<19, //              // (WIP) ColorEdit: Currently only disable 0.0f..1.0f limits in RGBA edition (note: you probably want to use ImGuiColorEditFlags_Float flag as well).
  DISPLAY_RGB = 1<<20, // [Display]    // ColorEdit: override _display_ type among RGB/HSV/Hex. ColorPicker: select any combination using one or more of RGB/HSV/Hex.
  DISPLAY_HSV = 1<<21, // [Display]    // "
  DISPLAY_HEX = 1<<22, // [Display]    // "
  UINT8 = 1<<23, // [DataType]   // ColorEdit, ColorPicker, ColorButton: _display_ values formatted as 0..255.
  FLOAT = 1<<24, // [DataType]   // ColorEdit, ColorPicker, ColorButton: _display_ values formatted as 0.0f..1.0f floats instead of 0..255 integers. No round-trip of value via integers.
  PICKER_HUE_BAR = 1<<25, // [Picker]     // ColorPicker: bar for Hue, rectangle for Sat/Value.
  PICKER_HUE_WHEEL = 1<<26, // [Picker]     // ColorPicker: wheel for Hue, triangle for Sat/Value.
  INPUT_RGB = 1<<27, // [Input]      // ColorEdit, ColorPicker: input and output data in RGB format.
  INPUT_HSV = 1<<28, // [Input]      // ColorEdit, ColorPicker: input and output data in HSV format.

  // Defaults Options. You can set application defaults using SetColorEditOptions(). The intent is that you probably don't want to
  // override them in most of your calls. Let the user choose via the option menu and/or call SetColorEditOptions() once during startup.
  DEFAULT_OPTIONS = UINT8 | DISPLAY_RGB | INPUT_RGB | PICKER_HUE_BAR,

  // [Internal] Masks
  ALPHA_MASK = NO_ALPHA | ALPHA_OPAQUE | ALPHA_NO_BG | ALPHA_PREVIEW_HALF,
  DISPLAY_MASK = DISPLAY_RGB | DISPLAY_HSV | DISPLAY_HEX,
  DATA_TYPE_MASK = UINT8 | FLOAT,
  PICKER_MASK = PICKER_HUE_WHEEL | PICKER_HUE_BAR,
  INPUT_MASK = INPUT_RGB | INPUT_HSV,
  ALPHA_PREVIEW = 0, // Removed in 1.91.8. This is the default now. Will display a checkerboard unless ImGuiColorEditFlags_AlphaNoBg is set.
}

// Flags for DragFloat(), DragInt(), SliderFloat(), SliderInt() etc.
// We use the same sets of flags for DragXXX() and SliderXXX() functions as the features are the same and it makes it easier to swap them.
// (Those are per-item flags. There is shared behavior flag too: ImGuiIO: io.ConfigDragClickToInputText)
constdef ImGuiSliderFlags : inline CInt {
  NONE = 0,
  LOGARITHMIC = 1<<5, // Make the widget logarithmic (linear otherwise). Consider using ImGuiSliderFlags_NoRoundToFormat with this if using a format-string with small amount of digits.
  NO_ROUND_TO_FORMAT = 1<<6, // Disable rounding underlying value to match precision of the display format string (e.g. %.3f values are rounded to those 3 digits).
  NO_INPUT = 1<<7, // Disable Ctrl+Click or Enter key allowing to input text directly into the widget.
  WRAP_AROUND = 1<<8, // Enable wrapping around from max to min and from min to max. Only supported by DragXXX() functions for now.
  CLAMP_ON_INPUT = 1<<9, // Clamp value to min/max bounds when input manually with Ctrl+Click. By default Ctrl+Click allows going out of bounds.
  CLAMP_ZERO_RANGE = 1<<10, // Clamp even if min==max==0.0f. Otherwise due to legacy reason DragXXX functions don't clamp with those values. When your clamping limits are dynamic you almost always want to use it.
  NO_SPEED_TWEAKS = 1<<11, // Disable keyboard modifiers altering tweak speed. Useful if you want to alter tweak speed yourself based on your own logic.
  COLOR_MARKERS = 1<<12, // DragScalarN(), SliderScalarN(): Draw R/G/B/A color markers on each component.
  ALWAYS_CLAMP = CLAMP_ON_INPUT | CLAMP_ZERO_RANGE,
  INVALID_MASK = 0x7000000F, // [Internal] We treat using those bits as being potentially a 'float power' argument from legacy API (obsoleted 2020-08) that has got miscast to this enum, and will trigger an assert if needed.
}

// Identify a mouse button.
// Those values are guaranteed to be stable and we frequently use 0/1 directly. Named enums provided for convenience.
constdef ImGuiMouseButton : inline CInt {
  LEFT = 0,
  RIGHT = 1,
  MIDDLE = 2,
  COUNT = 5,
}

// Enumeration for GetMouseCursor()
// User code may request backend to display given cursor by calling SetMouseCursor(), which is why we have some cursors that are marked unused here
constdef ImGuiMouseCursor : inline CInt {
  NONE = -1,
  ARROW = 0,
  TEXT_INPUT = 1, // When hovering over InputText, etc.
  RESIZE_ALL = 2, // (Unused by Dear ImGui functions)
  RESIZE_NS = 3, // When hovering over a horizontal border
  RESIZE_EW = 4, // When hovering over a vertical border or a column
  RESIZE_NESW = 5, // When hovering over the bottom-left corner of a window
  RESIZE_NWSE = 6, // When hovering over the bottom-right corner of a window
  HAND = 7, // (Unused by Dear ImGui functions. Use for e.g. hyperlinks)
  WAIT = 8, // When waiting for something to process/load.
  PROGRESS = 9, // When waiting for something to process/load, but application is still interactive.
  NOT_ALLOWED = 10, // When hovering something with disallowed interaction. Usually a crossed circle.
  COUNT = 11,
}

// Enumeration for AddMouseSourceEvent() actual source of Mouse Input data.
// Historically we use "Mouse" terminology everywhere to indicate pointer data, e.g. MousePos, IsMousePressed(), io.AddMousePosEvent()
// But that "Mouse" data can come from different source which occasionally may be useful for application to know about.
// You can submit a change of pointer type using io.AddMouseSourceEvent().
constdef ImGuiMouseSource : inline CInt {
  MOUSE = 0, // Input is coming from an actual mouse.
  TOUCH_SCREEN = 1, // Input is coming from a touch screen (no hovering prior to initial press, less precise initial press aiming, dual-axis wheeling possible).
  PEN = 2, // Input is coming from a pressure/magnetic pen (often used in conjunction with high-sampling rates).
  COUNT = 3,
}

// Enumeration for ImGui::SetNextWindow***(), SetWindow***(), SetNextItem***() functions
// Represent a condition.
// Important: Treat as a regular enum! Do NOT combine multiple values using binary operators! All the functions above treat 0 as a shortcut to ImGuiCond_Always.
constdef ImGuiCond : inline CInt {
  NONE = 0, // No condition (always set the variable), same as _Always
  ALWAYS = 1<<0, // No condition (always set the variable), same as _None
  ONCE = 1<<1, // Set the variable once per runtime session (only the first call will succeed)
  FIRST_USE_EVER = 1<<2, // Set the variable if the object/window has no persistently saved data (no entry in .ini file)
  APPEARING = 1<<3, // Set the variable if the object/window is appearing after being hidden/inactive (or the first time)
}

// Flags for ImGui::BeginTable()
// - Important! Sizing policies have complex and subtle side effects, much more so than you would expect.
//   Read comments/demos carefully + experiment with live demos to get acquainted with them.
// - The DEFAULT sizing policies are:
//    - Default to ImGuiTableFlags_SizingFixedFit    if ScrollX is on, or if host window has ImGuiWindowFlags_AlwaysAutoResize.
//    - Default to ImGuiTableFlags_SizingStretchSame if ScrollX is off.
// - When ScrollX is off:
//    - Table defaults to ImGuiTableFlags_SizingStretchSame -> all Columns defaults to ImGuiTableColumnFlags_WidthStretch with same weight.
//    - Columns sizing policy allowed: Stretch (default), Fixed/Auto.
//    - Fixed Columns (if any) will generally obtain their requested width (unless the table cannot fit them all).
//    - Stretch Columns will share the remaining width according to their respective weight.
//    - Mixed Fixed/Stretch columns is possible but has various side-effects on resizing behaviors.
//      The typical use of mixing sizing policies is: any number of LEADING Fixed columns, followed by one or two TRAILING Stretch columns.
//      (this is because the visible order of columns have subtle but necessary effects on how they react to manual resizing).
// - When ScrollX is on:
//    - Table defaults to ImGuiTableFlags_SizingFixedFit -> all Columns defaults to ImGuiTableColumnFlags_WidthFixed
//    - Columns sizing policy allowed: Fixed/Auto mostly.
//    - Fixed Columns can be enlarged as needed. Table will show a horizontal scrollbar if needed.
//    - When using auto-resizing (non-resizable) fixed columns, querying the content width to use item right-alignment e.g. SetNextItemWidth(-FLT_MIN) doesn't make sense, would create a feedback loop.
//    - Using Stretch columns OFTEN DOES NOT MAKE SENSE if ScrollX is on, UNLESS you have specified a value for 'inner_width' in BeginTable().
//      If you specify a value for 'inner_width' then effectively the scrolling space is known and Stretch or mixed Fixed/Stretch columns become meaningful again.
// - Read on documentation at the top of imgui_tables.cpp for details.
constdef ImGuiTableFlags : inline CInt {
  // Features
  NONE = 0,
  RESIZABLE = 1<<0, // Enable resizing columns.
  REORDERABLE = 1<<1, // Enable reordering columns in header row. (Need calling TableSetupColumn() + TableHeadersRow() to display headers, or using ImGuiTableFlags_ContextMenuInBody to access context-menu without headers).
  HIDEABLE = 1<<2, // Enable hiding/disabling columns in context menu.
  SORTABLE = 1<<3, // Enable sorting. Call TableGetSortSpecs() to obtain sort specs. Also see ImGuiTableFlags_SortMulti and ImGuiTableFlags_SortTristate.
  NO_SAVED_SETTINGS = 1<<4, // Disable persisting columns order, width, visibility and sort settings in the .ini file.
  CONTEXT_MENU_IN_BODY = 1<<5, // Right-click on columns body/contents will also display table context menu. By default it is available in TableHeadersRow().

  // Decorations
  ROW_BG = 1<<6, // Set each RowBg color with ImGuiCol_TableRowBg or ImGuiCol_TableRowBgAlt (equivalent of calling TableSetBgColor with ImGuiTableBgFlags_RowBg0 on each row manually)
  BORDERS_INNER_H = 1<<7, // Draw horizontal borders between rows.
  BORDERS_OUTER_H = 1<<8, // Draw horizontal borders at the top and bottom.
  BORDERS_INNER_V = 1<<9, // Draw vertical borders between columns.
  BORDERS_OUTER_V = 1<<10, // Draw vertical borders on the left and right sides.
  BORDERS_H = BORDERS_INNER_H | BORDERS_OUTER_H, // Draw horizontal borders.
  BORDERS_V = BORDERS_INNER_V | BORDERS_OUTER_V, // Draw vertical borders.
  BORDERS_INNER = BORDERS_INNER_V | BORDERS_INNER_H, // Draw inner borders.
  BORDERS_OUTER = BORDERS_OUTER_V | BORDERS_OUTER_H, // Draw outer borders.
  BORDERS = BORDERS_INNER | BORDERS_OUTER, // Draw all borders.
  NO_BORDERS_IN_BODY = 1<<11, // [ALPHA] Disable vertical borders in columns Body (borders will always appear in Headers). -> May move to style
  NO_BORDERS_IN_BODY_UNTIL_RESIZE = 1<<12, // [ALPHA] Disable vertical borders in columns Body until hovered for resize (borders will always appear in Headers). -> May move to style

  // Sizing Policy (read above for defaults)
  SIZING_FIXED_FIT = 1<<13, // Columns default to _WidthFixed or _WidthAuto (if resizable or not resizable), matching contents width.
  SIZING_FIXED_SAME = 2<<13, // Columns default to _WidthFixed or _WidthAuto (if resizable or not resizable), matching the maximum contents width of all columns. Implicitly enable ImGuiTableFlags_NoKeepColumnsVisible.
  SIZING_STRETCH_PROP = 3<<13, // Columns default to _WidthStretch with default weights proportional to each columns contents widths.
  SIZING_STRETCH_SAME = 4<<13, // Columns default to _WidthStretch with default weights all equal, unless overridden by TableSetupColumn().

  // Sizing Extra Options
  NO_HOST_EXTEND_X = 1<<16, // Make outer width auto-fit to columns, overriding outer_size.x value. Only available when ScrollX/ScrollY are disabled and Stretch columns are not used.
  NO_HOST_EXTEND_Y = 1<<17, // Make outer height stop exactly at outer_size.y (prevent auto-extending table past the limit). Only available when ScrollX/ScrollY are disabled. Data below the limit will be clipped and not visible.
  NO_KEEP_COLUMNS_VISIBLE = 1<<18, // Disable keeping column always minimally visible when ScrollX is off and table gets too small. Not recommended if columns are resizable.
  PRECISE_WIDTHS = 1<<19, // Disable distributing remainder width to stretched columns (width allocation on a 100-wide table with 3 columns: Without this flag: 33,33,34. With this flag: 33,33,33). With larger number of columns, resizing will appear to be less smooth.

  // Clipping
  NO_CLIP = 1<<20, // Disable clipping rectangle for every individual columns (reduce draw command count, items will be able to overflow into other columns). Generally incompatible with TableSetupScrollFreeze().

  // Padding
  PAD_OUTER_X = 1<<21, // Default if BordersOuterV is on. Enable outermost padding. Generally desirable if you have headers.
  NO_PAD_OUTER_X = 1<<22, // Default if BordersOuterV is off. Disable outermost padding.
  NO_PAD_INNER_X = 1<<23, // Disable inner padding between columns (double inner padding if BordersOuterV is on, single inner padding if BordersOuterV is off).

  // Scrolling
  SCROLL_X = 1<<24, // Enable horizontal scrolling. Require 'outer_size' parameter of BeginTable() to specify the container size. Changes default sizing policy. Because this creates a child window, ScrollY is currently generally recommended when using ScrollX.
  SCROLL_Y = 1<<25, // Enable vertical scrolling. Require 'outer_size' parameter of BeginTable() to specify the container size.

  // Sorting
  SORT_MULTI = 1<<26, // Hold shift when clicking headers to sort on multiple column. TableGetSortSpecs() may return specs where (SpecsCount > 1).
  SORT_TRISTATE = 1<<27, // Allow no sorting, disable default sorting. TableGetSortSpecs() may return specs where (SpecsCount == 0).

  // Miscellaneous
  HIGHLIGHT_HOVERED_COLUMN = 1<<28, // Highlight column headers when hovered (may evolve into a fuller highlight)

  // [Internal] Combinations and masks
  SIZING_MASK = SIZING_FIXED_FIT | SIZING_FIXED_SAME | SIZING_STRETCH_PROP | SIZING_STRETCH_SAME,
}

// Flags for ImGui::TableSetupColumn()
constdef ImGuiTableColumnFlags : inline CInt {
  // Input configuration flags
  NONE = 0,
  DISABLED = 1<<0, // Overriding/master disable flag: hide column, won't show in context menu (unlike calling TableSetColumnEnabled() which manipulates the user accessible state)
  DEFAULT_HIDE = 1<<1, // Default as a hidden/disabled column.
  DEFAULT_SORT = 1<<2, // Default as a sorting column.
  WIDTH_STRETCH = 1<<3, // Column will stretch. Preferable with horizontal scrolling disabled (default if table sizing policy is _SizingStretchSame or _SizingStretchProp).
  WIDTH_FIXED = 1<<4, // Column will not stretch. Preferable with horizontal scrolling enabled (default if table sizing policy is _SizingFixedFit and table is resizable).
  NO_RESIZE = 1<<5, // Disable manual resizing.
  NO_REORDER = 1<<6, // Disable manual reordering this column, this will also prevent other columns from crossing over this column.
  NO_HIDE = 1<<7, // Disable ability to hide/disable this column.
  NO_CLIP = 1<<8, // Disable clipping for this column (all NoClip columns will render in a same draw command).
  NO_SORT = 1<<9, // Disable ability to sort on this field (even if ImGuiTableFlags_Sortable is set on the table).
  NO_SORT_ASCENDING = 1<<10, // Disable ability to sort in the ascending direction.
  NO_SORT_DESCENDING = 1<<11, // Disable ability to sort in the descending direction.
  NO_HEADER_LABEL = 1<<12, // TableHeadersRow() will submit an empty label for this column. Convenient for some small columns. Name will still appear in context menu or in angled headers. You may append into this cell by calling TableSetColumnIndex() right after the TableHeadersRow() call.
  NO_HEADER_WIDTH = 1<<13, // Disable header text width contribution to automatic column width.
  PREFER_SORT_ASCENDING = 1<<14, // Make the initial sort direction Ascending when first sorting on this column (default).
  PREFER_SORT_DESCENDING = 1<<15, // Make the initial sort direction Descending when first sorting on this column.
  INDENT_ENABLE = 1<<16, // Use current Indent value when entering cell (default for column 0).
  INDENT_DISABLE = 1<<17, // Ignore current Indent value when entering cell (default for columns > 0). Indentation changes _within_ the cell will still be honored.
  ANGLED_HEADER = 1<<18, // TableHeadersRow() will submit an angled header row for this column. Note this will add an extra row.

  // Output status flags, read-only via TableGetColumnFlags()
  IS_ENABLED = 1<<24, // Status: is enabled == not hidden by user/api (referred to as "Hide" in _DefaultHide and _NoHide) flags.
  IS_VISIBLE = 1<<25, // Status: is visible == is enabled AND not clipped by scrolling.
  IS_SORTED = 1<<26, // Status: is currently part of the sort specs
  IS_HOVERED = 1<<27, // Status: is hovered by mouse

  // [Internal] Combinations and masks
  WIDTH_MASK = WIDTH_STRETCH | WIDTH_FIXED,
  INDENT_MASK = INDENT_ENABLE | INDENT_DISABLE,
  STATUS_MASK = IS_ENABLED | IS_VISIBLE | IS_SORTED | IS_HOVERED,
  NO_DIRECT_RESIZE = 1<<30, // [Internal] Disable user resizing this column directly (it may however we resized indirectly from its left edge)
}

// Flags for ImGui::TableNextRow()
constdef ImGuiTableRowFlags : inline CInt {
  NONE = 0,
  HEADERS = 1<<0, // Identify header row (set default background color + width of its contents accounted differently for auto column width)
}

// Enum for ImGui::TableSetBgColor()
// Background colors are rendering in 3 layers:
//  - Layer 0: draw with RowBg0 color if set, otherwise draw with ColumnBg0 if set.
//  - Layer 1: draw with RowBg1 color if set, otherwise draw with ColumnBg1 if set.
//  - Layer 2: draw with CellBg color if set.
// The purpose of the two row/columns layers is to let you decide if a background color change should override or blend with the existing color.
// When using ImGuiTableFlags_RowBg on the table, each row has the RowBg0 color automatically set for odd/even rows.
// If you set the color of RowBg0 target, your color will override the existing RowBg0 color.
// If you set the color of RowBg1 or ColumnBg1 target, your color will blend over the RowBg0 color.
constdef ImGuiTableBgTarget : inline CInt {
  NONE = 0,
  ROW_BG0 = 1, // Set row background color 0 (generally used for background, automatically set when ImGuiTableFlags_RowBg is used)
  ROW_BG1 = 2, // Set row background color 1 (generally used for selection marking)
  CELL_BG = 3, // Set cell background color (top-most color)
}

// Flags for ImGuiListClipper (currently not fully exposed in function calls: a future refactor will likely add this to ImGuiListClipper::Begin function equivalent)
constdef ImGuiListClipperFlags : inline CInt {
  NONE = 0,
  NO_SET_TABLE_ROW_COUNTERS = 1<<0, // [Internal] Disabled modifying table row counters. Avoid assumption that 1 clipper item == 1 table row.
}

// Flags for BeginMultiSelect()
constdef ImGuiMultiSelectFlags : inline CInt {
  NONE = 0,
  SINGLE_SELECT = 1<<0, // Disable selecting more than one item. This is available to allow single-selection code to share same code/logic if desired. It essentially disables the main purpose of BeginMultiSelect() tho!
  NO_SELECT_ALL = 1<<1, // Disable Ctrl+A shortcut to select all.
  NO_RANGE_SELECT = 1<<2, // Disable Shift+selection mouse/keyboard support (useful for unordered 2D selection). With BoxSelect is also ensure contiguous SetRange requests are not combined into one. This allows not handling interpolation in SetRange requests.
  NO_AUTO_SELECT = 1<<3, // Disable selecting items when navigating (useful for e.g. supporting range-select in a list of checkboxes).
  NO_AUTO_CLEAR = 1<<4, // Disable clearing selection when navigating or selecting another one (generally used with ImGuiMultiSelectFlags_NoAutoSelect. useful for e.g. supporting range-select in a list of checkboxes).
  NO_AUTO_CLEAR_ON_RESELECT = 1<<5, // Disable clearing selection when clicking/selecting an already selected item.
  BOX_SELECT1D = 1<<6, // Enable box-selection with same width and same x pos items (e.g. full row Selectable()). Box-selection works better with little bit of spacing between items hit-box in order to be able to aim at empty space.
  BOX_SELECT2D = 1<<7, // Enable box-selection with varying width or varying x pos items support (e.g. different width labels, or 2D layout/grid). This is slower: alters clipping logic so that e.g. horizontal movements will update selection of normally clipped items.
  BOX_SELECT_NO_SCROLL = 1<<8, // Disable scrolling when box-selecting and moving mouse near edges of scope.
  CLEAR_ON_ESCAPE = 1<<9, // Clear selection when pressing Escape while scope is focused.
  CLEAR_ON_CLICK_VOID = 1<<10, // Clear selection when clicking on empty location within scope.
  SCOPE_WINDOW = 1<<11, // Scope for _BoxSelect and _ClearOnClickVoid is whole window (Default). Use if BeginMultiSelect() covers a whole window or used a single time in same window.
  SCOPE_RECT = 1<<12, // Scope for _BoxSelect and _ClearOnClickVoid is rectangle encompassing BeginMultiSelect()/EndMultiSelect(). Use if BeginMultiSelect() is called multiple times in same window.
  SELECT_ON_AUTO = 1<<13, // Apply selection on mouse down when clicking on unselected item, on mouse up when clicking on selected item. (Default)
  SELECT_ON_CLICK_ALWAYS = 1<<14, // Apply selection on mouse down when clicking on any items. Prevents Drag and Drop from being used on multiple-selection, but allows e.g. BoxSelect to always reselect even when clicking inside an existing selection. (Excel style behavior)
  SELECT_ON_CLICK_RELEASE = 1<<15, // Apply selection on mouse release when clicking an unselected item. Allow dragging an unselected item without altering selection.

  //ImGuiMultiSelectFlags_RangeSelect2d       = 1 << 15,  // Shift+Selection uses 2d geometry instead of linear sequence, so possible to use Shift+up/down to select vertically in grid. Analogous to what BoxSelect does.
  NAV_WRAP_X = 1<<16, // [Temporary] Enable navigation wrapping on X axis. Provided as a convenience because we don't have a design for the general Nav API for this yet. When the more general feature be public we may obsolete this flag in favor of new one.
  NO_SELECT_ON_RIGHT_CLICK = 1<<17, // Disable default right-click processing, which selects item on mouse down, and is designed for context-menus.
  SELECT_ON_MASK = SELECT_ON_AUTO | SELECT_ON_CLICK_ALWAYS | SELECT_ON_CLICK_RELEASE,
  SELECT_ON_CLICK = SELECT_ON_AUTO, // RENAMED in 1.92.6
}

// Selection request type
constdef ImGuiSelectionRequestType {
  NONE = 0,
  SET_ALL = 1, // Request app to clear selection (if Selected==false) or select all items (if Selected==true). We cannot set RangeFirstItem/RangeLastItem as its contents is entirely up to user (not necessarily an index)
  SET_RANGE = 2, // Request app to select/unselect [RangeFirstItem..RangeLastItem] items (inclusive) based on value of Selected. Only EndMultiSelect() request this, app code can read after BeginMultiSelect() and it will always be false.
}

// Flags for ImDrawList functions
constdef ImDrawFlags : inline CInt {
  NONE = 0,
  ROUND_CORNERS_TOP_LEFT = 1<<4, // AddRect(), AddRectFilled(), PathRect(): enable rounding top-left corner only (when rounding > 0.0f, we default to all corners). Was 0x01.
  ROUND_CORNERS_TOP_RIGHT = 1<<5, // AddRect(), AddRectFilled(), PathRect(): enable rounding top-right corner only (when rounding > 0.0f, we default to all corners). Was 0x02.
  ROUND_CORNERS_BOTTOM_LEFT = 1<<6, // AddRect(), AddRectFilled(), PathRect(): enable rounding bottom-left corner only (when rounding > 0.0f, we default to all corners). Was 0x04.
  ROUND_CORNERS_BOTTOM_RIGHT = 1<<7, // AddRect(), AddRectFilled(), PathRect(): enable rounding bottom-right corner only (when rounding > 0.0f, we default to all corners). Wax 0x08.
  ROUND_CORNERS_NONE = 1<<8, // AddRect(), AddRectFilled(), PathRect(): disable rounding on all corners (when rounding > 0.0f). This is NOT zero, NOT an implicit flag!
  CLOSED = 1<<9, // PathStroke(), AddPolyline(): specify that shape should be closed (Important: this is always == 1 for legacy reason)
  ROUND_CORNERS_TOP = ROUND_CORNERS_TOP_LEFT | ROUND_CORNERS_TOP_RIGHT,
  ROUND_CORNERS_BOTTOM = ROUND_CORNERS_BOTTOM_LEFT | ROUND_CORNERS_BOTTOM_RIGHT,
  ROUND_CORNERS_LEFT = ROUND_CORNERS_BOTTOM_LEFT | ROUND_CORNERS_TOP_LEFT,
  ROUND_CORNERS_RIGHT = ROUND_CORNERS_BOTTOM_RIGHT | ROUND_CORNERS_TOP_RIGHT,
  ROUND_CORNERS_ALL = ROUND_CORNERS_TOP_LEFT | ROUND_CORNERS_TOP_RIGHT | ROUND_CORNERS_BOTTOM_LEFT | ROUND_CORNERS_BOTTOM_RIGHT,
  ROUND_CORNERS_DEFAULT = ROUND_CORNERS_ALL, // Default to ALL corners if none of the _RoundCornersXX flags are specified.
  ROUND_CORNERS_MASK = ROUND_CORNERS_ALL | ROUND_CORNERS_NONE,
  INVALID_MASK = (ImDrawFlags)0x8000000F,
}

// Flags for ImDrawList instance. Those are set automatically by ImGui:: functions from ImGuiIO settings, and generally not manipulated directly.
// It is however possible to temporarily alter flags between calls to ImDrawList:: functions.
constdef ImDrawListFlags : inline CInt {
  NONE = 0,
  ANTI_ALIASED_LINES = 1<<0, // Enable anti-aliased lines/borders (*2 the number of triangles for 1.0f wide line or lines thin enough to be drawn using textures, otherwise *3 the number of triangles)
  ANTI_ALIASED_LINES_USE_TEX = 1<<1, // Enable anti-aliased lines/borders using textures when possible. Require backend to render with bilinear filtering (NOT point/nearest filtering).
  ANTI_ALIASED_FILL = 1<<2, // Enable anti-aliased edge around filled shapes (rounded rectangles, circles).
  ALLOW_VTX_OFFSET = 1<<3, // Can emit 'VtxOffset > 0' to allow large meshes. Set when 'ImGuiBackendFlags_RendererHasVtxOffset' is enabled.
}

// Most standard backends only support RGBA32 but we provide a single channel option for low-resource/embedded systems.
constdef ImTextureFormat {
  RGBA32 = 0, // 4 components per pixel, each is unsigned 8-bit. Total size = TexWidth * TexHeight * 4
  ALPHA8 = 1, // 1 component per pixel, each is unsigned 8-bit. Total size = TexWidth * TexHeight
}

// Status of a texture to communicate with Renderer Backend.
constdef ImTextureStatus {
  OK = 0,
  DESTROYED = 1, // Backend destroyed the texture.
  WANT_CREATE = 2, // Requesting backend to create the texture. Set status OK when done.
  WANT_UPDATES = 3, // Requesting backend to update specific blocks of pixels (write to texture portions which have never been used before). Set status OK when done.
  WANT_DESTROY = 4, // Requesting backend to destroy the texture. Set status to Destroyed when done.
}

// Flags for ImFontAtlas build
constdef ImFontAtlasFlags : inline CInt {
  NONE = 0,
  NO_POWER_OF_TWO_HEIGHT = 1<<0, // Don't round the height to next power of two
  NO_MOUSE_CURSORS = 1<<1, // Don't build software mouse cursors into the atlas (save a little texture memory)
  NO_BAKED_LINES = 1<<2, // Don't build thick line textures into the atlas (save a little texture memory, allow support for point/nearest filtering). The AntiAliasedLinesUseTex features uses them, otherwise they will be rendered using polygons (more expensive for CPU/GPU).
}

// Font flags
// (in future versions as we redesign font loading API, this will become more important and better documented. for now please consider this as internal/advanced use)
constdef ImFontFlags : inline CInt {
  NONE = 0,
  NO_LOAD_ERROR = 1<<1, // Disable throwing an error/assert when calling AddFontXXX() with missing file/data. Calling code is expected to check AddFontXXX() return value.
  NO_LOAD_GLYPHS = 1<<2, // [Internal] Disable loading new glyphs.
  LOCK_BAKED_SIZES = 1<<3, // [Internal] Disable loading new baked sizes, disable garbage collecting current ones. e.g. if you want to lock a font to a single size. Important: if you use this to preload given sizes, consider the possibility of multiple font density used on Retina display.
  IMPLICIT_REF_SIZE = 1<<4, // [Internal] Reference size was not set explicitly.
}

// Flags stored in ImGuiViewport::Flags, giving indications to the platform backends.
constdef ImGuiViewportFlags : inline CInt {
  NONE = 0,
  IS_PLATFORM_WINDOW = 1<<0, // Represent a Platform Window
  IS_PLATFORM_MONITOR = 1<<1, // Represent a Platform Monitor (unused yet)
  OWNED_BY_APP = 1<<2, // Platform Window: Is created/managed by the application (rather than a dear imgui backend)
}

