// dear imgui: Null Platform+Renderer Backends
// This is designed if you need to use a blind Dear Imgui context with no input and no output.

// You can use unmodified imgui_impl_* files in your project. See examples/ folder for examples of using this.
// Prefer including the entire imgui/ repository into your project (either as a copy or as a submodule), and only build the backends you need.
// Learn about Dear ImGui:
// - FAQ                  https://dearimgui.com/faq
// - Getting Started      https://dearimgui.com/getting-started
// - Documentation        https://dearimgui.com/docs (same as your local docs/ folder).
// - Introduction, links and more at the top of imgui.cpp

// CHANGELOG
// (minor and older changes stripped away, please see git history for details)
//  2025-11-17: Initial version.

module imgui_impl_null;
import imgui;
// #ifndef IMGUI_DISABLE
// #include "imgui_impl_null.h"

// ImGui_ImplNull_Init
fn bool init() {
    platform_init();
    render_init();
    return true;
}

// ImGui_ImplNull_Shutdown
fn void shutdown() {
    render_shutdown();
    platform_shutdown();
}

// ImGui_ImplNull_NewFrame
fn void new_frame() {
    platform_new_frame();
    render_new_frame();
}

// ImGui_ImplNullPlatform_Init
fn bool platform_init() {
    ImGuiIO* io = imgui::get_io();
    io.backend_flags |= ImGuiBackendFlags.HAS_MOUSE_CURSORS;
    return true;
}

// ImGui_ImplNullPlatform_Shutdown
fn void platform_shutdown() {
    ImGuiIO* io = imgui::get_io();
    io.backend_flags &= ~ImGuiBackendFlags.HAS_MOUSE_CURSORS;
}

// ImGui_ImplNullPlatform_NewFrame
fn void platform_new_frame() {
    ImGuiIO* io = imgui::get_io();
    io.display_size = (ImVec2) {1920, 1080};
    io.delta_time = 1.0f / 60.0f;
}

// ImGui_ImplNullRender_Init
fn bool render_init() {
    ImGuiIO* io = imgui::get_io();
    io.backend_flags |= ImGuiBackendFlags.RENDERER_HAS_VTX_OFFSET;
    io.backend_flags |= ImGuiBackendFlags.RENDERER_HAS_TEXTURES;
    return true;
}

// ImGui_ImplNullRender_Shutdown
fn void render_shutdown() {
    ImGuiIO* io = imgui::get_io();
    io.backend_flags &= ~ImGuiBackendFlags.RENDERER_HAS_VTX_OFFSET;
    io.backend_flags &= ~ImGuiBackendFlags.RENDERER_HAS_TEXTURES;
}

// ImGui_ImplNullRender_NewFrame
fn void render_new_frame() {
}

// ImGui_ImplNullRender_UpdateTexture
fn void render_update_texture(ImTextureData* tex) @private
{
    if (tex.status == ImTextureStatus.WANT_CREATE || tex.status == ImTextureStatus.WANT_DESTROY) {
        tex.set_status(ImTextureStatus.OK);
    }
    if (tex.status == ImTextureStatus.WANT_DESTROY) {
        // tex.set_tex_id(ImTextureID_Invalid); // TODO: replace to this
        tex.set_tex_id(-1);
        tex.set_status(ImTextureStatus.DESTROYED);
    }
}

// ImGui_ImplNullRender_RenderDrawData
fn void render_render_draw_data(ImDrawData* draw_data) {
    if (draw_data.textures != null) {
        // for (ImTextureData* tex : *draw_data->textures) {
        for (CInt i = 0; i < draw_data.textures.size; i++) {
            ImTextureData* tex = draw_data.textures.data[i];
            if (tex.status != ImTextureStatus.OK) {
                render_update_texture(tex);
            }
        }
    }
}

// #endif // #ifndef IMGUI_DISABLE

