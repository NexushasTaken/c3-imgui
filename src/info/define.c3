module generator::info::define;

import std::collections::object;
import std::collections::maybe;
import std::collections::list;

import generator::info::generic_keys;
import generator::utils;

struct Define {
  inline GenericKeys keys;
  String name;            // The name of the define
  Maybe{String} content;  // The textual content of the define
}

fn List{Define} to_defines(Object* defines_data) {
  if (defines_data.is_empty()) {
    return {};
  }

  assert(defines_data.is_array());

  List{Define} out;
  out.tinit();

  foreach (entry : defines_data.array) {
    out.push({
      .keys = generic_keys::to_generic_keys(entry),
      .name = entry.get_string("name")!!,
      .content = utils::@to_maybe(String, entry.get_string("content")),
    });
  }

  return out;
}
