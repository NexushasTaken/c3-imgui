module imgui;

alias ImDrawIdx = CUShort;

alias ImGuiID = CUInt;

alias ImS8 = CChar;

alias ImU8 = CUChar;

alias ImS16 = short;

alias ImU16 = CUShort;

alias ImS32 = CInt;

alias ImU32 = CUInt;

alias ImS64 = CLongLong;

alias ImU64 = CULongLong;

alias ImDrawTextFlags = CInt;

alias ImGuiKeyChord = CInt;

alias ImWchar32 = CUInt;

alias ImWchar16 = CUShort;

alias ImWchar = ImWchar16;

alias ImGuiSelectionUserData = ImS64;

alias ImGuiInputTextCallback = fn CInt(ImGuiInputTextCallbackData* data);

alias ImGuiSizeCallback = fn void(ImGuiSizeCallbackData* data);

alias ImGuiMemAllocFunc = fn void*(usz _sz, void* user_data);

alias ImGuiMemFreeFunc = fn void(void* ptr, void* user_data);

alias ImTextureID = ImU64;

alias ImDrawCallback = fn void(ImDrawList* parent_list, ImDrawCmd* cmd);

alias ImFontAtlasRectId = CInt;

alias ImFontAtlasCustomRect = ImFontAtlasRect;

alias ImFontAtlasCustomRect = ImFontAtlasRect;

