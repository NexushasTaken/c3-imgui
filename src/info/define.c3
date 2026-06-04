module generator::info::define;

import std::collections::object;
import std::collections::maybe;
import std::collections::list;

import generator::utils;

struct Define {
  String name;            // The name of the define
  Maybe{String} content;  // The textual content of the define
}

fn List{Define} to_defines(Object* defines) {
  assert(defines.is_array());

  List{Define} out;
  out.tinit();

  foreach (entry : defines.array) {
    out.push({
      .name = entry.get_string("name")!!,
      .content = utils::@to_maybe(entry.get_string("content")),
    });
  }

  return out;
}
