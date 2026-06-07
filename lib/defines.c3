module imgui;

const IMGUI_VERSION = "1.92.8";
const IMGUI_VERSION_NUM = 19280;
const IMGUI_HAS_TABLE = true; // Added BeginTable() - from IMGUI_VERSION_NUM >= 18000
const IMGUI_HAS_TEXTURES = true; // Added ImGuiBackendFlags_RendererHasTextures - from IMGUI_VERSION_NUM >= 19198
const IMGUI_API = true;
const IMGUI_IMPL_API = IMGUI_API;
const IM_TEXTURE_ID_INVALID = (ImTextureID)0;
const IMGUI_PAYLOAD_TYPE_COLOR_3F = "_COL3F"; // float[3]: Standard type for colors, without alpha. User code may use this type.
const IMGUI_PAYLOAD_TYPE_COLOR_4F = "_COL4F"; // float[4]: Standard type for colors. User code may use this type.
const IM_UNICODE_CODEPOINT_INVALID = 0xFFFD; // Invalid Unicode code point (standard value).
const IM_UNICODE_CODEPOINT_MAX = 0xFFFF; // Maximum Unicode code point supported by this build.
const IM_COL32_R_SHIFT = 0;
const IM_COL32_G_SHIFT = 8;
const IM_COL32_B_SHIFT = 16;
const IM_COL32_A_SHIFT = 24;
const IM_COL32_A_MASK = 0xFF000000;
const IM_DRAWLIST_TEX_LINES_WIDTH_MAX = 32;
const IM_FONT_ATLAS_RECT_ID_INVALID = -1;
