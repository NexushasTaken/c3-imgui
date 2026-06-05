module generator::info::api;

import std::collections::list;
import std::collections::object;

import generator::info::function;
import generator::info::typedefs;
import generator::info::structs;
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

fn Api to_api(Object* binding_data) {
  Api binding = {
    .defines = define::to_defines(binding_data.get("defines")!!),
    .enums = enums::to_enums(binding_data.get("enums")!!),
    .typedefs = typedefs::to_typedefs(binding_data.get("typedefs")!!),
    .structs = structs::to_structs(binding_data.get("structs")!!),
    .functions = function::to_functions(binding_data.get("functions")!!),
  };
  return binding;
}
