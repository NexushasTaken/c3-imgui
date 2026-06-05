module generator::info::type;

import std::collections::object;
import std::collections::maybe;
import std::collections::list;

import generator::utils;

enum Kind {
  TYPE,
  FUNCTION,
  ARRAY,
  POINTER,
  BUILTIN,
  USER,
}

struct KindType {
  String name;
  TypeDescription* inner_type;
}

struct KindFunction {
  TypeDescription* return_type;
  List{TypeDescription*} parameters;
}

struct KindArray {
  Maybe{String} bounds;
  TypeDescription* inner_type;
}

struct KindPointer {
  bool is_nullable;
  bool is_reference;
  TypeDescription* inner_type;
}

struct KindBuiltin {
  String builtin_type;
}

struct KindUser {
  String name;
}

struct TypeDescription {
  Kind kind;
  union {
    KindType type;
    KindFunction function;
    KindArray array;
    KindPointer pointer;
    KindBuiltin builtin;
    KindUser user;
  }
}

struct Type {
  String declaration;               // The C-style declaration of the type
  Maybe{TypeDetails*} type_details; // Parsed details of the type (where applicable)
  TypeDescription* description;     // A description of the type in machine-readable terms (see "type descriptions")
}

struct TypeArgument {
  String name;                 // The argument name
  Type type;                   // The argument type
  bool is_array;               // Is this an array argument?
  Maybe{String} array_bounds;  // Array bounds, if this is an array argument
  bool is_varargs;             // Is this a varargs argument?
  bool is_instance_pointer;    // Is this the instance pointer? (i.e. the 'this' pointer for a class function)
  Maybe{String} default_value; // The default value, if present
}

struct TypeDetails {
  String flavour;           // The "flavour" (variant) of the type for which the details are supplied
  Type return_type;         // The function return type
  List{TypeArgument} arguments; // A list of function arguments (see "function arguments")
}

fn List{TypeArgument} to_arguments(Object* arguments_data) @private {
  assert(arguments_data.is_array());
  List{TypeArgument} out;
  out.tinit();

  foreach (arg : arguments_data.array) {
    out.push({
      .name = arg.get_string("name")!!,
      .type = type::to_type(arg.get("type")!!),
      .is_array = arg.get_bool("is_array") ?? false,
      .array_bounds = utils::@to_maybe(String, arg.get_string("array_bounds")),
      .is_varargs = arg.get_bool("is_varargs") ?? false,
      .is_instance_pointer = arg.get_bool("is_instance_pointer") ?? false,
      .default_value = utils::@to_maybe(String, arg.get_string("default_value")),
    });
  }

  return out;
}

fn Type to_type(Object* type_data) {
  assert(type_data.is_map());
  String declaration = type_data.get_string("declaration")!!;
  TypeDescription* description = type::to_description(type_data.get("description")!!);
  Maybe{TypeDetails*} type_details = EMPTY{TypeDetails*};

  if (type_data.has_key("type_details")) {
    Object* details = type_data.get("type_details")!!;
    assert(details.get_string("flavour")!! == "function_pointer");

    type_details.set(mem::tnew(TypeDetails, {
      .flavour = "function_pointer",
      .return_type = to_type(details.get("return_type")!!),
      .arguments = to_arguments(details.get("arguments")!!),
    }));
  }

  return {
    .declaration = declaration,
    .type_details = type_details,
    .description = description,
  };
}


fn List{TypeDescription*} to_function_parameters(Object* parameters_data) @private {
  assert(parameters_data.is_array());
  List{TypeDescription*} params;

  foreach (param : parameters_data.array) {
    params.push(type::to_description(param));
  }

  return params;
}

fn TypeDescription* to_description(Object* description_data) @private {
  String kind = description_data.get_string("kind")!!;

  switch (kind) {
    case "Type":
      return mem::tnew(TypeDescription, {
        .kind = TYPE,
        .type = {
          .name = description_data.get_string("name")!!,
          .inner_type = to_description(description_data.get("inner_type")!!),
        },
      });
    case "Function":
      return mem::tnew(TypeDescription, {
        .kind = FUNCTION,
        .function = {
          .return_type = to_description(description_data.get("return_type")!!),
          .parameters = to_function_parameters(description_data.get("parameters")!!),
        },
      });
    case "Array":
      return mem::tnew(TypeDescription, {
        .kind = ARRAY,
        .array = {
          .bounds = utils::@to_maybe(String, description_data.get_string("bounds")),
          .inner_type = to_description(description_data.get("inner_type")!!),
        },
      });
    case "Pointer":
      return mem::tnew(TypeDescription, {
        .kind = POINTER,
        .pointer = {
          .is_nullable = description_data.get_bool("is_nullable") ?? false,
          .is_reference = description_data.get_bool("is_reference") ?? false,
          .inner_type = to_description(description_data.get("inner_type")!!),
        },
      });
    case "Builtin":
      return mem::tnew(TypeDescription, {
        .kind = BUILTIN,
        .builtin = {
          .builtin_type = description_data.get_string("builtin_type")!!
        }
      });
    case "User":
      return mem::tnew(TypeDescription, {
        .kind = USER,
        .user = {
          .name = description_data.get_string("name")!!
        }
      });
    default:
      return mem::tnew(TypeDescription, {});
  }
}
