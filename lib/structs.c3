module imgui;

alias ImDrawListSharedData = void*;

alias ImFontAtlasBuilder = void*;

alias ImFontLoader = void*;

alias ImGuiContext = void*;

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
  ImTextureData* tex_data;
  ImTextureID tex_id;
}

struct ImGuiTableSortSpecs {
  ImGuiTableColumnSortSpecs* specs;
  CInt specs_count;
  bool specs_dirty;
}

struct ImGuiTableColumnSortSpecs {
  ImGuiID column_user_id;
  ImS16 column_index;
  ImS16 sort_order;
  ImGuiSortDirection sort_direction;
}

struct ImVector_ImGuiTextRange {
  CInt size;
  CInt capacity;
  ImGuiTextFilter_ImGuiTextRange* data;
}

struct ImVector_char {
  CInt size;
  CInt capacity;
  CChar* data;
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
  float font_size_base;
  float font_scale_main;
  float font_scale_dpi;
  float alpha;
  float disabled_alpha;
  ImVec2 window_padding;
  float window_rounding;
  float window_border_size;
  float window_border_hover_padding;
  ImVec2 window_min_size;
  ImVec2 window_title_align;
  ImGuiDir window_menu_button_position;
  float child_rounding;
  float child_border_size;
  float popup_rounding;
  float popup_border_size;
  ImVec2 frame_padding;
  float frame_rounding;
  float frame_border_size;
  ImVec2 item_spacing;
  ImVec2 item_inner_spacing;
  ImVec2 cell_padding;
  ImVec2 touch_extra_padding;
  float indent_spacing;
  float columns_min_spacing;
  float scrollbar_size;
  float scrollbar_rounding;
  float scrollbar_padding;
  float grab_min_size;
  float grab_rounding;
  float log_slider_deadzone;
  float image_rounding;
  float image_border_size;
  float tab_rounding;
  float tab_border_size;
  float tab_min_width_base;
  float tab_min_width_shrink;
  float tab_close_button_min_width_selected;
  float tab_close_button_min_width_unselected;
  float tab_bar_border_size;
  float tab_bar_overline_size;
  float table_angled_headers_angle;
  ImVec2 table_angled_headers_text_align;
  ImGuiTreeNodeFlags tree_lines_flags;
  float tree_lines_size;
  float tree_lines_rounding;
  float drag_drop_target_rounding;
  float drag_drop_target_border_size;
  float drag_drop_target_padding;
  float color_marker_size;
  ImGuiDir color_button_position;
  ImVec2 button_text_align;
  ImVec2 selectable_text_align;
  float separator_size;
  float separator_text_border_size;
  ImVec2 separator_text_align;
  ImVec2 separator_text_padding;
  ImVec2 display_window_padding;
  ImVec2 display_safe_area_padding;
  float mouse_cursor_scale;
  bool anti_aliased_lines;
  bool anti_aliased_lines_use_tex;
  bool anti_aliased_fill;
  float curve_tessellation_tol;
  float circle_tessellation_max_error;
  ImVec4[ImGuiCol.COUNT] colors;
  float hover_stationary_delay;
  float hover_delay_short;
  float hover_delay_normal;
  ImGuiHoveredFlags hover_flags_for_tooltip_mouse;
  ImGuiHoveredFlags hover_flags_for_tooltip_nav;
  float main_scale;
  float next_frame_font_size_base;
}

struct ImGuiKeyData {
  bool down;
  float down_duration;
  float down_duration_prev;
  float analog_value;
}

alias ImGuiIO_GetClipboardTextFn = fn CChar*(void* user_data);
alias ImGuiIO_SetClipboardTextFn = fn void(void* user_data, CChar* text);
struct ImGuiIO {
  ImGuiConfigFlags config_flags;
  ImGuiBackendFlags backend_flags;
  ImVec2 display_size;
  ImVec2 display_framebuffer_scale;
  float delta_time;
  float ini_saving_rate;
  CChar* ini_filename;
  CChar* log_filename;
  void* user_data;
  ImFontAtlas* fonts;
  ImFont* font_default;
  bool font_allow_user_scaling;
  bool config_nav_swap_gamepad_buttons;
  bool config_nav_move_set_mouse_pos;
  bool config_nav_capture_keyboard;
  bool config_nav_escape_clear_focus_item;
  bool config_nav_escape_clear_focus_window;
  bool config_nav_cursor_visible_auto;
  bool config_nav_cursor_visible_always;
  bool mouse_draw_cursor;
  bool config_mac_osx_behaviors;
  bool config_input_trickle_event_queue;
  bool config_input_text_cursor_blink;
  bool config_input_text_enter_keep_active;
  bool config_drag_click_to_input_text;
  bool config_windows_resize_from_edges;
  bool config_windows_move_from_title_bar_only;
  bool config_windows_copy_contents_with_ctrl_c;
  bool config_scrollbar_scroll_by_page;
  float config_memory_compact_timer;
  float mouse_double_click_time;
  float mouse_double_click_max_dist;
  float mouse_drag_threshold;
  float key_repeat_delay;
  float key_repeat_rate;
  bool config_error_recovery;
  bool config_error_recovery_enable_assert;
  bool config_error_recovery_enable_debug_log;
  bool config_error_recovery_enable_tooltip;
  bool config_debug_is_debugger_present;
  bool config_debug_highlight_id_conflicts;
  bool config_debug_highlight_id_conflicts_show_item_picker;
  bool config_debug_begin_return_value_once;
  bool config_debug_begin_return_value_loop;
  bool config_debug_ignore_focus_loss;
  bool config_debug_ini_settings;
  CChar* backend_platform_name;
  CChar* backend_renderer_name;
  void* backend_platform_user_data;
  void* backend_renderer_user_data;
  void* backend_language_user_data;
  bool want_capture_mouse;
  bool want_capture_keyboard;
  bool want_text_input;
  bool want_set_mouse_pos;
  bool want_save_ini_settings;
  bool nav_active;
  bool nav_visible;
  float framerate;
  CInt metrics_render_vertices;
  CInt metrics_render_indices;
  CInt metrics_render_windows;
  CInt metrics_active_windows;
  ImVec2 mouse_delta;
  ImGuiContext* ctx;
  ImVec2 mouse_pos;
  bool[5] mouse_down;
  float mouse_wheel;
  float mouse_wheel_h;
  ImGuiMouseSource mouse_source;
  bool key_ctrl;
  bool key_shift;
  bool key_alt;
  bool key_super;
  ImGuiKeyChord key_mods;
  ImGuiKeyData[ImGuiKey.NAMED_KEY_COUNT] keys_data;
  bool want_capture_mouse_unless_popup_close;
  ImVec2 mouse_pos_prev;
  ImVec2[5] mouse_clicked_pos;
  double[5] mouse_clicked_time;
  bool[5] mouse_clicked;
  bool[5] mouse_double_clicked;
  ImU16[5] mouse_clicked_count;
  ImU16[5] mouse_clicked_last_count;
  bool[5] mouse_released;
  double[5] mouse_released_time;
  bool[5] mouse_down_owned;
  bool[5] mouse_down_owned_unless_popup_close;
  bool mouse_wheel_request_axis_swap;
  bool mouse_ctrl_left_as_right_click;
  float[5] mouse_down_duration;
  float[5] mouse_down_duration_prev;
  float[5] mouse_drag_max_distance_sqr;
  float pen_pressure;
  bool app_focus_lost;
  bool app_accepting_events;
  ImWchar16 input_queue_surrogate;
  ImVector_ImWchar input_queue_characters;
  float font_global_scale;
  ImGuiIO_GetClipboardTextFn get_clipboard_text_fn;
  ImGuiIO_SetClipboardTextFn set_clipboard_text_fn;
  void* clipboard_user_data;
}

struct ImGuiInputTextCallbackData {
  ImGuiContext* ctx;
  ImGuiInputTextFlags event_flag;
  ImGuiInputTextFlags flags;
  void* user_data;
  ImGuiID id;
  ImGuiKey event_key;
  ImWchar event_char;
  bool event_activated;
  bool buf_dirty;
  CChar* buf;
  CInt buf_text_len;
  CInt buf_size;
  CInt cursor_pos;
  CInt selection_start;
  CInt selection_end;
}

struct ImGuiSizeCallbackData {
  void* user_data;
  ImVec2 pos;
  ImVec2 current_size;
  ImVec2 desired_size;
}

struct ImGuiPayload {
  void* data;
  CInt data_size;
  ImGuiID source_id;
  ImGuiID source_parent_id;
  CInt data_frame_count;
  CChar[32+1] data_type;
  bool preview;
  bool delivery;
}

struct ImGuiTextFilter_ImGuiTextRange {
  CChar* b;
  CChar* e;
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
  ImVector_ImGuiStoragePair data;
}

struct ImGuiListClipper {
  CInt display_start;
  CInt display_end;
  CInt user_index;
  CInt items_count;
  float items_height;
  ImGuiListClipperFlags flags;
  double start_pos_y;
  double start_seek_offset_y;
  ImGuiContext* ctx;
  void* temp_data;
}

struct ImColor {
  ImVec4 value;
}

struct ImGuiMultiSelectIO {
  ImVector_ImGuiSelectionRequest requests;
  ImGuiSelectionUserData range_src_item;
  ImGuiSelectionUserData nav_id_item;
  bool nav_id_selected;
  bool range_src_reset;
  CInt items_count;
}

struct ImGuiSelectionRequest {
  ImGuiSelectionRequestType type;
  bool selected;
  ImS8 range_direction;
  ImGuiSelectionUserData range_first_item;
  ImGuiSelectionUserData range_last_item;
}

alias ImGuiSelectionBasicStorage_AdapterIndexToStorageId = fn ImGuiID(ImGuiSelectionBasicStorage* self, CInt idx);
struct ImGuiSelectionBasicStorage {
  CInt size;
  bool preserve_order;
  void* user_data;
  ImGuiSelectionBasicStorage_AdapterIndexToStorageId adapter_index_to_storage_id;
  CInt selection_order;
  ImGuiStorage storage;
}

alias ImGuiSelectionExternalStorage_AdapterSetItemSelected = fn void(ImGuiSelectionExternalStorage* self, CInt idx, bool selected);
struct ImGuiSelectionExternalStorage {
  void* user_data;
  ImGuiSelectionExternalStorage_AdapterSetItemSelected adapter_set_item_selected;
}

struct ImDrawCmd {
  ImVec4 clip_rect;
  ImTextureRef tex_ref;
  CUInt vtx_offset;
  CUInt idx_offset;
  CUInt elem_count;
  ImDrawCallback user_callback;
  void* user_callback_data;
  CInt user_callback_data_size;
  CInt user_callback_data_offset;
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
  CInt current;
  CInt count;
  ImVector_ImDrawChannel channels;
}

struct ImDrawList {
  ImVector_ImDrawCmd cmd_buffer;
  ImVector_ImDrawIdx idx_buffer;
  ImVector_ImDrawVert vtx_buffer;
  ImDrawListFlags flags;
  CUInt vtx_current_idx;
  ImDrawListSharedData* data;
  ImDrawVert* vtx_write_ptr;
  ImDrawIdx* idx_write_ptr;
  ImVector_ImVec2 path;
  ImDrawCmdHeader cmd_header;
  ImDrawListSplitter splitter;
  ImVector_ImVec4 clip_rect_stack;
  ImVector_ImTextureRef texture_stack;
  ImVector_ImU8 callbacks_data_buf;
  float fringe_scale;
  CChar* owner_name;
}

struct ImDrawData {
  bool valid;
  CInt cmd_lists_count;
  CInt total_idx_count;
  CInt total_vtx_count;
  ImVector_ImDrawListPtr cmd_lists;
  ImVec2 display_pos;
  ImVec2 display_size;
  ImVec2 framebuffer_scale;
  ImGuiViewport* owner_viewport;
  ImVector_ImTextureDataPtr* textures;
}

struct ImTextureRect {
  CUShort x;
  CUShort y;
  CUShort w;
  CUShort h;
}

struct ImTextureData {
  CInt unique_id;
  ImTextureStatus status;
  void* backend_user_data;
  ImTextureID tex_id;
  ImTextureFormat format;
  CInt width;
  CInt height;
  CInt bytes_per_pixel;
  CUChar* pixels;
  ImTextureRect used_rect;
  ImTextureRect update_rect;
  ImVector_ImTextureRect updates;
  CInt unused_frames;
  CUShort ref_count;
  bool use_colors;
  bool want_destroy_next_frame;
}

struct ImFontConfig {
  CChar[40] name;
  void* font_data;
  CInt font_data_size;
  bool font_data_owned_by_atlas;
  bool merge_mode;
  bool pixel_snap_h;
  ImS8 oversample_h;
  ImS8 oversample_v;
  ImWchar ellipsis_char;
  float size_pixels;
  ImWchar* glyph_ranges;
  ImWchar* glyph_exclude_ranges;
  ImVec2 glyph_offset;
  float glyph_min_advance_x;
  float glyph_max_advance_x;
  float glyph_extra_advance_x;
  ImU32 font_no;
  CUInt font_loader_flags;
  float rasterizer_multiply;
  float rasterizer_density;
  float extra_size_scale;
  ImFontFlags flags;
  ImFont* dst_font;
  ImFontLoader* font_loader;
  void* font_loader_data;
  bool pixel_snap_v;
}

struct ImFontGlyph {
  CUInt colored;
  CUInt visible;
  CUInt source_idx;
  CUInt codepoint;
  float advance_x;
  float x0;
  float y0;
  float x1;
  float y1;
  float u0;
  float v0;
  float u1;
  float v1;
  CInt pack_id;
}

struct ImFontGlyphRangesBuilder {
  ImVector_ImU32 used_chars;
}

struct ImFontAtlasRect {
  CUShort x;
  CUShort y;
  CUShort w;
  CUShort h;
  ImVec2 uv0;
  ImVec2 uv1;
}

struct ImFontAtlas {
  ImFontAtlasFlags flags;
  ImTextureFormat tex_desired_format;
  CInt tex_glyph_padding;
  CInt tex_min_width;
  CInt tex_min_height;
  CInt tex_max_width;
  CInt tex_max_height;
  void* user_data;
  union {
    ImTextureRef tex_ref;
    ImTextureRef tex_id;
  }
  ImTextureData* tex_data;
  ImVector_ImTextureDataPtr tex_list;
  bool locked;
  bool renderer_has_textures;
  bool tex_is_built;
  bool tex_pixels_use_colors;
  ImVec2 tex_uv_scale;
  ImVec2 tex_uv_white_pixel;
  ImVector_ImFontPtr fonts;
  ImVector_ImFontConfig sources;
  ImVec4[IM_DRAWLIST_TEX_LINES_WIDTH_MAX+1] tex_uv_lines;
  CInt tex_next_unique_id;
  CInt font_next_unique_id;
  ImVector_ImDrawListSharedDataPtr draw_list_shared_datas;
  ImFontAtlasBuilder* builder;
  ImFontLoader* font_loader;
  CChar* font_loader_name;
  void* font_loader_data;
  CUInt font_loader_flags;
  CInt ref_count;
  ImGuiContext* owner_context;
  ImFontAtlasRect temp_rect;
  ImFontAtlasRect temp_rect;
}

struct ImFontBaked {
  ImVector_float index_advance_x;
  float fallback_advance_x;
  float size;
  float rasterizer_density;
  ImVector_ImU16 index_lookup;
  ImVector_ImFontGlyph glyphs;
  CInt fallback_glyph_index;
  float ascent;
  float descent;
  CUInt metrics_total_surface;
  CUInt want_destroy;
  CUInt load_no_fallback;
  CUInt load_no_render_on_layout;
  CInt last_used_frame;
  ImGuiID baked_id;
  ImFont* owner_font;
  void* font_loader_datas;
}

struct ImFont {
  ImFontBaked* last_baked;
  ImFontAtlas* owner_atlas;
  ImFontFlags flags;
  float current_rasterizer_density;
  ImGuiID font_id;
  float legacy_size;
  ImVector_ImFontConfigPtr sources;
  ImWchar ellipsis_char;
  ImWchar fallback_char;
  ImU8[(IM_UNICODE_CODEPOINT_MAX +1)/8192/8] used8k_pages_map;
  bool ellipsis_auto_bake;
  ImGuiStorage remap_pairs;
  float scale;
}

struct ImGuiViewport {
  ImGuiID id;
  ImGuiViewportFlags flags;
  ImVec2 pos;
  ImVec2 size;
  ImVec2 framebuffer_scale;
  ImVec2 work_pos;
  ImVec2 work_size;
  void* platform_handle;
  void* platform_handle_raw;
}

alias ImGuiPlatformIO_Platform_GetClipboardTextFn = fn CChar*(ImGuiContext* ctx);
alias ImGuiPlatformIO_Platform_SetClipboardTextFn = fn void(ImGuiContext* ctx, CChar* text);
alias ImGuiPlatformIO_Platform_OpenInShellFn = fn bool(ImGuiContext* ctx, CChar* path);
alias ImGuiPlatformIO_Platform_SetImeDataFn = fn void(ImGuiContext* ctx, ImGuiViewport* viewport, ImGuiPlatformImeData* data);
struct ImGuiPlatformIO {
  ImGuiPlatformIO_Platform_GetClipboardTextFn platform_get_clipboard_text_fn;
  ImGuiPlatformIO_Platform_SetClipboardTextFn platform_set_clipboard_text_fn;
  void* platform_clipboard_user_data;
  ImGuiPlatformIO_Platform_OpenInShellFn platform_open_in_shell_fn;
  void* platform_open_in_shell_user_data;
  ImGuiPlatformIO_Platform_SetImeDataFn platform_set_ime_data_fn;
  void* platform_ime_user_data;
  ImWchar platform_locale_decimal_point;
  CInt renderer_texture_max_width;
  CInt renderer_texture_max_height;
  void* renderer_render_state;
  ImDrawCallback draw_callback_reset_render_state;
  ImDrawCallback draw_callback_set_sampler_linear;
  ImDrawCallback draw_callback_set_sampler_nearest;
  ImVector_ImTextureDataPtr textures;
}

struct ImGuiPlatformImeData {
  bool want_visible;
  bool want_text_input;
  ImVec2 input_pos;
  float input_line_height;
  ImGuiID viewport_id;
}

