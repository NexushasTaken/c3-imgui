module generator::info::typedefs;

import std::collections::object;
import std::collections::list;

import generator::info::type;
import generator::info::generic_keys;

struct TypeDef {
  inline GenericKeys keys;
  String name; // The name of the typedef
  Type type;   // The defined type (as a generic type element)
}

fn List{TypeDef} to_typedefs(Object* typedefs_json) {
  assert(typedefs_json.is_array());

  List{TypeDef} out;
  out.tinit();

  foreach (entry : typedefs_json.array) {
    out.push({
      .keys = generic_keys::init(entry),
      .name = entry.get_string("name")!!,
      .type = type::to_type(entry.get("type")!!),
    });
  }

  return out;
}
