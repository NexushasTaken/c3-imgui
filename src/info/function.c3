module generator::info::function;

import std::collections::object;
import std::collections::maybe;
import std::collections::list;

import generator::info::generic_keys;
import generator::info::type;
import generator::utils;

struct FunctionArgument {
  String name;                 // The argument name
  Maybe{Type} type;                 // The argument type
  bool is_array;             // Is this an array argument?
  Maybe{String} array_bounds;         // Array bounds, if this is an array argument
  bool is_varargs;           // Is this a varargs argument?
  bool is_instance_pointer;  // Is this the instance pointer? (i.e. the 'this' pointer for a class function) |
  Maybe{String} default_value;        // The default value, if present
}

struct Function {
  inline GenericKeys keys;
  String name;                          // The C name of the function
  String original_fully_qualified_name; // The original C++ name of the function
  Type return_type;                     // The return type of the function (as a type)
  List{FunctionArgument} arguments;                      // A list of the function arguments
  bool is_default_argument_helper;      // Is this function a variant generated to simulate default arguments?
  bool is_manual_helper;                // Is this a manually added function that doesn't exist in the original C++ API but was added specially to the C API? (at present only `ImVector_Construct` and `ImVector_Destruct`)
  bool is_imstr_helper;                 // Is this function a helper variant added that takes `const char*` instead of `ImStr` arguments?
  bool has_imstr_helper;                // Is this function one which takes `ImStr` arguments and has had a `const char*` helper variant generated?
  bool is_unformatted_helper;           // Is this function a helper variant of a format string accepting function that accepts an pre-formatted string instead
  bool is_static;                       // Was this function originally static?
  Maybe{String} original_class;                // The name of the class this method originally belonged to, if any
}

fn List{FunctionArgument} to_function_arguments(Object* arguments_data) @private {
  List{FunctionArgument} out;
  out.tinit();

  if (arguments_data.is_empty()) {
    return out;
  }

  assert(arguments_data.is_array());

  foreach (entry : arguments_data.array) {
    FunctionArgument arg = {
      .name = entry.get_string("name")!!,
      .is_array = entry.get_bool("is_array") ?? false,
      .type = EMPTY{Type},
      .array_bounds = utils::@to_maybe(String, entry.get_string("array_bounds")),
      .is_varargs = entry.get_bool("is_varargs") ?? false,
      .is_instance_pointer = entry.get_bool("is_instance_pointer") ?? false,
      .default_value = utils::@to_maybe(String, entry.get_string("array_bounds")),
    };

    if (!arg.is_varargs) {
      arg.type = maybe::value(type::to_type(entry.get("type")!!));
    }
    out.push(arg);
  }
  return out;
}

fn List{Function} to_functions(Object* functions_data) {
  if (functions_data.is_empty()) {
    return {};
  }

  assert(functions_data.is_array());
  List{Function} out;
  out.tinit();

  foreach (entry : functions_data.array) {
    out.push({
      .keys = generic_keys::to_generic_keys(entry),
      .name = entry.get_string("name")!!,
      .original_fully_qualified_name = entry.get_string("original_fully_qualified_name")!!,
      .return_type = type::to_type(entry.get("return_type")!!),
      .arguments = to_function_arguments(entry.get("arguments")!!),
      .is_default_argument_helper = entry.get_bool("is_default_argument_helper") ?? false,
      .is_manual_helper = entry.get_bool("is_manual_helper") ?? false,
      .is_imstr_helper = entry.get_bool("is_imstr_helper") ?? false,
      .has_imstr_helper = entry.get_bool("has_imstr_helper") ?? false,
      .is_unformatted_helper = entry.get_bool("is_unformatted_helper") ?? false,
      .is_static = entry.get_bool("is_static") ?? false,
      .original_class = utils::@to_maybe(String, entry.get_string("original_class")),
    });
  }
  return out;
}
