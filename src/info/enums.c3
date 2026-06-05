module generator::info::enums;

import std::io;
import std::collections::object;
import std::collections::maybe;
import std::collections::list;

import generator::info::generic_keys;
import generator::info::type;
import generator::utils;

struct EnumElement {
  inline GenericKeys keys;
  String name;                    // The name of the element
  Maybe{String} value_expression; // The value of the element as it originally appeared in the source
  int value;                      // The calculated value of the element as an integer
  bool is_count;                  // Indicates that the value is used to store the count of items in the enum
}

struct Enum {
  inline GenericKeys keys;
  String name;                          // The name of the enum
  String original_fully_qualified_name; // The name of the enum as it appeared in the original C++ API
  Maybe{Type} storage_type;           // The storage type of the enum (if specified)
  bool is_flags_enum;                   // Is this enum a bitfield composed of multiple flags?
  List{EnumElement} elements;           // A list of elements
}

fn List{EnumElement} to_enum_elements(Object* enum_elements_data) @private {
  assert(enum_elements_data.is_array());

  List{EnumElement} out;
  out.tinit();

  foreach (entry : enum_elements_data.array) {
    out.push({
      .keys = generic_keys::to_generic_keys(entry),
      .name = entry.get_string("name")!!,
      .value_expression = utils::@to_maybe(String, entry.get_string("value_expression")),
      .value = entry.get_int("value")!!,
      .is_count = entry.get_bool("is_count")!!,
    });
  }

  return out;
}

fn List{Enum} to_enums(Object* enums_data) {
  if (enums_data.is_empty()) {
    return {};
  }

  assert(enums_data.is_array());

  List{Enum} out;
  out.tinit();

  foreach (entry : enums_data.array) {
    Enum element = {
      .keys = generic_keys::to_generic_keys(entry),
      .name = entry.get_string("name")!!,
      .original_fully_qualified_name = entry.get_string("original_fully_qualified_name")!!,
      .storage_type = EMPTY{Type},
      .is_flags_enum = entry.get_bool("is_flags_enum")!!,
      .elements = to_enum_elements(entry.get("elements")!!),
    };

    if (try storage_type = entry.get("storage_type")) {
      element.storage_type = maybe::value(type::to_type(storage_type));
    }

    out.push(element);
  }

  return out;
}
