import std::io;
import std::encoding::json;
import std::collections::object;
import std::collections::list;
import std::collections::maybe;

struct Define {
  String name;            // The name of the define
  Maybe{String} content;  // The textual content of the define
}

struct EnumElement {
  String name;                    // The name of the element
  Maybe{String} value_expression; // The value of the element as it originally appeared in the source
  int value;                      // The calculated value of the element as an integer
  bool is_count;                  // Indicates that the value is used to store the count of items in the enum
}

struct Enum {
  String name;                          // The name of the enum
  String original_fully_qualified_name; // The name of the enum as it appeared in the original C++ API
  Maybe{String} storage_type;           // The storage type of the enum (if specified)
  bool is_flags_enum;                   // Is this enum a bitfield composed of multiple flags?
  List{EnumElement} elements;           // A list of elements
}

struct Argument {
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
  List{Argument} arguments; // A list of function arguments (see "function arguments")
}

struct Type {
  String declaration;               // The C-style declaration of the type
  Maybe{TypeDetails*} type_details; // Parsed details of the type (where applicable)
  TypeDescription* description;     // A description of the type in machine-readable terms (see "type descriptions")
}

struct TypeDef {
  String name; // The name of the typedef
  Type type;   // The defined type (as a generic type element)
}

struct StructField {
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
  String name;                          // The C name of the structure
  String original_fully_qualified_name; // The original C++ name of the structure
  StructKind kind;                      // _(previously "type")_ The type of the structure (either `struct` or `union`)
  bool by_value;                        // Is this structure normally pass-by-value?
  bool forward_declaration;             // Is this a forward-declaration of the structure?
  bool is_anonymous;                    // Is this an anonymous struct?
  List{StructField} fields;             // List of contained fields
}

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

struct Api {
  List{Define} defines;
  List{Enum} enums;
  List{TypeDef} typedefs;
  List{Struct} structs;
  List{Function} functions;
}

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
  TypeDescription* inner_type; // TODO: This shoudn't be a pointer, but it's the easiest fix to recursive KindType declaration.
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

fn List{TypeDescription*} to_function_parameters(Object* parameters) {
  assert(parameters.is_array());
  List{TypeDescription*} params;

  foreach (param : parameters.array) {
    params.push(to_description(param));
  }

  return params;
}

fn TypeDescription* to_description(Object* description) {
  String kind = description.get_string("kind")!!;

  switch (kind) {
    case "Type":
      return mem::tnew(TypeDescription, {
        .kind = TYPE,
        .type = {
          .name = description.get_string("name")!!,
          .inner_type = to_description(description.get("inner_type")!!),
        },
      });
    case "Function":
      return mem::tnew(TypeDescription, {
        .kind = FUNCTION,
        .function = {
          .return_type = to_description(description.get("return_type")!!),
          .parameters = to_function_parameters(description.get("parameters")!!),
        },
      });
    case "Array":
      return mem::tnew(TypeDescription, {
        .kind = ARRAY,
        .array = {
          .bounds = @to_maybe(description.get_string("bounds")),
          .inner_type = to_description(description.get("inner_type")!!),
        },
      });
    case "Pointer":
      return mem::tnew(TypeDescription, {
        .kind = POINTER,
        .pointer = {
          .is_nullable = description.get_bool("is_nullable") ?? false,
          .is_reference = description.get_bool("is_reference") ?? false,
          .inner_type = to_description(description.get("inner_type")!!),
        },
      });
    case "Builtin":
      return mem::tnew(TypeDescription, {
        .kind = BUILTIN,
        .builtin = {
          .builtin_type = description.get_string("builtin_type")!!
        }
      });
    case "User":
      return mem::tnew(TypeDescription, {
        .kind = USER,
        .user = {
          .name = description.get_string("name")!!
        }
      });
    default:
      return mem::tnew(TypeDescription, {});
  }
}

fn Object* get_file_json(String file_path) {
  io::File handle = file::open(file_path, "r")!!;
  defer (void)handle.close();

  return json::temp_load(&handle, JSON)!!;
}

macro @to_maybe(#value) {
  return @ok(#value) ? maybe::value{String}(#value!!) : EMPTY{String};
}

macro @to_maybe_object(#value) {
  return @ok(#value) ? maybe::value{Object*}(#value!!) : EMPTY{Object*};
}

macro @to_maybe_int(#value) {
  return @ok(#value) ? maybe::value{int}(#value!!) : EMPTY{int};
}

fn List{Define} to_defines(Object* defines) {
  assert(defines.is_array());

  List{Define} out;
  out.tinit();

  foreach (entry : defines.array) {
    out.push({
      .name = entry.get_string("name")!!,
      .content = @to_maybe(entry.get_string("content")),
    });
  }

  return out;
}

fn List{EnumElement} to_enum_elements(Object* enum_elements) {
  assert(enum_elements.is_array());

  List{EnumElement} out;
  out.tinit();

  foreach (entry : enum_elements.array) {
    out.push({
      .name = entry.get_string("name")!!,
      .value_expression = @to_maybe(entry.get_string("value_expression")),
      .value = entry.get_int("value")!!,
      .is_count = entry.get_bool("is_count")!!,
    });
  }

  return out;
}

fn List{Enum} to_enums(Object* enums) {
  assert(enums.is_array());

  List{Enum} out;
  out.tinit();

  foreach (entry : enums.array) {
    out.push({
      .name = entry.get_string("name")!!,
      .original_fully_qualified_name = entry.get_string("original_fully_qualified_name")!!,
      .storage_type = @to_maybe(entry.get_string("storage_type")),
      .is_flags_enum = entry.get_bool("is_flags_enum")!!,
      .elements = to_enum_elements(entry.get("elements")!!),
    });
  }

  return out;
}

fn List{Argument} to_arguments(Object* arguments) {
  assert(arguments.is_array());
  List{Argument} out;
  out.tinit();

  foreach (arg : arguments.array) {
    out.push({
      .name = arg.get_string("name")!!,
      .type = to_type(arg.get("type")!!),
      .is_array = arg.get_bool("is_array") ?? false,
      .array_bounds = @to_maybe(arg.get_string("array_bounds")),
      .is_varargs = arg.get_bool("is_varargs") ?? false,
      .is_instance_pointer = arg.get_bool("is_instance_pointer") ?? false,
      .default_value = @to_maybe(arg.get_string("default_value")),
    });
  }

  return out;
}

fn Type to_type(Object* type) {
  assert(type.is_map());
  String declaration = type.get_string("declaration")!!;
  TypeDescription* description = to_description(type.get("description")!!);
  Maybe{TypeDetails*} type_details = EMPTY{TypeDetails*};

  if (type.has_key("type_details")) {
    Object* details = type.get("type_details")!!;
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

fn List{TypeDef} to_typedefs(Object* typedefs) {
  assert(typedefs.is_array());

  List{TypeDef} out;
  out.tinit();

  foreach (entry : typedefs.array) {
    out.push({
      .name = entry.get_string("name")!!,
      .type = to_type(entry.get("type")!!),
    });
  }

  return out;
}

fn List{StructField} to_struct_fields(Object* fields) {
  List{StructField} out;
  out.tinit();
  assert(fields.is_array());

  foreach (field : fields.array) {
    // TODO: handle Array fields?
    out.push({
      .name = field.get_string("name")!!,
      .is_array = field.get_bool("is_array") ?? false,
      .array_bounds = @to_maybe(field.get_string("array_bounds")),
      .width = @to_maybe_int(field.get_int("width")),
      .is_anonymous = field.get_bool("is_anonymous") ?? false,
      .type = to_type(field.get("type")!!),
      .default_value = @to_maybe(field.get_string("default_value")),
    });
  }

  return out;
}

fn StructKind to_struct_kind(String kind) {
  assert(kind == "struct" || kind == "union");

  if (kind == "struct") {
    return StructKind.STRUCT;
  }
  return StructKind.UNION;
}

fn List{Struct} to_structs(Object* structs) {
  assert(structs.is_array());
  List{Struct} out;
  out.tinit();

  foreach (entry : structs.array) {
    Struct s = {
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

fn List{FunctionArgument} to_function_arguments(Object* arguments) {
  List{FunctionArgument} out;
  out.tinit();

  if (arguments.is_empty()) {
    return out;
  }

  assert(arguments.is_array());

  foreach (entry : arguments.array) {
    FunctionArgument arg = {
      .name = entry.get_string("name")!!,
      .is_array = entry.get_bool("is_array") ?? false,
      .type = EMPTY{Type},
      .array_bounds = @to_maybe(entry.get_string("array_bounds")),
      .is_varargs = entry.get_bool("is_varargs") ?? false,
      .is_instance_pointer = entry.get_bool("is_instance_pointer") ?? false,
      .default_value = @to_maybe(entry.get_string("array_bounds")),
    };

    if (!arg.is_varargs) {
      arg.type = maybe::value(to_type(entry.get("type")!!));
    }
    out.push(arg);
  }
  return out;
}

fn List{Function} to_functions(Object* functions) {
  assert(functions.is_array());
  List{Function} out;
  out.tinit();

  foreach (func : functions.array) {
    out.push({
      .name = func.get_string("name")!!,
      .original_fully_qualified_name = func.get_string("original_fully_qualified_name")!!,
      .return_type = to_type(func.get("return_type")!!),
      .arguments = to_function_arguments(func.get("arguments")!!),
      .is_default_argument_helper = func.get_bool("is_default_argument_helper") ?? false,
      .is_manual_helper = func.get_bool("is_manual_helper") ?? false,
      .is_imstr_helper = func.get_bool("is_imstr_helper") ?? false,
      .has_imstr_helper = func.get_bool("has_imstr_helper") ?? false,
      .is_unformatted_helper = func.get_bool("is_unformatted_helper") ?? false,
      .is_static = func.get_bool("is_static") ?? false,
      .original_class = @to_maybe(func.get_string("original_class")),
    });
  }
  return out;
}

fn Api to_api(Object* binding_json) {
  Api binding = {
    .defines = to_defines(binding_json.get("defines")!!),
    .enums = to_enums(binding_json.get("enums")!!),
    .typedefs = to_typedefs(binding_json.get("typedefs")!!),
    .structs = to_structs(binding_json.get("structs")!!),
    .functions = to_functions(binding_json.get("functions")!!),
  };
  return binding;
}

fn void main() {
  Object* api_json = get_file_json("bindings/imgui.json");

  Api api = to_api(api_json);
}
