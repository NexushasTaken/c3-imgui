module imgui;

macro bool checkversion() {
  return imgui::debug_check_version_and_data_layout(IMGUI_VERSION, ImGuiIO::size, ImGuiStyle::size, ImVec2::size, ImVec4::size, ImDrawVert::size, ImDrawIdx::size);
}
