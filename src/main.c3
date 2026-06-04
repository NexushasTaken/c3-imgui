module generator;

import std::collections::object;
import std::collections::maybe;
import std::collections::list;
import std::collections::set;
import std::collections::map;
import std::encoding::json;
import std::io;

import generator::info::api;
import generator::utils;

fn Object* get_file_json(String file_path) {
  io::File handle = file::open(file_path, "r")!!;
  defer (void)handle.close();

  return json::temp_load(&handle, JSON)!!;
}

HashMap{String, String} user_types;
HashMap{String, String} builtin_types;
HashSet{String} builtin_keywords;

fn void init_maps() @init {
  user_types.tinit();
  user_types["size_t"] = "usz";
  user_types["ssize_t"] = "sz";

  builtin_types.tinit();
  builtin_types["char"] = "CChar";
  builtin_types["unsigned_char"] = "CUChar";
  builtin_types["short_int"] = "CShort";
  builtin_types["unsigned_short_int"] = "CUShort";
  builtin_types["unsigned_short"] = "CUShort"; // unsigned_short_int is same as unsigned_short?
  builtin_types["int"] = "CInt";
  builtin_types["unsigned_int"] = "CUInt";
  builtin_types["long_int"] = "CLong";
  builtin_types["unsigned_long_int"] = "CULong";
  builtin_types["long_long"] = "CLongLong";
  builtin_types["unsigned_long_long"] = "CULongLong";
  builtin_types["long_double"] = "CLongDouble";

  builtin_keywords.tinit();
  builtin_keywords.add("sz");
  builtin_keywords.add("usz");
}

fn String fix_name(String name) {
  if (builtin_keywords.contains(name)) {
    return string::tformat("_%s", name);
  }
  return name;
}

fn void generate_defines(Api* api) {
  foreach (entry : api.defines) {
    // Ignores
    if (entry.name.starts_with("IM_MSVC")) {
      continue;
    }

    // Generation
    io::printf("const %s = ", entry.name);
    if (try content = entry.content.get()) {
      io::printf("%s", content);
    } else {
      io::printf("true");
    }
    io::printn(";");
  }
}

fn String TypeDescription.to_string(&self) {
  switch (self.kind) {
    case Kind.TYPE:
      return "<TYPE>";
    case Kind.FUNCTION:
      return "<FUNCTION>";
    case Kind.ARRAY:
      return string::tformat("%s", self.array.inner_type.to_string());
    case Kind.POINTER:
      return string::tformat("%s*", self.pointer.inner_type.to_string());
    case Kind.BUILTIN:
      if (try type = builtin_types.get(self.builtin.builtin_type)) {
        return type;
      } else {
        return self.builtin.builtin_type;
      }
    case Kind.USER:
      if (try type = user_types.get(self.user.name)) {
        return type;
      } else {
        return self.user.name;
      }
    default:
      return "<UNKNOWN_KIND>";
  }
}

fn String List{TypeArgument}.to_string(&self) {
  DString buffer;
  buffer.tinit();

  foreach (idx, arg : *self) {
    if (idx != 0) {
      buffer.append(", ");
    }
    buffer.appendf("%s %s", arg.type.to_string(), fix_name(arg.name));
  }
  return buffer.tcopy_str();
}

fn String Type.to_string(&self) {
  if (try type_details = self.type_details.get()) {
    return string::tformat("fn %s(%s)", type_details.return_type.to_string(), type_details.arguments.to_string());
  }
  return self.description.to_string();
}

fn Maybe{Type} List{TypeDef}.find_enum_type(&self, String enum_name) {
  if (enum_name.ends_with("_")) {
    String name = enum_name.strip_suffix("_");
    foreach (entry : self) {
      if (entry.name == name) {
        return maybe::value(entry.type);
      }
    }
  }
  return EMPTY{Type};
}

fn void generate_enums(Api* api) {
  foreach (entry : api.enums) {
    io::printf("constdef %s", entry.name.strip_suffix("_"));

    if (try storage_type = entry.storage_type.get()) {
      io::printf(" : inline %s", storage_type.to_string());
    } else if (try type = api.typedefs.find_enum_type(entry.name).get()) {
      io::printf(" : inline %s", type.to_string());
    }

    io::printfn(" {");

    HashSet{String} element_names;
    element_names.tinit();

    foreach (element : entry.elements) {
      element_names.add(element.name);
    }

    foreach (element : entry.elements) {
      DString string_buffer;
      string_buffer.tinit();

      io::printf("  %s = ", utils::to_constant_case(&string_buffer, element.name));

      if (try value_expression = element.value_expression.get()) {
        if (entry.is_flags_enum && value_expression.contains_char('|')) {
          // NAME = CONSTANT_A | CONSTANT_B
          foreach (idx, &name: value_expression.tsplit("|")) {
            if (idx != 0) {
              io::print(" | ");
            }
            io::printf("%s", utils::to_constant_case(&string_buffer, (*name).trim()));
          }
        } else if (element_names.contains(value_expression)) {
          // NAME = CONSTANT
          io::printf("%s", utils::to_constant_case(&string_buffer, value_expression));
        } else if (value_expression.contains_char('-')) {
          // NAME = CONSTANT_END - CONSTANT_BEGIN
          foreach (idx, &name: value_expression.tsplit("-")) {
            if (idx != 0) {
              io::print(" - ");
            }
            io::printf("%s", utils::to_constant_case(&string_buffer, (*name).trim()));
          }
        } else {
          // NAME = EXPRESSION
          io::printf("%s", value_expression);
        }
      } else {
        // NAME = VALUE
        io::printf("%s", element.value);
      }
      io::print(",");

      io::printn();
    }

    io::printn("}");
    io::printn();
  }
}

fn void generate_typedefs(Api* api) {
  foreach (entry : api.typedefs) {
    if (!entry.conditionals.check_condition(&api.defines)) {
      continue;
    }

    io::printf("alias %s", entry.name);
    io::printf(" = %s", entry.type.to_string());
    io::printn(";");
    io::printn();
  }
}

fn void generate_structs(Api* api) {
  foreach (entry : api.structs) {
    if (entry.is_anonymous) {
      continue;
    }
    assert(entry.kind == StructKind.STRUCT);

    if (entry.forward_declaration) {
      // TODO: should it really be void*?
      io::printfn("alias %s = void*;", entry.name);
    } else {
      io::printfn("struct %s {", entry.name);
      foreach (field_entry : entry.fields) {
        io::printf("  %s %s", field_entry.type.to_string(), field_entry.name);
        // TODO: Maybe, find a way to extract this into to_string() or a something that makes a declaration?
        if (field_entry.is_array) {
          io::printf("[%s]", field_entry.array_bounds.get() ?? "");
        }
        io::printfn(";");
      }
      io::printn("}");
    }
    io::printn();
  }
}

fn void generate(Api* api) {
  // generate_defines(api);
  // generate_enums(api);
  // generate_typedefs(api);
  generate_structs(api);
}

fn void main() {
  Object* api_json = get_file_json("bindings/imgui.json");

  Api api = api::to_api(api_json);
  generate(&api);
}
