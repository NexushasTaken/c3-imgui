module imgui;

alias ImDrawListSharedData = void*; // Data shared among multiple draw lists (typically owned by parent ImGui context, but you may create one yourself)

alias ImFontAtlasBuilder = void*; // Opaque storage for building a ImFontAtlas

alias ImFontLoader = void*; // Opaque interface to a font loading backend (stb_truetype, FreeType etc.).


// Forward declarations: ImGui layer
alias ImGuiContext = void*; // Dear ImGui context (opaque structure, unless including imgui_internal.h)

struct ImVec2 {
  float x;
  float y;
}

struct ImVec4 {
  float x;
  float y;
  float z;
  float w;
}

struct ImTextureRef {
  // Members (either are set, never both!)
  ImTextureData* tex_data; //      A texture, generally owned by a ImFontAtlas. Will convert to ImTextureID during render loop, after texture has been uploaded.
  ImTextureID tex_id; // _OR_ Low-level backend texture identifier, if already uploaded or created by user/app. Generally provided to e.g. ImGui::Image() calls.
}

struct ImGuiTableSortSpecs {
  ImGuiTableColumnSortSpecs* specs; // Pointer to sort spec array.
  CInt specs_count; // Sort spec count. Most often 1. May be > 1 when ImGuiTableFlags_SortMulti is enabled. May be == 0 when ImGuiTableFlags_SortTristate is enabled.
  bool specs_dirty; // Set to true when specs have changed since last time! Use this to sort again, then clear the flag.
}

struct ImGuiTableColumnSortSpecs {
  ImGuiID column_user_id; // User id of the column (if specified by a TableSetupColumn() call)
  ImS16 column_index; // Index of the column
  ImS16 sort_order; // Index within parent ImGuiTableSortSpecs (always stored in order starting from 0, tables sorted on a single criteria will always have a 0 here)
  ImGuiSortDirection sort_direction; // ImGuiSortDirection_Ascending or ImGuiSortDirection_Descending
}

struct ImVector_ImGuiTextRange {
  CInt size;
  CInt capacity;
  ImGuiTextFilter_ImGuiTextRange* data;
}

struct ImVector_char {
  CInt size;
  CInt capacity;
  ZString data;
}

struct ImVector_ImGuiStoragePair {
  CInt size;
  CInt capacity;
  ImGuiStoragePair* data;
}

struct ImVector_ImGuiSelectionRequest {
  CInt size;
  CInt capacity;
  ImGuiSelectionRequest* data;
}

struct ImVector_ImDrawChannel {
  CInt size;
  CInt capacity;
  ImDrawChannel* data;
}

struct ImVector_ImDrawCmd {
  CInt size;
  CInt capacity;
  ImDrawCmd* data;
}

struct ImVector_ImDrawIdx {
  CInt size;
  CInt capacity;
  ImDrawIdx* data;
}

struct ImVector_ImDrawVert {
  CInt size;
  CInt capacity;
  ImDrawVert* data;
}

struct ImVector_ImVec2 {
  CInt size;
  CInt capacity;
  ImVec2* data;
}

struct ImVector_ImVec4 {
  CInt size;
  CInt capacity;
  ImVec4* data;
}

struct ImVector_ImTextureRef {
  CInt size;
  CInt capacity;
  ImTextureRef* data;
}

struct ImVector_ImU8 {
  CInt size;
  CInt capacity;
  ImU8* data;
}

struct ImVector_ImDrawListPtr {
  CInt size;
  CInt capacity;
  ImDrawList** data;
}

struct ImVector_ImTextureRect {
  CInt size;
  CInt capacity;
  ImTextureRect* data;
}

struct ImVector_ImU32 {
  CInt size;
  CInt capacity;
  ImU32* data;
}

struct ImVector_ImWchar {
  CInt size;
  CInt capacity;
  ImWchar* data;
}

struct ImVector_ImFontPtr {
  CInt size;
  CInt capacity;
  ImFont** data;
}

struct ImVector_ImFontConfig {
  CInt size;
  CInt capacity;
  ImFontConfig* data;
}

struct ImVector_ImDrawListSharedDataPtr {
  CInt size;
  CInt capacity;
  ImDrawListSharedData** data;
}

struct ImVector_float {
  CInt size;
  CInt capacity;
  float* data;
}

struct ImVector_ImU16 {
  CInt size;
  CInt capacity;
  ImU16* data;
}

struct ImVector_ImFontGlyph {
  CInt size;
  CInt capacity;
  ImFontGlyph* data;
}

struct ImVector_ImFontConfigPtr {
  CInt size;
  CInt capacity;
  ImFontConfig** data;
}

struct ImVector_ImTextureDataPtr {
  CInt size;
  CInt capacity;
  ImTextureData** data;
}

struct ImGuiStyle {
  // Font scaling
  // - recap: ImGui::GetFontSize() == FontSizeBase * (FontScaleMain * FontScaleDpi * other_scaling_factors)
  float font_size_base; // Current base font size before external global factors are applied. Use PushFont(NULL, size) to modify. Use ImGui::GetFontSize() to obtain scaled value.
  float font_scale_main; // Main global scale factor. May be set by application once, or exposed to end-user.
  float font_scale_dpi; // Additional global scale factor from viewport/monitor contents scale. In docking branch: when io.ConfigDpiScaleFonts is enabled, this is automatically overwritten when changing monitor DPI.
  float alpha; // Global alpha applies to everything in Dear ImGui.
  float disabled_alpha; // Additional alpha multiplier applied by BeginDisabled(). Multiply over current value of Alpha.
  ImVec2 window_padding; // Padding within a window.
  float window_rounding; // Radius of window corners rounding. Set to 0.0f to have rectangular windows. Large values tend to lead to variety of artifacts and are not recommended.
  float window_border_size; // Thickness of border around windows. Generally set to 0.0f or 1.0f. (Other values are not well tested and more CPU/GPU costly).
  float window_border_hover_padding; // Hit-testing extent outside/inside resizing border. Also extend determination of hovered window. Generally meaningfully larger than WindowBorderSize to make it easy to reach borders.
  ImVec2 window_min_size; // Minimum window size. This is a global setting. If you want to constrain individual windows, use SetNextWindowSizeConstraints().
  ImVec2 window_title_align; // Alignment for title bar text. Defaults to (0.0f,0.5f) for left-aligned,vertically centered.
  ImGuiDir window_menu_button_position; // Side of the collapsing/docking button in the title bar (None/Left/Right). Defaults to ImGuiDir_Left.
  float child_rounding; // Radius of child window corners rounding. Set to 0.0f to have rectangular windows.
  float child_border_size; // Thickness of border around child windows. Generally set to 0.0f or 1.0f. (Other values are not well tested and more CPU/GPU costly).
  float popup_rounding; // Radius of popup window corners rounding. (Note that tooltip windows use WindowRounding)
  float popup_border_size; // Thickness of border around popup/tooltip windows. Generally set to 0.0f or 1.0f. (Other values are not well tested and more CPU/GPU costly).
  ImVec2 frame_padding; // Padding within a framed rectangle (used by most widgets).
  float frame_rounding; // Radius of frame corners rounding. Set to 0.0f to have rectangular frame (used by most widgets).
  float frame_border_size; // Thickness of border around frames. Generally set to 0.0f or 1.0f. (Other values are not well tested and more CPU/GPU costly).
  ImVec2 item_spacing; // Horizontal and vertical spacing between widgets/lines.
  ImVec2 item_inner_spacing; // Horizontal and vertical spacing between within elements of a composed widget (e.g. a slider and its label).
  ImVec2 cell_padding; // Padding within a table cell. Cellpadding.x is locked for entire table. CellPadding.y may be altered between different rows.
  ImVec2 touch_extra_padding; // Expand reactive bounding box for touch-based system where touch position is not accurate enough. Unfortunately we don't sort widgets so priority on overlap will always be given to the first widget. So don't grow this too much!
  float indent_spacing; // Horizontal indentation when e.g. entering a tree node. Generally == (FontSize + FramePadding.x*2).
  float columns_min_spacing; // Minimum horizontal spacing between two columns. Preferably > (FramePadding.x + 1).
  float scrollbar_size; // Width of the vertical scrollbar, Height of the horizontal scrollbar.
  float scrollbar_rounding; // Radius of grab corners for scrollbar.
  float scrollbar_padding; // Padding of scrollbar grab within its frame (same for both axes).
  float grab_min_size; // Minimum width/height of a grab box for slider/scrollbar.
  float grab_rounding; // Radius of grabs corners rounding. Set to 0.0f to have rectangular slider grabs.
  float log_slider_deadzone; // The size in pixels of the dead-zone around zero on logarithmic sliders that cross zero.
  float image_rounding; // Rounding of Image() calls.
  float image_border_size; // Thickness of border around Image() calls.
  float tab_rounding; // Radius of upper corners of a tab. Set to 0.0f to have rectangular tabs.
  float tab_border_size; // Thickness of border around tabs.
  float tab_min_width_base; // Minimum tab width, to make tabs larger than their contents. TabBar buttons are not affected.
  float tab_min_width_shrink; // Minimum tab width after shrinking, when using ImGuiTabBarFlags_FittingPolicyMixed policy.
  float tab_close_button_min_width_selected; // -1: always visible. 0.0f: visible when hovered. >0.0f: visible when hovered if minimum width. FLT_MAX: never shrink, will behave like ImGuiTabBarFlags_FittingPolicyScroll.
  float tab_close_button_min_width_unselected; // -1: always visible. 0.0f: visible when hovered. >0.0f: visible when hovered if minimum width. FLT_MAX: never show close button when unselected.
  float tab_bar_border_size; // Thickness of tab-bar separator, which takes on the tab active color to denote focus.
  float tab_bar_overline_size; // Thickness of tab-bar overline, which highlights the selected tab-bar.
  float table_angled_headers_angle; // Angle of angled headers (supported values range from -50.0f degrees to +50.0f degrees).
  ImVec2 table_angled_headers_text_align; // Alignment of angled headers within the cell
  ImGuiTreeNodeFlags tree_lines_flags; // Default way to draw lines connecting TreeNode hierarchy. ImGuiTreeNodeFlags_DrawLinesNone or ImGuiTreeNodeFlags_DrawLinesFull or ImGuiTreeNodeFlags_DrawLinesToNodes.
  float tree_lines_size; // Thickness of outlines when using ImGuiTreeNodeFlags_DrawLines.
  float tree_lines_rounding; // Radius of lines connecting child nodes to the vertical line.
  float drag_drop_target_rounding; // Radius of the drag and drop target frame. When <0.0f: use FrameRounding.
  float drag_drop_target_border_size; // Thickness of the drag and drop target border.
  float drag_drop_target_padding; // Size to expand the drag and drop target from actual target item size.
  float color_marker_size; // Size of R/G/B/A color markers for ColorEdit4() and for Drags/Sliders when using ImGuiSliderFlags_ColorMarkers.
  ImGuiDir color_button_position; // Side of the color button in the ColorEdit4 widget (left/right). Defaults to ImGuiDir_Right.
  ImVec2 button_text_align; // Alignment of button text when button is larger than text. Defaults to (0.5f, 0.5f) (centered).
  ImVec2 selectable_text_align; // Alignment of selectable text. Defaults to (0.0f, 0.0f) (top-left aligned). It's generally important to keep this left-aligned if you want to lay multiple items on a same line.
  float separator_size; // Thickness of border in Separator(). Must be >= 1.0f.
  float separator_text_border_size; // Thickness of border in SeparatorText()
  ImVec2 separator_text_align; // Alignment of text within the separator. Defaults to (0.0f, 0.5f) (left aligned, center).
  ImVec2 separator_text_padding; // Horizontal offset of text from each edge of the separator + spacing on other axis. Generally small values. .y is recommended to be == FramePadding.y.
  ImVec2 display_window_padding; // Apply to regular windows: amount which we enforce to keep visible when moving near edges of your screen.
  ImVec2 display_safe_area_padding; // Apply to every windows, menus, popups, tooltips: amount where we avoid displaying contents. Adjust if you cannot see the edges of your screen (e.g. on a TV where scaling has not been configured).
  float mouse_cursor_scale; // Scale software rendered mouse cursor (when io.MouseDrawCursor is enabled). We apply per-monitor DPI scaling over this scale. May be removed later.
  bool anti_aliased_lines; // Enable anti-aliased lines/borders. Disable if you are really tight on CPU/GPU. Latched at the beginning of the frame (copied to ImDrawList).
  bool anti_aliased_lines_use_tex; // Enable anti-aliased lines/borders using textures where possible. Require backend to render with bilinear filtering (NOT point/nearest filtering). Latched at the beginning of the frame (copied to ImDrawList).
  bool anti_aliased_fill; // Enable anti-aliased edges around filled shapes (rounded rectangles, circles, etc.). Disable if you are really tight on CPU/GPU. Latched at the beginning of the frame (copied to ImDrawList).
  float curve_tessellation_tol; // Tessellation tolerance when using PathBezierCurveTo() without a specific number of segments. Decrease for highly tessellated curves (higher quality, more polygons), increase to reduce quality.
  float circle_tessellation_max_error; // Maximum error (in pixels) allowed when using AddCircle()/AddCircleFilled() or drawing rounded corner rectangles with no explicit segment count specified. Decrease for higher quality but more geometry.

  // Colors
  ImVec4[ImGuiCol.COUNT] colors;

  // Behaviors
  // (It is possible to modify those fields mid-frame if specific behavior need it, unlike e.g. configuration fields in ImGuiIO)
  float hover_stationary_delay; // Delay for IsItemHovered(ImGuiHoveredFlags_Stationary). Time required to consider mouse stationary.
  float hover_delay_short; // Delay for IsItemHovered(ImGuiHoveredFlags_DelayShort). Usually used along with HoverStationaryDelay.
  float hover_delay_normal; // Delay for IsItemHovered(ImGuiHoveredFlags_DelayNormal). "
  ImGuiHoveredFlags hover_flags_for_tooltip_mouse; // Default flags when using IsItemHovered(ImGuiHoveredFlags_ForTooltip) or BeginItemTooltip()/SetItemTooltip() while using mouse.
  ImGuiHoveredFlags hover_flags_for_tooltip_nav; // Default flags when using IsItemHovered(ImGuiHoveredFlags_ForTooltip) or BeginItemTooltip()/SetItemTooltip() while using keyboard/gamepad.

  // [Internal]
  float main_scale; // FIXME-WIP: Reference scale, as applied by ScaleAllSizes(). PLEASE DO NOT USE THIS FOR NOW.
  float next_frame_font_size_base; // FIXME: Temporary hack until we finish remaining work.
}

struct ImGuiKeyData {
  bool down; // True for if key is down
  float down_duration; // Duration the key has been down (<0.0f: not pressed, 0.0f: just pressed, >0.0f: time held)
  float down_duration_prev; // Last frame duration the key has been down
  float analog_value; // 0.0f..1.0f for gamepad values
}


// Legacy: before 1.91.1, clipboard functions were stored in ImGuiIO instead of ImGuiPlatformIO.
// As this is will affect all users of custom engines/backends, we are providing proper legacy redirection (will obsolete).
alias ImGuiIO_GetClipboardTextFn = fn ZString(void* user_data);
alias ImGuiIO_SetClipboardTextFn = fn void(void* user_data, ZString text);
struct ImGuiIO {
  ImGuiConfigFlags config_flags; // = 0              // See ImGuiConfigFlags_ enum. Set by user/application. Keyboard/Gamepad navigation options, etc.
  ImGuiBackendFlags backend_flags; // = 0              // See ImGuiBackendFlags_ enum. Set by backend (imgui_impl_xxx files or custom backend) to communicate features supported by the backend.
  ImVec2 display_size; // <unset>          // Main display size, in pixels (== GetMainViewport()->Size). May change every frame.
  ImVec2 display_framebuffer_scale; // = (1, 1)         // Main display density. For retina display where window coordinates are different from framebuffer coordinates. This will affect font density + will end up in ImDrawData::FramebufferScale.
  float delta_time; // = 1.0f/60.0f     // Time elapsed since last frame, in seconds. May change every frame.
  float ini_saving_rate; // = 5.0f           // Minimum time between saving positions/sizes to .ini file, in seconds.
  ZString ini_filename; // = "imgui.ini"    // Path to .ini file (important: default "imgui.ini" is relative to current working dir!). Set NULL to disable automatic .ini loading/saving or if you want to manually call LoadIniSettingsXXX() / SaveIniSettingsXXX() functions.
  ZString log_filename; // = "imgui_log.txt"// Path to .log file (default parameter to ImGui::LogToFile when no file is specified).
  void* user_data; // = NULL           // Store your own data.

  // Font system
  ImFontAtlas* fonts; // <auto>           // Font atlas: load, rasterize and pack one or more fonts into a single texture.
  ImFont* font_default; // = NULL           // Font to use on NewFrame(). Use NULL to uses Fonts->Fonts[0].
  bool font_allow_user_scaling; // = false          // Allow user scaling text of individual window with Ctrl+Wheel.

  // Keyboard/Gamepad Navigation options
  bool config_nav_swap_gamepad_buttons; // = false          // Swap Activate<>Cancel (A<>B) buttons, matching typical "Nintendo/Japanese style" gamepad layout.
  bool config_nav_move_set_mouse_pos; // = false          // Directional/tabbing navigation teleports the mouse cursor. May be useful on TV/console systems where moving a virtual mouse is difficult. Will update io.MousePos and set io.WantSetMousePos=true.
  bool config_nav_capture_keyboard; // = true           // Sets io.WantCaptureKeyboard when io.NavActive is set.
  bool config_nav_escape_clear_focus_item; // = true           // Pressing Escape can clear focused item + navigation id/highlight. Set to false if you want to always keep highlight on.
  bool config_nav_escape_clear_focus_window; // = false          // Pressing Escape can clear focused window as well (super set of io.ConfigNavEscapeClearFocusItem).
  bool config_nav_cursor_visible_auto; // = true           // Using directional navigation key makes the cursor visible. Mouse click hides the cursor.
  bool config_nav_cursor_visible_always; // = false          // Navigation cursor is always visible.

  // Miscellaneous options
  // (you can visualize and interact with all options in 'Demo->Configuration')
  bool mouse_draw_cursor; // = false          // Request ImGui to draw a mouse cursor for you (if you are on a platform without a mouse cursor). Cannot be easily renamed to 'io.ConfigXXX' because this is frequently used by backend implementations.
  bool config_mac_osx_behaviors; // = defined(__APPLE__) // Swap Cmd<>Ctrl keys + OS X style text editing cursor movement using Alt instead of Ctrl, Shortcuts using Cmd/Super instead of Ctrl, Line/Text Start and End using Cmd+Arrows instead of Home/End, Double click selects by word instead of selecting whole text, Multi-selection in lists uses Cmd/Super instead of Ctrl.
  bool config_input_trickle_event_queue; // = true           // Enable input queue trickling: some types of events submitted during the same frame (e.g. button down + up) will be spread over multiple frames, improving interactions with low framerates.
  bool config_input_text_cursor_blink; // = true           // Enable blinking cursor (optional as some users consider it to be distracting).
  bool config_input_text_enter_keep_active; // = false          // [BETA] Pressing Enter will reactivate item and select all text (single-line only).
  bool config_drag_click_to_input_text; // = false          // [BETA] Enable turning DragXXX widgets into text input with a simple mouse click-release (without moving). Not desirable on devices without a keyboard.
  bool config_windows_resize_from_edges; // = true           // Enable resizing of windows from their edges and from the lower-left corner. This requires ImGuiBackendFlags_HasMouseCursors for better mouse cursor feedback. (This used to be a per-window ImGuiWindowFlags_ResizeFromAnySide flag)
  bool config_windows_move_from_title_bar_only; // = false      // Enable allowing to move windows only when clicking on their title bar. Does not apply to windows without a title bar.
  bool config_windows_copy_contents_with_ctrl_c; // = false      // [EXPERIMENTAL] Ctrl+C copy the contents of focused window into the clipboard. Experimental because: (1) has known issues with nested Begin/End pairs (2) text output quality varies (3) text output is in submission order rather than spatial order.
  bool config_scrollbar_scroll_by_page; // = true           // Enable scrolling page by page when clicking outside the scrollbar grab. When disabled, always scroll to clicked location. When enabled, Shift+Click scrolls to clicked location.
  float config_memory_compact_timer; // = 60.0f          // Timer (in seconds) to free transient windows/tables memory buffers when unused. Set to -1.0f to disable.

  // Inputs Behaviors
  // (other variables, ones which are expected to be tweaked within UI code, are exposed in ImGuiStyle)
  float mouse_double_click_time; // = 0.30f          // Time for a double-click, in seconds.
  float mouse_double_click_max_dist; // = 6.0f           // Distance threshold to stay in to validate a double-click, in pixels.
  float mouse_drag_threshold; // = 6.0f           // Distance threshold before considering we are dragging.
  float key_repeat_delay; // = 0.275f         // When holding a key/button, time before it starts repeating, in seconds (for buttons in Repeat mode, etc.).
  float key_repeat_rate; // = 0.050f         // When holding a key/button, rate at which it repeats, in seconds.

  // Options to configure Error Handling and how we handle recoverable errors [EXPERIMENTAL]
  // - Error recovery is provided as a way to facilitate:
  //    - Recovery after a programming error (native code or scripting language - the latter tends to facilitate iterating on code while running).
  //    - Recovery after running an exception handler or any error processing which may skip code after an error has been detected.
  // - Error recovery is not perfect nor guaranteed! It is a feature to ease development.
  //   You not are not supposed to rely on it in the course of a normal application run.
  // - Functions that support error recovery are using IM_ASSERT_USER_ERROR() instead of IM_ASSERT().
  // - By design, we do NOT allow error recovery to be 100% silent. One of the three options needs to be checked!
  // - Always ensure that on programmers seats you have at minimum Asserts or Tooltips enabled when making direct imgui API calls!
  //   Otherwise it would severely hinder your ability to catch and correct mistakes!
  // Read https://github.com/ocornut/imgui/wiki/Error-Handling for details.
  // - Programmer seats: keep asserts (default), or disable asserts and keep error tooltips (new and nice!)
  // - Non-programmer seats: maybe disable asserts, but make sure errors are resurfaced (tooltips, visible log entries, use callback etc.)
  // - Recovery after error/exception: record stack sizes with ErrorRecoveryStoreState(), disable assert, set log callback (to e.g. trigger high-level breakpoint), recover with ErrorRecoveryTryToRecoverState(), restore settings.
  bool config_error_recovery; // = true       // Enable error recovery support. Some errors won't be detected and lead to direct crashes if recovery is disabled.
  bool config_error_recovery_enable_assert; // = true       // Enable asserts on recoverable error. By default call IM_ASSERT() when returning from a failing IM_ASSERT_USER_ERROR()
  bool config_error_recovery_enable_debug_log; // = true       // Enable debug log output on recoverable errors.
  bool config_error_recovery_enable_tooltip; // = true       // Enable tooltip on recoverable errors. The tooltip include a way to enable asserts if they were disabled.

  // Option to enable various debug tools showing buttons that will call the IM_DEBUG_BREAK() macro.
  // - The Item Picker tool will be available regardless of this being enabled, in order to maximize its discoverability.
  // - Requires a debugger being attached, otherwise IM_DEBUG_BREAK() options will appear to crash your application.
  //   e.g. io.ConfigDebugIsDebuggerPresent = ::IsDebuggerPresent() on Win32, or refer to ImOsIsDebuggerPresent() imgui_test_engine/imgui_te_utils.cpp for a Unix compatible version.
  bool config_debug_is_debugger_present; // = false          // Enable various tools calling IM_DEBUG_BREAK().

  // Tools to detect code submitting items with conflicting/duplicate IDs
  // - Code should use PushID()/PopID() in loops, or append "##xx" to same-label identifiers.
  // - Empty label e.g. Button("") == same ID as parent widget/node. Use Button("##xx") instead!
  // - See FAQ https://github.com/ocornut/imgui/blob/master/docs/FAQ.md#q-about-the-id-stack-system
  bool config_debug_highlight_id_conflicts; // = true           // Highlight and show an error message popup when multiple items have conflicting identifiers.
  bool config_debug_highlight_id_conflicts_show_item_picker; //=true // Show "Item Picker" button in aforementioned popup.

  // Tools to test correct Begin/End and BeginChild/EndChild behaviors.
  // - Presently Begin()/End() and BeginChild()/EndChild() needs to ALWAYS be called in tandem, regardless of return value of BeginXXX()
  // - This is inconsistent with other BeginXXX functions and create confusion for many users.
  // - We expect to update the API eventually. In the meanwhile we provide tools to facilitate checking user-code behavior.
  bool config_debug_begin_return_value_once; // = false          // First-time calls to Begin()/BeginChild() will return false. NEEDS TO BE SET AT APPLICATION BOOT TIME if you don't want to miss windows.
  bool config_debug_begin_return_value_loop; // = false          // Some calls to Begin()/BeginChild() will return false. Will cycle through window depths then repeat. Suggested use: add "io.ConfigDebugBeginReturnValue = io.KeyShift" in your main loop then occasionally press SHIFT. Windows should be flickering while running.

  // Option to deactivate io.AddFocusEvent(false) handling.
  // - May facilitate interactions with a debugger when focus loss leads to clearing inputs data.
  // - Backends may have other side-effects on focus loss, so this will reduce side-effects but not necessary remove all of them.
  bool config_debug_ignore_focus_loss; // = false          // Ignore io.AddFocusEvent(false), consequently not calling io.ClearInputKeys()/io.ClearInputMouse() in input processing.

  // Option to audit .ini data
  bool config_debug_ini_settings; // = false          // Save .ini data with extra comments (particularly helpful for Docking, but makes saving slower)

  // Nowadays those would be stored in ImGuiPlatformIO but we are leaving them here for legacy reasons.
  // Optional: Platform/Renderer backend name (informational only! will be displayed in About Window) + User data for backend/wrappers to store their own stuff.
  ZString backend_platform_name; // = NULL
  ZString backend_renderer_name; // = NULL
  void* backend_platform_user_data; // = NULL           // User data for platform backend
  void* backend_renderer_user_data; // = NULL           // User data for renderer backend
  void* backend_language_user_data; // = NULL           // User data for non C++ programming language backend
  bool want_capture_mouse; // Set when Dear ImGui will use mouse inputs, in this case do not dispatch them to your main game/application (either way, always pass on mouse inputs to imgui). (e.g. unclicked mouse is hovering over an imgui window, widget is active, mouse was clicked over an imgui window, etc.).
  bool want_capture_keyboard; // Set when Dear ImGui will use keyboard inputs, in this case do not dispatch them to your main game/application (either way, always pass keyboard inputs to imgui). (e.g. InputText active, or an imgui window is focused and navigation is enabled, etc.).
  bool want_text_input; // Mobile/console: when set, you may display an on-screen keyboard. This is set by Dear ImGui when it wants textual keyboard input to happen (e.g. when a InputText widget is active).
  bool want_set_mouse_pos; // MousePos has been altered, backend should reposition mouse on next frame. Rarely used! Set only when io.ConfigNavMoveSetMousePos is enabled.
  bool want_save_ini_settings; // When manual .ini load/save is active (io.IniFilename == NULL), this will be set to notify your application that you can call SaveIniSettingsToMemory() and save yourself. Important: clear io.WantSaveIniSettings yourself after saving!
  bool nav_active; // Keyboard/Gamepad navigation is currently allowed (will handle ImGuiKey_NavXXX events) = a window is focused and it doesn't use the ImGuiWindowFlags_NoNavInputs flag.
  bool nav_visible; // Keyboard/Gamepad navigation highlight is visible and allowed (will handle ImGuiKey_NavXXX events).
  float framerate; // Estimate of application framerate (rolling average over 60 frames, based on io.DeltaTime), in frame per second. Solely for convenience. Slow applications may not want to use a moving average or may want to reset underlying buffers occasionally.
  CInt metrics_render_vertices; // Vertices output during last call to Render()
  CInt metrics_render_indices; // Indices output during last call to Render() = number of triangles * 3
  CInt metrics_render_windows; // Number of visible windows
  CInt metrics_active_windows; // Number of active windows
  ImVec2 mouse_delta; // Mouse delta. Note that this is zero if either current or previous position are invalid (-FLT_MAX,-FLT_MAX), so a disappearing/reappearing mouse won't have a huge delta.
  ImGuiContext* ctx; // Parent UI context (needs to be set explicitly by parent).

  // Main Input State
  // (this block used to be written by backend, since 1.87 it is best to NOT write to those directly, call the AddXXX functions above instead)
  // (reading from those variables is fair game, as they are extremely unlikely to be moving anywhere)
  ImVec2 mouse_pos; // Mouse position, in pixels. Set to ImVec2(-FLT_MAX, -FLT_MAX) if mouse is unavailable (on another screen, etc.)
  bool[5] mouse_down; // Mouse buttons: 0=left, 1=right, 2=middle + extras (ImGuiMouseButton_COUNT == 5). Dear ImGui mostly uses left and right buttons. Other buttons allow us to track if the mouse is being used by your application + available to user as a convenience via IsMouse** API.
  float mouse_wheel; // Mouse wheel Vertical: 1 unit scrolls about 5 lines text. >0 scrolls Up, <0 scrolls Down. Hold Shift to turn vertical scroll into horizontal scroll.
  float mouse_wheel_h; // Mouse wheel Horizontal. >0 scrolls Left, <0 scrolls Right. Most users don't have a mouse with a horizontal wheel, may not be filled by all backends.
  ImGuiMouseSource mouse_source; // Mouse actual input peripheral (Mouse/TouchScreen/Pen).
  bool key_ctrl; // Keyboard modifier down: Ctrl (non-macOS), Cmd (macOS)
  bool key_shift; // Keyboard modifier down: Shift
  bool key_alt; // Keyboard modifier down: Alt
  bool key_super; // Keyboard modifier down: Windows/Super (non-macOS), Ctrl (macOS)

  // Other state maintained from data above + IO function calls
  ImGuiKeyChord key_mods; // Key mods flags (any of ImGuiMod_Ctrl/ImGuiMod_Shift/ImGuiMod_Alt/ImGuiMod_Super flags, same as io.KeyCtrl/KeyShift/KeyAlt/KeySuper but merged into flags). Read-only, updated by NewFrame()
  ImGuiKeyData[ImGuiKey.NAMED_KEY_COUNT] keys_data; // Key state for all known keys. MUST use 'key - ImGuiKey_NamedKey_BEGIN' as index. Use IsKeyXXX() functions to access this.
  bool want_capture_mouse_unless_popup_close; // Alternative to WantCaptureMouse: (WantCaptureMouse == true && WantCaptureMouseUnlessPopupClose == false) when a click over void is expected to close a popup.
  ImVec2 mouse_pos_prev; // Previous mouse position (note that MouseDelta is not necessary == MousePos-MousePosPrev, in case either position is invalid)
  ImVec2[5] mouse_clicked_pos; // Position at time of clicking
  double[5] mouse_clicked_time; // Time of last click (used to figure out double-click)
  bool[5] mouse_clicked; // Mouse button went from !Down to Down (same as MouseClickedCount[x] != 0)
  bool[5] mouse_double_clicked; // Has mouse button been double-clicked? (same as MouseClickedCount[x] == 2)
  ImU16[5] mouse_clicked_count; // == 0 (not clicked), == 1 (same as MouseClicked[]), == 2 (double-clicked), == 3 (triple-clicked) etc. when going from !Down to Down
  ImU16[5] mouse_clicked_last_count; // Count successive number of clicks. Stays valid after mouse release. Reset after another click is done.
  bool[5] mouse_released; // Mouse button went from Down to !Down
  double[5] mouse_released_time; // Time of last released (rarely used! but useful to handle delayed single-click when trying to disambiguate them from double-click).
  bool[5] mouse_down_owned; // Track if button was clicked inside a dear imgui window or over void blocked by a popup. We don't request mouse capture from the application if click started outside ImGui bounds.
  bool[5] mouse_down_owned_unless_popup_close; // Track if button was clicked inside a dear imgui window.
  bool mouse_wheel_request_axis_swap; // On a non-Mac system, holding Shift requests WheelY to perform the equivalent of a WheelX event. On a Mac system this is already enforced by the system.
  bool mouse_ctrl_left_as_right_click; // (OSX) Set to true when the current click was a Ctrl+Click that spawned a simulated right click
  float[5] mouse_down_duration; // Duration the mouse button has been down (0.0f == just clicked)
  float[5] mouse_down_duration_prev; // Previous time the mouse button has been down
  float[5] mouse_drag_max_distance_sqr; // Squared maximum distance of how much mouse has traveled from the clicking point (used for moving thresholds)
  float pen_pressure; // Touch/Pen pressure (0.0f to 1.0f, should be >0.0f only when MouseDown[0] == true). Helper storage currently unused by Dear ImGui.
  bool app_focus_lost; // Only modify via AddFocusEvent()
  bool app_accepting_events; // Only modify via SetAppAcceptingEvents()
  ImWchar16 input_queue_surrogate; // For AddInputCharacterUTF16()
  ImVector_ImWchar input_queue_characters; // Queue of _characters_ input (obtained by platform backend). Fill using AddInputCharacter() helper.
  float font_global_scale; // Moved io.FontGlobalScale to style.FontScaleMain in 1.92 (June 2025)

  // Legacy: before 1.91.1, clipboard functions were stored in ImGuiIO instead of ImGuiPlatformIO.
  // As this is will affect all users of custom engines/backends, we are providing proper legacy redirection (will obsolete).
  ImGuiIO_GetClipboardTextFn get_clipboard_text_fn;
  ImGuiIO_SetClipboardTextFn set_clipboard_text_fn;
  void* clipboard_user_data;
}

struct ImGuiInputTextCallbackData {
  ImGuiContext* ctx; // Parent UI context
  ImGuiInputTextFlags event_flag; // One ImGuiInputTextFlags_Callback*    // Read-only
  ImGuiInputTextFlags flags; // What user passed to InputText()      // Read-only
  void* user_data; // What user passed to InputText()      // Read-only
  ImGuiID id; // Widget ID                            // Read-only

  // Arguments for the different callback events
  // - During Resize callback, Buf will be same as your input buffer.
  // - However, during Completion/History/Always callback, Buf always points to our own internal data (it is not the same as your buffer)! Changes to it will be reflected into your own buffer shortly after the callback.
  // - To modify the text buffer in a callback, prefer using the InsertChars() / DeleteChars() function. InsertChars() will take care of calling the resize callback if necessary.
  // - If you know your edits are not going to resize the underlying buffer allocation, you may modify the contents of 'Buf[]' directly. You need to update 'BufTextLen' accordingly (0 <= BufTextLen < BufSize) and set 'BufDirty'' to true so InputText can update its internal state.
  ImGuiKey event_key; // Key pressed (Up/Down/TAB)            // Read-only    // [Completion,History]
  ImWchar event_char; // Character input                      // Read-write   // [CharFilter] Replace character with another one, or set to zero to drop. return 1 is equivalent to setting EventChar=0;
  bool event_activated; // Input field just got activated       // Read-only    // [Always]
  bool buf_dirty; // Set if you modify Buf/BufTextLen!    // Write        // [Completion,History,Always]
  ZString buf; // Text buffer                          // Read-write   // [Resize] Can replace pointer / [Completion,History,Always] Only write to pointed data, don't replace the actual pointer!
  CInt buf_text_len; // Text length (in bytes)               // Read-write   // [Resize,Completion,History,Always] Exclude zero-terminator storage. In C land: == strlen(some_text), in C++ land: string.length()
  CInt buf_size; // Buffer size (in bytes) = capacity+1  // Read-only    // [Resize,Completion,History,Always] Include zero-terminator storage. In C land: == ARRAYSIZE(my_char_array), in C++ land: string.capacity()+1
  CInt cursor_pos; //                                      // Read-write   // [Completion,History,Always,CharFilter]
  CInt selection_start; //                                      // Read-write   // [Completion,History,Always,CharFilter] == to SelectionEnd when no selection
  CInt selection_end; //                                      // Read-write   // [Completion,History,Always,CharFilter]
}

struct ImGuiSizeCallbackData {
  void* user_data; // Read-only.   What user passed to SetNextWindowSizeConstraints(). Generally store an integer or float in here (need reinterpret_cast<>).
  ImVec2 pos; // Read-only.   Window position, for reference.
  ImVec2 current_size; // Read-only.   Current window size.
  ImVec2 desired_size; // Read-write.  Desired size, based on user's mouse position. Write to this field to restrain resizing.
}

struct ImGuiPayload {
  // Members
  void* data; // Data (copied and owned by dear imgui)
  CInt data_size; // Data size

  // [Internal]
  ImGuiID source_id; // Source item id
  ImGuiID source_parent_id; // Source parent id (if available)
  CInt data_frame_count; // Data timestamp
  CChar[32+1] data_type; // Data type tag (short user-supplied string, 32 characters max)
  bool preview; // Set when AcceptDragDropPayload() was called and mouse has been hovering the target item (nb: handle overlapping drag targets)
  bool delivery; // Set when AcceptDragDropPayload() was called and mouse button is released over the target item.
}

struct ImGuiTextFilter_ImGuiTextRange {
  ZString b;
  ZString e;
}

struct ImGuiTextFilter {
  CChar[256] input_buf;
  ImVector_ImGuiTextRange filters;
  CInt count_grep;
}

struct ImGuiTextBuffer {
  ImVector_char buf;
}

struct ImGuiStoragePair {
  ImGuiID key;
  union {
    CInt val_i;
    float val_f;
    void* val_p;
  }
}

struct ImGuiStorage {
  // [Internal]
  ImVector_ImGuiStoragePair data;
}

struct ImGuiListClipper {
  CInt display_start; // First item to display, updated by each call to Step()
  CInt display_end; // End of items to display (exclusive)
  CInt user_index; // Helper storage for user convenience/code. Optional, and otherwise unused if you don't use it.
  CInt items_count; // [Internal] Number of items
  float items_height; // [Internal] Height of item after a first step and item submission can calculate it
  ImGuiListClipperFlags flags; // [Internal] Flags, currently not yet well exposed.
  double start_pos_y; // [Internal] Cursor position at the time of Begin() or after table frozen rows are all processed
  double start_seek_offset_y; // [Internal] Account for frozen rows in a table and initial loss of precision in very large windows.
  ImGuiContext* ctx; // [Internal] Parent UI context
  void* temp_data; // [Internal] Internal data
}

struct ImColor {
  ImVec4 value;
}

struct ImGuiMultiSelectIO {
  //------------------------------------------// BeginMultiSelect / EndMultiSelect
  ImVector_ImGuiSelectionRequest requests; //  ms:w, app:r     /  ms:w  app:r   // Requests to apply to your selection data.
  ImGuiSelectionUserData range_src_item; //  ms:w  app:r     /                // (If using clipper) Begin: Source item (often the first selected item) must never be clipped: use clipper.IncludeItemByIndex() to ensure it is submitted.
  ImGuiSelectionUserData nav_id_item; //  ms:w, app:r     /                // (If using deletion) Last known SetNextItemSelectionUserData() value for NavId (if part of submitted items).
  bool nav_id_selected; //  ms:w, app:r     /        app:r   // (If using deletion) Last known selection state for NavId (if part of submitted items).
  bool range_src_reset; //        app:w     /  ms:r          // (If using deletion) Set before EndMultiSelect() to reset ResetSrcItem (e.g. if deleted selection).
  CInt items_count; //  ms:w, app:r     /        app:r   // 'int items_count' parameter to BeginMultiSelect() is copied here for convenience, allowing simpler calls to your ApplyRequests handler. Not used internally.
}

struct ImGuiSelectionRequest {
  //------------------------------------------// BeginMultiSelect / EndMultiSelect
  ImGuiSelectionRequestType type; //  ms:w, app:r     /  ms:w, app:r   // Request type. You'll most often receive 1 Clear + 1 SetRange with a single-item range.
  bool selected; //  ms:w, app:r     /  ms:w, app:r   // Parameter for SetAll/SetRange requests (true = select, false = unselect)
  ImS8 range_direction; //                  /  ms:w  app:r   // Parameter for SetRange request: +1 when RangeFirstItem comes before RangeLastItem, -1 otherwise. Useful if you want to preserve selection order on a backward Shift+Click.
  ImGuiSelectionUserData range_first_item; //                  /  ms:w, app:r   // Parameter for SetRange request (this is generally == RangeSrcItem when shift selecting from top to bottom).
  ImGuiSelectionUserData range_last_item; //                  /  ms:w, app:r   // Parameter for SetRange request (this is generally == RangeSrcItem when shift selecting from bottom to top). Inclusive!
}

alias ImGuiSelectionBasicStorage_AdapterIndexToStorageId = fn ImGuiID(ImGuiSelectionBasicStorage* self, CInt idx); // e.g. selection.AdapterIndexToStorageId = [](ImGuiSelectionBasicStorage* self, int idx) { return ((MyItems**)self->UserData)[idx]->ID; };
struct ImGuiSelectionBasicStorage {
  // Members
  CInt size; //          // Number of selected items, maintained by this helper.
  bool preserve_order; // = false  // GetNextSelectedItem() will return ordered selection (currently implemented by two additional sorts of selection. Could be improved)
  void* user_data; // = NULL   // User data for use by adapter function        // e.g. selection.UserData = (void*)my_items;
  ImGuiSelectionBasicStorage_AdapterIndexToStorageId adapter_index_to_storage_id; // e.g. selection.AdapterIndexToStorageId = [](ImGuiSelectionBasicStorage* self, int idx) { return ((MyItems**)self->UserData)[idx]->ID; };
  CInt selection_order; // [Internal] Increasing counter to store selection order
  ImGuiStorage storage; // [Internal] Selection set. Think of this as similar to e.g. std::set<ImGuiID>. Prefer not accessing directly: iterate with GetNextSelectedItem().
}

alias ImGuiSelectionExternalStorage_AdapterSetItemSelected = fn void(ImGuiSelectionExternalStorage* self, CInt idx, bool selected); // e.g. AdapterSetItemSelected = [](ImGuiSelectionExternalStorage* self, int idx, bool selected) { ((MyItems**)self->UserData)[idx]->Selected = selected; }
struct ImGuiSelectionExternalStorage {
  // Members
  void* user_data; // User data for use by adapter function                                // e.g. selection.UserData = (void*)my_items;
  ImGuiSelectionExternalStorage_AdapterSetItemSelected adapter_set_item_selected; // e.g. AdapterSetItemSelected = [](ImGuiSelectionExternalStorage* self, int idx, bool selected) { ((MyItems**)self->UserData)[idx]->Selected = selected; }
}

struct ImDrawCmd {
  ImVec4 clip_rect; // 4*4  // Clipping rectangle (x1, y1, x2, y2). Subtract ImDrawData->DisplayPos to get clipping rectangle in "viewport" coordinates
  ImTextureRef tex_ref; // 16   // Reference to a font/texture atlas (where backend called ImTextureData::SetTexID()) or to a user-provided texture ID (via e.g. ImGui::Image() calls). Both will lead to a ImTextureID value.
  CUInt vtx_offset; // 4    // Start offset in vertex buffer. ImGuiBackendFlags_RendererHasVtxOffset: always 0, otherwise may be >0 to support meshes larger than 64K vertices with 16-bit indices.
  CUInt idx_offset; // 4    // Start offset in index buffer.
  CUInt elem_count; // 4    // Number of indices (multiple of 3) to be rendered as triangles. Vertices are stored in the callee ImDrawList's vtx_buffer[] array, indices in idx_buffer[].
  ImDrawCallback user_callback; // 4-8  // If != NULL, call the function instead of rendering the vertices. clip_rect and texture_id will be set normally.
  void* user_callback_data; // 4-8  // Callback user data (when UserCallback != NULL). If called AddCallback() with size == 0, this is a copy of the AddCallback() argument. If called AddCallback() with size > 0, this is pointing to a buffer where data is stored.
  CInt user_callback_data_size; // 4 // Size of callback user data when using storage, otherwise 0.
  CInt user_callback_data_offset; // 4 // [Internal] Offset of callback user data when using storage, otherwise -1.
}

struct ImDrawVert {
  ImVec2 pos;
  ImVec2 uv;
  ImU32 col;
}

struct ImDrawCmdHeader {
  ImVec4 clip_rect;
  ImTextureRef tex_ref;
  CUInt vtx_offset;
}

struct ImDrawChannel {
  ImVector_ImDrawCmd cmd_buffer;
  ImVector_ImDrawIdx idx_buffer;
}

struct ImDrawListSplitter {
  CInt current; // Current channel number (0)
  CInt count; // Number of active channels (1+)
  ImVector_ImDrawChannel channels; // Draw channels (not resized down so _Count might be < Channels.Size)
}

struct ImDrawList {
  // This is what you have to render
  ImVector_ImDrawCmd cmd_buffer; // Draw commands. Typically 1 command = 1 GPU draw call, unless the command is a callback.
  ImVector_ImDrawIdx idx_buffer; // Index buffer. Each command consume ImDrawCmd::ElemCount of those
  ImVector_ImDrawVert vtx_buffer; // Vertex buffer.
  ImDrawListFlags flags; // Flags, you may poke into these to adjust anti-aliasing settings per-primitive.

  // [Internal, used while building lists]
  CUInt vtx_current_idx; // [Internal] generally == VtxBuffer.Size unless we are past 64K vertices, in which case this gets reset to 0.
  ImDrawListSharedData* data; // Pointer to shared draw data (you can use ImGui::GetDrawListSharedData() to get the one from current ImGui context)
  ImDrawVert* vtx_write_ptr; // [Internal] point within VtxBuffer.Data after each add command (to avoid using the ImVector<> operators too much)
  ImDrawIdx* idx_write_ptr; // [Internal] point within IdxBuffer.Data after each add command (to avoid using the ImVector<> operators too much)
  ImVector_ImVec2 path; // [Internal] current path building
  ImDrawCmdHeader cmd_header; // [Internal] template of active commands. Fields should match those of CmdBuffer.back().
  ImDrawListSplitter splitter; // [Internal] for channels api (note: prefer using your own persistent instance of ImDrawListSplitter!)
  ImVector_ImVec4 clip_rect_stack; // [Internal]
  ImVector_ImTextureRef texture_stack; // [Internal]
  ImVector_ImU8 callbacks_data_buf; // [Internal]
  float fringe_scale; // [Internal] anti-alias fringe is scaled by this value, this helps to keep things sharp while zooming at vertex buffer content
  ZString owner_name; // Pointer to owner window's name for debugging
}

struct ImDrawData {
  bool valid; // Only valid after Render() is called and before the next NewFrame() is called.
  CInt cmd_lists_count; // == CmdLists.Size. (OBSOLETE: exists for legacy reasons). Number of ImDrawList* to render.
  CInt total_idx_count; // For convenience, sum of all ImDrawList's IdxBuffer.Size
  CInt total_vtx_count; // For convenience, sum of all ImDrawList's VtxBuffer.Size
  ImVector_ImDrawListPtr cmd_lists; // Array of ImDrawList* to render. The ImDrawLists are owned by ImGuiContext and only pointed to from here.
  ImVec2 display_pos; // Top-left position of the viewport to render (== top-left of the orthogonal projection matrix to use) (== GetMainViewport()->Pos for the main viewport, == (0.0) in most single-viewport applications)
  ImVec2 display_size; // Size of the viewport to render (== GetMainViewport()->Size for the main viewport, == io.DisplaySize in most single-viewport applications)
  ImVec2 framebuffer_scale; // Amount of pixels for each unit of DisplaySize. Copied from viewport->FramebufferScale (== io.DisplayFramebufferScale for main viewport). Generally (1,1) on normal display, (2,2) on OSX with Retina display.
  ImGuiViewport* owner_viewport; // Viewport carrying the ImDrawData instance, might be of use to the renderer (generally not).
  ImVector_ImTextureDataPtr* textures; // List of textures to update. Most of the times the list is shared by all ImDrawData, has only 1 texture and it doesn't need any update. This almost always points to ImGui::GetPlatformIO().Textures[]. May be overridden or set to NULL if you want to manually update textures.
}

struct ImTextureRect {
  CUShort x; // Upper-left coordinates of rectangle to update
  CUShort y; // Upper-left coordinates of rectangle to update
  CUShort w; // Size of rectangle to update (in pixels)
  CUShort h; // Size of rectangle to update (in pixels)
}

struct ImTextureData {
  //------------------------------------------ core / backend ---------------------------------------
  CInt unique_id; // w    -   // [DEBUG] Sequential index to facilitate identifying a texture when debugging/printing. Unique per atlas.
  ImTextureStatus status; // rw   rw  // ImTextureStatus_OK/_WantCreate/_WantUpdates/_WantDestroy. Always use SetStatus() to modify!
  void* backend_user_data; // -    rw  // Convenience storage for backend. Some backends may have enough with TexID.
  ImTextureID tex_id; // r    w   // Backend-specific texture identifier. Always use SetTexID() to modify! The identifier will stored in ImDrawCmd::GetTexID() and passed to backend's RenderDrawData function.
  ImTextureFormat format; // w    r   // ImTextureFormat_RGBA32 (default) or ImTextureFormat_Alpha8
  CInt width; // w    r   // Texture width
  CInt height; // w    r   // Texture height
  CInt bytes_per_pixel; // w    r   // 4 or 1
  CUChar* pixels; // w    r   // Pointer to buffer holding 'Width*Height' pixels and 'Width*Height*BytesPerPixels' bytes.
  ImTextureRect used_rect; // w    r   // Bounding box encompassing all past and queued Updates[].
  ImTextureRect update_rect; // w    r   // Bounding box encompassing all queued Updates[].
  ImVector_ImTextureRect updates; // w    r   // Array of individual updates.
  CInt unused_frames; // w    r   // In order to facilitate handling Status==WantDestroy in some backend: this is a count successive frames where the texture was not used. Always >0 when Status==WantDestroy.
  CUShort ref_count; // w    r   // Number of contexts using this texture. Used during backend shutdown.
  bool use_colors; // w    r   // Tell whether our texture data is known to use colors (rather than just white + alpha).
  bool want_destroy_next_frame; // rw   -   // [Internal] Queued to set ImTextureStatus_WantDestroy next frame. May still be used in the current frame.
}

struct ImFontConfig {
  // Data Source
  CChar[40] name; // <auto>   // Name (strictly to ease debugging, hence limited size buffer)
  void* font_data; //          // TTF/OTF data
  CInt font_data_size; //          // TTF/OTF data size
  bool font_data_owned_by_atlas; // true     // TTF/OTF data ownership taken by the owner ImFontAtlas (will delete memory itself). SINCE 1.92, THE DATA NEEDS TO PERSIST FOR WHOLE DURATION OF ATLAS.

  // Options
  bool merge_mode; // false    // Merge into previous ImFont, so you can combine multiple inputs font into one ImFont (e.g. ASCII font + icons + Japanese glyphs). You may want to use GlyphOffset.y when merge font of different heights.
  bool pixel_snap_h; // false    // Align every glyph AdvanceX to pixel boundaries. Prevents fractional font size from working correctly! Useful e.g. if you are merging a non-pixel aligned font with the default font. If enabled, OversampleH/V will default to 1.
  ImS8 oversample_h; // 0 (2)    // Rasterize at higher quality for sub-pixel positioning. 0 == auto == 1 or 2 depending on size. Note the difference between 2 and 3 is minimal. You can reduce this to 1 for large glyphs save memory. Read https://github.com/nothings/stb/blob/master/tests/oversample/README.md for details.
  ImS8 oversample_v; // 0 (1)    // Rasterize at higher quality for sub-pixel positioning. 0 == auto == 1. This is not really useful as we don't use sub-pixel positions on the Y axis.
  ImWchar ellipsis_char; // 0        // Explicitly specify Unicode codepoint of ellipsis character. When fonts are being merged first specified ellipsis will be used.
  float size_pixels; //          // Output size in pixels for rasterizer (more or less maps to the resulting font height).
  ImWchar* glyph_ranges; // NULL     // *LEGACY* THE ARRAY DATA NEEDS TO PERSIST AS LONG AS THE FONT IS ALIVE. Pointer to a user-provided list of Unicode range (2 value per range, values are inclusive, zero-terminated list).
  ImWchar* glyph_exclude_ranges; // NULL     // Pointer to a small user-provided list of Unicode ranges (2 value per range, values are inclusive, zero-terminated list). This is very close to GlyphRanges[] but designed to exclude ranges from a font source, when merging fonts with overlapping glyphs. Use "Input Glyphs Overlap Detection Tool" to find about your overlapping ranges.

  //ImVec2        GlyphExtraSpacing;      // 0, 0     // (REMOVED AT IT SEEMS LARGELY OBSOLETE. PLEASE REPORT IF YOU WERE USING THIS). Extra spacing (in pixels) between glyphs when rendered: essentially add to glyph->AdvanceX. Only X axis is supported for now.
  ImVec2 glyph_offset; // 0, 0     // Offset (in pixels) all glyphs from this font input. Absolute value for default size, other sizes will scale this value.
  float glyph_min_advance_x; // 0        // Minimum AdvanceX for glyphs, set Min to align font icons, set both Min/Max to enforce mono-space font. Absolute value for default size, other sizes will scale this value.
  float glyph_max_advance_x; // FLT_MAX  // Maximum AdvanceX for glyphs
  float glyph_extra_advance_x; // 0        // Extra spacing (in pixels) between glyphs. Please contact us if you are using this. // FIXME-NEWATLAS: Intentionally unscaled
  ImU32 font_no; // 0        // Index of font within TTF/OTF file
  CUInt font_loader_flags; // 0        // Settings for custom font builder. THIS IS BUILDER IMPLEMENTATION DEPENDENT. Leave as zero if unsure.

  //unsigned int  FontBuilderFlags;       // --       // [Renamed in 1.92] Use FontLoaderFlags.
  float rasterizer_multiply; // 1.0f     // Linearly brighten (>1.0f) or darken (<1.0f) font output. Brightening small fonts may be a good workaround to make them more readable. This is a silly thing we may remove in the future.
  float rasterizer_density; // 1.0f     // [LEGACY: this only makes sense when ImGuiBackendFlags_RendererHasTextures is not supported] DPI scale multiplier for rasterization. Not altering other font metrics: makes it easy to swap between e.g. a 100% and a 400% fonts for a zooming display, or handle Retina screen. IMPORTANT: If you change this it is expected that you increase/decrease font scale roughly to the inverse of this, otherwise quality may look lowered.
  float extra_size_scale; // 1.0f     // Extra rasterizer scale over SizePixels.

  // [Internal]
  ImFontFlags flags; // Font flags (don't use just yet, will be exposed in upcoming 1.92.X updates)
  ImFont* dst_font; // Target font (as we merging fonts, multiple ImFontConfig may target the same font)
  ImFontLoader* font_loader; // Custom font backend for this source (default source is the one stored in ImFontAtlas)
  void* font_loader_data; // Font loader opaque storage (per font config)
  bool pixel_snap_v; // true    // [Obsoleted in 1.91.6] Align Scaled GlyphOffset.y to pixel boundaries.
}

struct ImFontGlyph {
  CUInt colored; // Flag to indicate glyph is colored and should generally ignore tinting (make it usable with no shift on little-endian as this is used in loops)
  CUInt visible; // Flag to indicate glyph has no visible pixels (e.g. space). Allow early out when rendering.
  CUInt source_idx; // Index of source in parent font
  CUInt codepoint; // 0x0000..0x10FFFF
  float advance_x; // Horizontal distance to advance cursor/layout position.
  float x0; // Glyph corners. Offsets from current cursor/layout position.
  float y0; // Glyph corners. Offsets from current cursor/layout position.
  float x1; // Glyph corners. Offsets from current cursor/layout position.
  float y1; // Glyph corners. Offsets from current cursor/layout position.
  float u0; // Texture coordinates for the current value of ImFontAtlas->TexRef. Cached equivalent of calling GetCustomRect() with PackId.
  float v0; // Texture coordinates for the current value of ImFontAtlas->TexRef. Cached equivalent of calling GetCustomRect() with PackId.
  float u1; // Texture coordinates for the current value of ImFontAtlas->TexRef. Cached equivalent of calling GetCustomRect() with PackId.
  float v1; // Texture coordinates for the current value of ImFontAtlas->TexRef. Cached equivalent of calling GetCustomRect() with PackId.
  CInt pack_id; // [Internal] ImFontAtlasRectId value (FIXME: Cold data, could be moved elsewhere?)
}

struct ImFontGlyphRangesBuilder {
  ImVector_ImU32 used_chars; // Store 1-bit per Unicode code point (0=unused, 1=used)
}

struct ImFontAtlasRect {
  CUShort x; // Position (in current texture)
  CUShort y; // Position (in current texture)
  CUShort w; // Size
  CUShort h; // Size
  ImVec2 uv0; // UV coordinates (in current texture)
  ImVec2 uv1; // UV coordinates (in current texture)
}

struct ImFontAtlas {
  // Input
  ImFontAtlasFlags flags; // Build flags (see ImFontAtlasFlags_)
  ImTextureFormat tex_desired_format; // Desired texture format (default to ImTextureFormat_RGBA32 but may be changed to ImTextureFormat_Alpha8).
  CInt tex_glyph_padding; // FIXME: Should be called "TexPackPadding". Padding between glyphs within texture in pixels. Defaults to 1. If your rendering method doesn't rely on bilinear filtering you may set this to 0 (will also need to set AntiAliasedLinesUseTex = false).
  CInt tex_min_width; // Minimum desired texture width. Must be a power of two. Default to 512.
  CInt tex_min_height; // Minimum desired texture height. Must be a power of two. Default to 128.
  CInt tex_max_width; // Maximum desired texture width. Must be a power of two. Default to 8192.
  CInt tex_max_height; // Maximum desired texture height. Must be a power of two. Default to 8192.
  void* user_data; // Store your own atlas related user-data (if e.g. you have multiple font atlas).
  union {
    ImTextureRef tex_ref;
    ImTextureRef tex_id;
  }
  ImTextureData* tex_data; // Latest texture.

  // [Internal]
  ImVector_ImTextureDataPtr tex_list; // Texture list (most often TexList.Size == 1). TexData is always == TexList.back(). DO NOT USE DIRECTLY, USE GetDrawData().Textures[]/GetPlatformIO().Textures[] instead!
  bool locked; // Marked as locked during ImGui::NewFrame()..EndFrame() scope if TexUpdates are not supported. Any attempt to modify the atlas will assert.
  bool renderer_has_textures; // Copy of (BackendFlags & ImGuiBackendFlags_RendererHasTextures) from supporting context.
  bool tex_is_built; // Set when texture was built matching current font input. Mostly useful for legacy IsBuilt() call.
  bool tex_pixels_use_colors; // Tell whether our texture data is known to use colors (rather than just alpha channel), in order to help backend select a format or conversion process.
  ImVec2 tex_uv_scale; // = (1.0f/TexData->TexWidth, 1.0f/TexData->TexHeight). May change as new texture gets created.
  ImVec2 tex_uv_white_pixel; // Texture coordinates to a white pixel. May change as new texture gets created.
  ImVector_ImFontPtr fonts; // Hold all the fonts returned by AddFont*. Fonts[0] is the default font upon calling ImGui::NewFrame(), use ImGui::PushFont()/PopFont() to change the current font.
  ImVector_ImFontConfig sources; // Source/configuration data
  ImVec4[IM_DRAWLIST_TEX_LINES_WIDTH_MAX+1] tex_uv_lines; // UVs for baked anti-aliased lines
  CInt tex_next_unique_id; // Next value to be stored in TexData->UniqueID
  CInt font_next_unique_id; // Next value to be stored in ImFont->FontID
  ImVector_ImDrawListSharedDataPtr draw_list_shared_datas; // List of users for this atlas. Typically one per Dear ImGui context.
  ImFontAtlasBuilder* builder; // Opaque interface to our data that doesn't need to be public and may be discarded when rebuilding.
  ImFontLoader* font_loader; // Font loader opaque interface (default to use FreeType when IMGUI_ENABLE_FREETYPE is defined, otherwise default to use stb_truetype). Use SetFontLoader() to change this at runtime.
  ZString font_loader_name; // Font loader name (for display e.g. in About box) == FontLoader->Name
  void* font_loader_data; // Font backend opaque storage
  CUInt font_loader_flags; // Shared flags (for all fonts) for font loader. THIS IS BUILD IMPLEMENTATION DEPENDENT (e.g. Per-font override is also available in ImFontConfig).
  CInt ref_count; // Number of contexts using this atlas
  ImGuiContext* owner_context; // Context which own the atlas will be in charge of updating and destroying it.

  // Legacy: You can request your rectangles to be mapped as font glyph (given a font + Unicode point), so you can render e.g. custom colorful icons and use them as regular glyphs. --> Prefer using a custom ImFontLoader.
  ImFontAtlasRect temp_rect; // For old GetCustomRectByIndex() API
}

struct ImFontBaked {
  // [Internal] Members: Hot ~20/24 bytes (for CalcTextSize)
  ImVector_float index_advance_x; // 12-16 // out // Sparse. Glyphs->AdvanceX in a directly indexable way (cache-friendly for CalcTextSize functions which only this info, and are often bottleneck in large UI).
  float fallback_advance_x; // 4     // out // FindGlyph(FallbackChar)->AdvanceX
  float size; // 4     // in  // Height of characters/line, set during loading (doesn't change after loading)
  float rasterizer_density; // 4     // in  // Density this is baked at

  // [Internal] Members: Hot ~28/36 bytes (for RenderText loop)
  ImVector_ImU16 index_lookup; // 12-16 // out // Sparse. Index glyphs by Unicode code-point.
  ImVector_ImFontGlyph glyphs; // 12-16 // out // All glyphs.
  CInt fallback_glyph_index; // 4     // out // Index of FontFallbackChar

  // [Internal] Members: Cold
  float ascent; // 4+4   // out // Ascent: distance from top to bottom of e.g. 'A' [0..FontSize] (unscaled)

  // [Internal] Members: Cold
  float descent; // 4+4   // out // Ascent: distance from top to bottom of e.g. 'A' [0..FontSize] (unscaled)
  CUInt metrics_total_surface; // 3  // out // Total surface in pixels to get an idea of the font rasterization/texture cost (not exact, we approximate the cost of padding between glyphs)
  CUInt want_destroy; // 0  //     // Queued for destroy
  CUInt load_no_fallback; // 0  //     // Disable loading fallback in lower-level calls.
  CUInt load_no_render_on_layout; // 0  //     // Enable a two-steps mode where CalcTextSize() calls will load AdvanceX *without* rendering/packing glyphs. Only advantageous if you know that the glyph is unlikely to actually be rendered, otherwise it is slower because we'd do one query on the first CalcTextSize and one query on the first Draw.
  CInt last_used_frame; // 4  //     // Record of that time this was bounds
  ImGuiID baked_id; // 4     //     // Unique ID for this baked storage
  ImFont* owner_font; // 4-8   // in  // Parent font
  void* font_loader_datas; // 4-8   //     // Font loader opaque storage (per baked font * sources): single contiguous buffer allocated by imgui, passed to loader.
}

struct ImFont {
  // [Internal] Members: Hot ~12-20 bytes
  ImFontBaked* last_baked; // 4-8   // Cache last bound baked. NEVER USE DIRECTLY. Use GetFontBaked().
  ImFontAtlas* owner_atlas; // 4-8   // What we have been loaded into.
  ImFontFlags flags; // 4     // Font flags.
  float current_rasterizer_density; // Current rasterizer density. This is a varying state of the font.

  // [Internal] Members: Cold ~24-52 bytes
  // Conceptually Sources[] is the list of font sources merged to create this font.
  ImGuiID font_id; // Unique identifier for the font
  float legacy_size; // 4     // in  // Font size passed to AddFont(). Use for old code calling PushFont() expecting to use that size. (use ImGui::GetFontBaked() to get font baked at current bound size).
  ImVector_ImFontConfigPtr sources; // 16    // in  // List of sources. Pointers within OwnerAtlas->Sources[]
  ImWchar ellipsis_char; // 2-4   // out // Character used for ellipsis rendering ('...'). If you ever want to temporarily swap this for an alternative/dummy char, make sure to clear EllipsisAutoBake.
  ImWchar fallback_char; // 2-4   // out // Character used if a glyph isn't found (U+FFFD, '?')
  ImU8[(IM_UNICODE_CODEPOINT_MAX +1)/8192/8] used8k_pages_map; // 1 bytes if ImWchar=ImWchar16, 17 bytes if ImWchar==ImWchar32. Store 1-bit for each block of 8K codepoints that has one active glyph. This is mainly used to facilitate iterations across all used codepoints.
  bool ellipsis_auto_bake; // 1     //     // Mark when the "..." glyph (== EllipsisChar) needs to be generated by combining multiple '.'.
  ImGuiStorage remap_pairs; // 16    //     // Remapping pairs when using AddRemapChar(), otherwise empty.
  float scale; // 4     // in  // Legacy base font scale (~1.0f), multiplied by the per-window font scale which you can adjust with SetWindowFontScale()
}

struct ImGuiViewport {
  ImGuiID id; // Unique identifier for the viewport
  ImGuiViewportFlags flags; // See ImGuiViewportFlags_
  ImVec2 pos; // Main Area: Position of the viewport (Dear ImGui coordinates are the same as OS desktop/native coordinates)
  ImVec2 size; // Main Area: Size of the viewport.
  ImVec2 framebuffer_scale; // Density of the viewport for Retina display (always 1,1 on Windows, may be 2,2 etc on macOS/iOS). This will affect font rasterizer density.
  ImVec2 work_pos; // Work Area: Position of the viewport minus task bars, menus bars, status bars (>= Pos)
  ImVec2 work_size; // Work Area: Size of the viewport minus task bars, menu bars, status bars (<= Size)

  // Platform/Backend Dependent Data
  void* platform_handle; // void* to hold higher-level, platform window handle (e.g. HWND, GLFWWindow*, SDL_Window*)
  void* platform_handle_raw; // void* to hold lower-level, platform-native window handle (under Win32 this is expected to be a HWND, unused for other platforms)
}

// Optional: Access OS clipboard
// (default to use native Win32 clipboard on Windows, otherwise uses a private clipboard. Override to access OS clipboard on other architectures)
alias ImGuiPlatformIO_Platform_GetClipboardTextFn = fn ZString(ImGuiContext* ctx); // Should return NULL on failure (e.g. clipboard data is not text).
alias ImGuiPlatformIO_Platform_SetClipboardTextFn = fn void(ImGuiContext* ctx, ZString text);

// Optional: Open link/folder/file in OS Shell
// (default to use ShellExecuteW() on Windows, system() on Linux/Mac. expected to return false on failure, but some platforms may always return true)
alias ImGuiPlatformIO_Platform_OpenInShellFn = fn bool(ImGuiContext* ctx, ZString path);

// Optional: Notify OS Input Method Editor of the screen position of your cursor for text input position (e.g. when using Japanese/Chinese IME on Windows)
// (default to use native imm32 api on Windows)
alias ImGuiPlatformIO_Platform_SetImeDataFn = fn void(ImGuiContext* ctx, ImGuiViewport* viewport, ImGuiPlatformImeData* data);
struct ImGuiPlatformIO {
  // Optional: Access OS clipboard
  // (default to use native Win32 clipboard on Windows, otherwise uses a private clipboard. Override to access OS clipboard on other architectures)
  ImGuiPlatformIO_Platform_GetClipboardTextFn platform_get_clipboard_text_fn; // Should return NULL on failure (e.g. clipboard data is not text).
  ImGuiPlatformIO_Platform_SetClipboardTextFn platform_set_clipboard_text_fn;
  void* platform_clipboard_user_data;

  // Optional: Open link/folder/file in OS Shell
  // (default to use ShellExecuteW() on Windows, system() on Linux/Mac. expected to return false on failure, but some platforms may always return true)
  ImGuiPlatformIO_Platform_OpenInShellFn platform_open_in_shell_fn;
  void* platform_open_in_shell_user_data;

  // Optional: Notify OS Input Method Editor of the screen position of your cursor for text input position (e.g. when using Japanese/Chinese IME on Windows)
  // (default to use native imm32 api on Windows)
  ImGuiPlatformIO_Platform_SetImeDataFn platform_set_ime_data_fn;
  void* platform_ime_user_data;

  // Optional: Platform locale
  // [Experimental] Configure decimal point e.g. '.' or ',' useful for some languages (e.g. German), generally pulled from *localeconv()->decimal_point
  ImWchar platform_locale_decimal_point; // '.'

  // Optional: Maximum texture size supported by renderer (used to adjust how we size textures). 0 if not known.
  CInt renderer_texture_max_width;
  CInt renderer_texture_max_height;

  // Written by some backends during ImGui_ImplXXXX_RenderDrawData() call to point backend_specific ImGui_ImplXXXX_RenderState* structure.
  void* renderer_render_state;

  // Standard draw callbacks provided by renderer backend.
  ImDrawCallback draw_callback_reset_render_state; // Request to reset the graphics/render state.
  ImDrawCallback draw_callback_set_sampler_linear; // Request backend to set texture sampling to Linear.
  ImDrawCallback draw_callback_set_sampler_nearest; // Request backend to set texture sampling to Nearest/Point.

  // Textures list (the list is updated by calling ImGui::EndFrame or ImGui::Render)
  // The ImGui_ImplXXXX_RenderDrawData() function of each backend generally access this via ImDrawData::Textures which points to this. The array is available here mostly because backends will want to destroy textures on shutdown.
  ImVector_ImTextureDataPtr textures; // List of textures used by Dear ImGui (most often 1) + contents of external texture list is automatically appended into this.
}

struct ImGuiPlatformImeData {
  bool want_visible; // A widget wants the IME to be visible.
  bool want_text_input; // A widget wants text input, not necessarily IME to be visible. This is automatically set to the upcoming value of io.WantTextInput.
  ImVec2 input_pos; // Position of input cursor (for IME).
  float input_line_height; // Line height (for IME).
  ImGuiID viewport_id; // ID of platform window/viewport.
}

