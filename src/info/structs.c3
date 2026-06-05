module generator::info::structs;

import std::collections::object;
import std::collections::maybe;
import std::collections::list;

import generator::info::generic_keys;
import generator::info::type;
import generator::utils;

struct StructField {
  inline GenericKeys keys;
  String name;          // The field name
  bool is_array;        // Is this field declared as an array?
  Maybe{String} array_bounds;  // The array bounds, if the field is an array
  Maybe{int} width;            // The bit width of the field, if specified
  bool is_anonymous;    // Is this field anonymous?
  Type type;            // The type of the field (see "types" for more details)
  Maybe{String} default_value; // The default value of the field, if specified
}

enum StructKind {
  STRUCT,
  UNION,
}

struct Struct {
  inline GenericKeys keys;
  String name;                          // The C name of the structure
  String original_fully_qualified_name; // The original C++ name of the structure
  StructKind kind;                      // _(previously "type")_ The type of the structure (either `struct` or `union`)
  bool by_value;                        // Is this structure normally pass-by-value?
  bool forward_declaration;             // Is this a forward-declaration of the structure?
  bool is_anonymous;                    // Is this an anonymous struct?
  List{StructField} fields;             // List of contained fields
}

fn List{StructField} to_struct_fields(Object* fields_data) @private {
  List{StructField} out;
  out.tinit();
  assert(fields_data.is_array());

  foreach (entry : fields_data.array) {
    // TODO: handle Array fields?
    out.push({
      .keys = generic_keys::to_generic_keys(entry),
      .name = entry.get_string("name")!!,
      .is_array = entry.get_bool("is_array") ?? false,
      .array_bounds = utils::@to_maybe(String, entry.get_string("array_bounds")),
      .width = utils::@to_maybe(int, entry.get_int("width")),
      .is_anonymous = entry.get_bool("is_anonymous") ?? false,
      .type = type::to_type(entry.get("type")!!),
      .default_value = utils::@to_maybe(String, entry.get_string("default_value")),
    });
  }

  return out;
}

fn StructKind to_struct_kind(String kind) @private {
  assert(kind == "struct" || kind == "union");

  if (kind == "struct") {
    return StructKind.STRUCT;
  }
  return StructKind.UNION;
}

fn List{Struct} to_structs(Object* structs_data) {
  if (structs_data.is_empty()) {
    return {};
  }

  assert(structs_data.is_array());
  List{Struct} out;
  out.tinit();

  foreach (entry : structs_data.array) {
    Struct s = {
      .keys = generic_keys::to_generic_keys(entry),
      .name = entry.get_string("name")!!,
      .original_fully_qualified_name = entry.get_string("original_fully_qualified_name")!!,
      .kind = to_struct_kind(entry.get_string("kind")!!),
      .by_value = entry.get_bool("by_value") ?? false,
      .forward_declaration = entry.get_bool("forward_declaration") ?? false,
      .is_anonymous = entry.get_bool("is_anonymous") ?? false,
    };

    if (!s.forward_declaration) {
      s.fields = to_struct_fields(entry.get("fields")!!);
    } else {
      List{StructField} empty;
      empty.tinit();
      s.fields = empty;
    }
    out.push(s);
  }

  return out;
}
