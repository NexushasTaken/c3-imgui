module generator;

import std::collections::object;
import std::collections::maybe;
import std::collections::list;
import std::encoding::json;
import std::io;

import generator::info::function;
import generator::info::typedefs;
import generator::info::define;
import generator::info::enums;
import generator::info::type;
import generator::utils;

struct Api {
  List{Define} defines;
  List{Enum} enums;
  List{TypeDef} typedefs;
  List{Struct} structs;
  List{Function} functions;
}

fn Object* get_file_json(String file_path) {
  io::File handle = file::open(file_path, "r")!!;
  defer (void)handle.close();

  return json::temp_load(&handle, JSON)!!;
}

fn Api to_api(Object* binding_json) {
  Api binding = {
    .defines = define::to_defines(binding_json.get("defines")!!),
    .enums = enums::to_enums(binding_json.get("enums")!!),
    .typedefs = typedefs::to_typedefs(binding_json.get("typedefs")!!),
    .structs = structs::to_structs(binding_json.get("structs")!!),
    .functions = function::to_functions(binding_json.get("functions")!!),
  };
  return binding;
}

fn void main() {
  Object* api_json = get_file_json("bindings/imgui.json");

  Api api = to_api(api_json);
}
