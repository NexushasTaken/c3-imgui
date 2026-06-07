// dear imgui: "null" example application
// (compile and link imgui, create context, run headless with NO INPUTS, NO GRAPHICS OUTPUT)
// This is useful to test building, but you cannot interact with anything here!
module example_null;
import std::io;
import imgui;


// For imgui_impl_null: use relative filename + embed implementation directly by including the .cpp file.
// This is to simplify casual building of this example from all sorts of test scripts.
import imgui_impl_null;

fn void main() {
    // IMGUI_CHECKVERSION();

    imgui::create_context(null);
    ImGuiIO* io = imgui::get_io();

    imgui_impl_null::platform_init();
    imgui_impl_null::render_init();

    for (int n = 0; n < 20; n++) {
        io::printfn("NewFrame() %d", n);
        imgui_impl_null::platform_new_frame();
        imgui_impl_null::render_new_frame();
        imgui::new_frame();

        static float f = 0.0f;
        // TODO: is the varargs will works though?
        imgui::text("Hello, world!");
        imgui::slider_float("float", &f, 0.0f, 1.0f);
        imgui::text("Application average %.3f ms/frame (%.1f FPS)", 1000.0f / io.framerate, io.framerate);
        imgui::show_demo_window(null);

        imgui::render();
    }

    io::printfn("DestroyContext()");
    imgui_impl_null::render_shutdown();
    imgui_impl_null::platform_shutdown();
    imgui::destroy_context(null);
}

