module generator;

import std::collections::object;
import std::encoding::json;
import std::io;

import generator::info::api;
import generator::utils;
import generator::utils::code_writer;
import generator::generation::filters;
import generator::generation::generators;

fn Object* get_json_from_file(String file_path) {
  io::File handle = file::open(file_path, "r")!!;
  defer (void)handle.close();

  return json::temp_load(&handle, JSON)!!;
}

fn void generate(Api* api) {
  CodeWriter cw_defines = code_writer::init_from_file("lib/defines.c3");
  defer cw_defines.close()!!;

  CodeWriter cw_enums = code_writer::init_from_file("lib/enums.c3");
  defer cw_enums.close()!!;

  CodeWriter cw_typedefs = code_writer::init_from_file("lib/typedefs.c3");
  defer cw_typedefs.close()!!;

  CodeWriter cw_structs = code_writer::init_from_file("lib/structs.c3");
  defer cw_structs.close()!!;

  CodeWriter cw_functions = code_writer::init_from_file("lib/functions.c3i");
  defer cw_functions.close()!!;

  generators::generate_defines(&cw_defines, api);
  generators::generate_enums(&cw_enums, api);
  generators::generate_typedefs(&cw_typedefs, api);
  generators::generate_structs(&cw_structs, api);
  generators::generate_functions(&cw_functions, api);
}

fn void main() {
  Object* imgui_data = get_json_from_file("bindings/dcimgui.json");
  Object* imconfig_data = get_json_from_file("bindings/dcimgui_imconfig.json");

  Api imgui_api = api::to_api(imgui_data);
  Api imconfig_api = api::to_api(imconfig_data);
  filters::filter_api(&imgui_api, &imconfig_api);
  generate(&imgui_api);
}
