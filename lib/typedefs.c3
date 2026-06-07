module imgui;

alias ImDrawIdx = CUShort; // Default: 16-bit (for maximum compatibility with renderer backends)

// Scalar data types
alias ImGuiID = CUInt; // A unique ID used by widgets (typically the result of hashing a stack of string)
alias ImS8 = CChar; // 8-bit signed integer
alias ImU8 = CUChar; // 8-bit unsigned integer
alias ImS16 = short; // 16-bit signed integer
alias ImU16 = CUShort; // 16-bit unsigned integer
alias ImS32 = CInt; // 32-bit signed integer == int
alias ImU32 = CUInt; // 32-bit unsigned integer (often used to store packed colors)
alias ImS64 = CLongLong; // 64-bit signed integer
alias ImU64 = CULongLong; // 64-bit unsigned integer
alias ImDrawTextFlags = CInt; // -> enum ImDrawTextFlags_      // Internal, do not use!
alias ImGuiKeyChord = CInt; // -> ImGuiKey | ImGuiMod_XXX    // Flags: for IsKeyChordPressed(), Shortcut() etc. an ImGuiKey optionally OR-ed with one or more ImGuiMod_XXX values.

// Character types
// (we generally use UTF-8 encoded string in the API. This is storage specifically for a decoded character used for keyboard input and display)
alias ImWchar32 = CUInt; // A single decoded U32 character/code point. We encode them as multi bytes UTF-8 when used in strings.
alias ImWchar16 = CUShort; // A single decoded U16 character/code point. We encode them as multi bytes UTF-8 when used in strings.
alias ImWchar = ImWchar16;

// Multi-Selection item index or identifier when using BeginMultiSelect()
// - Used by SetNextItemSelectionUserData() + and inside ImGuiMultiSelectIO structure.
// - Most users are likely to use this store an item INDEX but this may be used to store a POINTER/ID as well. Read comments near ImGuiMultiSelectIO for details.
alias ImGuiSelectionUserData = ImS64;

// Callback and functions types
alias ImGuiInputTextCallback = fn CInt(ImGuiInputTextCallbackData* data); // Callback function for ImGui::InputText()
alias ImGuiSizeCallback = fn void(ImGuiSizeCallbackData* data); // Callback function for ImGui::SetNextWindowSizeConstraints()
alias ImGuiMemAllocFunc = fn void*(usz _sz, void* user_data); // Function signature for ImGui::SetAllocatorFunctions()
alias ImGuiMemFreeFunc = fn void(void* ptr, void* user_data); // Function signature for ImGui::SetAllocatorFunctions()
alias ImTextureID = ImU64; // Default: store up to 64-bits (any pointer or integer). A majority of backends are ok with that.
alias ImDrawCallback = fn void(ImDrawList* parent_list, ImDrawCmd* cmd);

// An opaque identifier to a rectangle in the atlas. -1 when invalid.
// The rectangle may move and UV may be invalidated, use GetCustomRect() to retrieve it.
alias ImFontAtlasRectId = CInt;

//-- OBSOLETED in 1.92.0: ImFontAtlasCustomRect becomes ImTextureRect
// - ImFontAtlasCustomRect::X,Y          --> ImTextureRect::x,y
// - ImFontAtlasCustomRect::Width,Height --> ImTextureRect::w,h
// - ImFontAtlasCustomRect::GlyphColored --> if you need to write to this, instead you can write to 'font->Glyphs.back()->Colored' after calling AddCustomRectFontGlyph()
// We could make ImTextureRect an union to use old names, but 1) this would be confusing 2) the fix is easy 3) ImFontAtlasCustomRect was always a rather esoteric api.
alias ImFontAtlasCustomRect = ImFontAtlasRect;
