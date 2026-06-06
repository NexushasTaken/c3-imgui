module generator;

import std::collections::maybe;
import std::collections::list;
import std::collections::set;

import generator::generation::gen_utils;

fn String type_description_to_string(TypeDescription* self, Api* api) {
  switch (self.kind) {
    case Kind.TYPE:
      return "<TYPE>";
    case Kind.FUNCTION:
      return "<FUNCTION>";
    case Kind.ARRAY:
      String bounds = self.array.bounds.get() ?? "";
      if (try prefix = gen_utils::enum_field_prefix(api, bounds).get()) {
        String enum_name = prefix.strip_suffix("_");
        String enum_field = utils::to_constant_case(bounds.strip_prefix(prefix));
        bounds = string::tformat("%s.%s", enum_name, enum_field);
      }

      return string::tformat("%s[%s]", type_description_to_string(self.array.inner_type, api), bounds);
    case Kind.POINTER:
      return string::tformat("%s*", type_description_to_string(self.pointer.inner_type, api));
    case Kind.BUILTIN:
      if (try type = gen_utils::fix_builtin_type(self.builtin.builtin_type)) {
        return type;
      } else {
        return self.builtin.builtin_type;
      }
    case Kind.USER:
      if (try type = gen_utils::get_user_type(self.user.name)) {
        return type;
      } else {
        return self.user.name;
      }
    default:
      return "<UNKNOWN_KIND>";
  }
}

fn String type_arguments_to_string(List{TypeArgument}* self, Api* api) {
  DString buffer;
  buffer.tinit();

  foreach (idx, arg : *self) {
    if (idx != 0) {
      buffer.append(", ");
    }
    buffer.appendf("%s %s", type_to_string(&arg.type, api), gen_utils::fix_name(arg.name));
  }
  return buffer.tcopy_str();
}

fn String type_to_string(Type* self, Api* api) {
  if (try type_details = self.type_details.get()) {
    return string::tformat("fn %s(%s)", type_to_string(&type_details.return_type, api), type_arguments_to_string(&type_details.arguments, api));
  }
  return type_description_to_string(self.description, api);
}

//-----------------------------------------------------------------------------
// Generators Helpers
//-----------------------------------------------------------------------------

fn String generate_function_arguments(Api* api, String function_name, List{FunctionArgument}* arguments) {
  DString argument;
  argument.tinit();

  foreach (idx, entry : arguments) {
    if (idx != 0) {
      argument.append(", ");
    }
    if (try argument_type = entry.type.get()) {
      if (try argument_type.type_details.get()) {
        argument.appendf("%s_%s", utils::to_pascal_case(function_name), entry.name)!!;
      } else {
        argument.append(type_to_string(&argument_type, api));
      }
      argument.append(" ");
    }
    argument.appendf("%s", gen_utils::fix_name(entry.name));
  }

  return argument.tcopy_str();
}

//-----------------------------------------------------------------------------
// Generators
//-----------------------------------------------------------------------------

fn void generate_defines(CodeWriter* c, Api* api) {
  c.print_module("imgui");

  foreach (entry : api.defines) {
    // Ignores
    if (entry.name.starts_with("IM_MSVC")) {
      continue;
    }
    // unused in the generated bindings
    // TODO: should these really be ignored?
    if (entry.name == "ImTextureID_Invalid") {
      continue;
    }
    if (entry.name == "ImFontAtlasRectId_Invalid") {
      continue;
    }

    if (try content = entry.content.get()) {
      if (content == "IM_COUNTOF") {
        continue;
      }
    }

    // Generation
    c.@print_stmt() {
      c.printf("const %s = ", entry.name);
      if (try content = entry.content.get()) {
        c.printf("%s", content);
      } else {
        c.printf("true");
      }
    };

    c.printn();
  }
}

fn void generate_enums(CodeWriter* c, Api* api) {
  c.print_module("imgui");

  foreach (entry : api.enums) {
    String field_prefix = string::tformat("%s_", entry.name.strip_suffix("_"));

    c.printf("constdef %s", entry.name.strip_suffix("_"))!!;
    if (field_prefix == "ImGuiDir_") {
      assert(true);
    }

    if (try storage_type = entry.storage_type.get()) {
      c.printf(" : inline %s", type_to_string(&storage_type, api))!!;
    } else if (try type = api.typedefs.find_enum_type(entry.name).get()) {
      c.printf(" : inline %s", type_to_string(&type, api))!!;
    }

    c.@print_body() {
      HashSet{String} element_names;
      element_names.tinit();

      foreach (element : entry.elements) {
        element_names.add(element.name);
      }

      foreach (element : entry.elements) {
        DString string_buffer;
        string_buffer.tinit();

        c.@print_stmt(",") {
          c.printf("%s = ", gen_utils::fix_enum_name(element.name, field_prefix));

          if (try value_expression = element.value_expression.get()) {
            if (entry.is_flags_enum && value_expression.contains_char('|')) {
              // NAME = CONSTANT_A | CONSTANT_B
              foreach (idx, &name: value_expression.tsplit("|")) {
                if (idx != 0) {
                  c.print(" | ");
                }
                c.printf("%s", gen_utils::fix_enum_name(*name, field_prefix));
              }
            } else if (element_names.contains(value_expression)) {
              // NAME = CONSTANT
              c.printf("%s", gen_utils::fix_enum_name(value_expression, field_prefix));
            } else if (try value_expression.trim().index_of_char_from('-', 1)) { // skip the first index if value_expression = "-1"
              // NAME = CONSTANT_END - CONSTANT_BEGIN
              foreach (idx, &name: value_expression.tsplit("-")) {
                if (idx != 0) {
                  c.print(" - ");
                }
                c.printf("%s", gen_utils::fix_enum_name(*name, field_prefix));
              }
            } else {
              // NAME = EXPRESSION
              c.printf("%s", value_expression);
            }
          } else {
            // NAME = VALUE
            c.printf("%s", element.value);
          }
        };
      }
    };

    c.printn();
  }
}

fn void generate_typedefs(CodeWriter* c, Api* api) {
  c.print_module("imgui");

  foreach (entry : api.typedefs) {
    if (gen_utils::enum_name_exist(api, entry.name)) {
      continue;
    }

    c.@print_stmt() {
      c.printf("alias %s", entry.name);
      c.printf(" = %s", type_to_string(&entry.type, api));
    };
  }
}

fn void generate_struct(CodeWriter* c, Api* api, Struct* entry, List{Struct*}* anonymous_structs) {
  String kind = "";
  String name = "";
  switch (entry.kind) {
    case StructKind.STRUCT:
      kind = "struct";
      name = entry.name;
    case StructKind.UNION:
      kind = "union";
  }

  c.@print_struct(kind, name) {
    foreach (field_entry : entry.fields) {
      if (field_entry.is_anonymous) {
        Struct* anonymous_struct = null;
        foreach (anonymous_struct_entry : anonymous_structs.array_view()) {
          if (field_entry.name == anonymous_struct_entry.name) {
            anonymous_struct = anonymous_struct_entry;
          }
        }
        assert(anonymous_struct != null);
        generate_struct(c, api, anonymous_struct, anonymous_structs);
      } else {
        c.@print_stmt() {
          if (try type_details = field_entry.type.type_details.get()) {
            c.printf("%s_%s %s", entry.name, field_entry.name, utils::to_snake_case(field_entry.name));
          } else {
            c.printf("%s %s", type_to_string(&field_entry.type, api), utils::to_snake_case(field_entry.name));
          }
        };
      }
    }
  };
}

fn void generate_structs(CodeWriter* c, Api* api) {
  c.print_module("imgui");

  List{Struct*} anonymous_structs;
  anonymous_structs.tinit();

  foreach (&entry : api.structs) {
    if (entry.is_anonymous) {
      anonymous_structs.push(entry);
    }
  }

  foreach (entry : api.structs) {
    if (entry.is_anonymous) {
      continue;
    }

    assert(entry.kind == StructKind.STRUCT);

    if (entry.forward_declaration) {
      // TODO: should it really be void*?
      c.@print_stmt() {
        c.printf("alias %s = void*", entry.name);
      };
    } else {
      foreach (field_entry : entry.fields) {
        if (try type_details = field_entry.type.type_details.get()) {
          c.@print_stmt() {
            c.printf("alias %s_%s = %s", entry.name, field_entry.name, type_to_string(&field_entry.type, api));
          };
        }
      }
      generate_struct(c, api, &entry, &anonymous_structs);
    }
    c.printn();
  }
}

fn void generate_functions(CodeWriter* c, Api* api) {
  c.print_module("imgui");

  foreach (entry : api.functions) {
    String cname = entry.name;
    String function_name = entry.name;

    if (try original_class = entry.original_class.get()) {
      function_name = function_name.strip_prefix(string::tformat("%s_", original_class));
      function_name = utils::to_snake_case(function_name);
      if (entry.is_static) { // TODO: temporary?, think of a better way to generate static functions
        function_name = string::tformat("%s_%s", utils::to_snake_case(original_class), function_name);
      } else {
        function_name = string::tformat("%s.%s", original_class, function_name);
      }
    } else {
      // ImGui::* function
      function_name = function_name.strip_prefix("ImGui_");
      function_name = utils::to_snake_case(function_name);
    }

    String type = type_to_string(&entry.return_type, api);
    String arguments = generate_function_arguments(api, function_name, &entry.arguments);

    foreach (argument_entry : entry.arguments) {
      if (try argument_type = argument_entry.type.get()) {
        if (try argument_type.type_details.get()) {
          c.@print_stmt() {
            c.printf("alias %s_%s = %s", utils::to_pascal_case(function_name), argument_entry.name, type_to_string(&argument_type, api));
          };
        }
      }
    }

    c.@print_stmt() {
      c.printf("fn %s %s(", type, function_name);
      c.printf("%s) @cname(\"%s\")", arguments, cname);
    };
  }
}
