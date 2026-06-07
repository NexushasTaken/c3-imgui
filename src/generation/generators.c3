module generator::generation::generators;

import std::collections::maybe;
import std::collections::list;
import std::collections::set;

import generator::generation::gen_utils;
import generator::generation::misc;
import generator::info::function;
import generator::info::structs;
import generator::info::type;
import generator::info::api;
import generator::utils;

//-----------------------------------------------------------------------------
// Generators Helpers
//-----------------------------------------------------------------------------

fn String generate_function_arguments(Api* api, bool is_class_method, String function_name, List{FunctionArgument}* arguments) {
  DString argument;
  argument.tinit();

  foreach (idx, entry : arguments) {
    if (idx != 0) {
      argument.append(", ");
    }
    if (idx == 0 && is_class_method) {
      argument.append("&self");
      continue;
    }
    if (entry.is_varargs) {
      argument.appendf("args...");
    } else {
      if (try argument_type = entry.type.get()) {
        if (try argument_type.type_details.get()) {
          argument.appendf("%s_%s", utils::to_pascal_case(function_name), entry.name)!!;
        } else {
          argument.append(misc::type_to_string(&argument_type, api));
        }
        argument.append(" ");
      }
      argument.appendf("%s", gen_utils::fix_name(entry.name));
    }
  }

  return argument.tcopy_str();
}

//-----------------------------------------------------------------------------
// Generators
//-----------------------------------------------------------------------------

fn void generate_defines(CodeWriter* c, Api* api) {
  c.print_module("imgui");

  foreach (idx, entry : api.defines) {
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
    c.@print_stmt(entry.comments, idx) {
      c.printf("const %s = ", entry.name);
      if (try content = entry.content.get()) {
        c.printf("%s", content);
      } else {
        c.printf("true");
      }
    };
  }
}

fn void generate_enums(CodeWriter* c, Api* api) {
  c.print_module("imgui");

  foreach (idx, entry : api.enums) {
    String field_prefix = string::tformat("%s_", entry.name.strip_suffix("_"));

    foreach (comment : entry.comments.preceding) {
      c.printfn("%s", comment);
    }

    c.printf("constdef %s", entry.name.strip_suffix("_"))!!;
    if (field_prefix == "ImGuiDir_") {
      assert(true);
    }

    if (try storage_type = entry.storage_type.get()) {
      c.printf(" : inline %s", misc::type_to_string(&storage_type, api))!!;
    } else if (try type = api.typedefs.find_enum_type(entry.name).get()) {
      c.printf(" : inline %s", misc::type_to_string(&type, api))!!;
    }

    c.@print_body() {
      HashSet{String} element_names;
      element_names.tinit();

      foreach (element : entry.elements) {
        element_names.add(element.name);
      }

      foreach (element_idx, element : entry.elements) {
        DString string_buffer;
        string_buffer.tinit();

        c.@print_stmt(element.comments, element_idx, ",") {
          c.printf("%s = ", gen_utils::fix_enum_name(element.name, field_prefix));

          if (try value_expression = element.value_expression.get()) {
            if (entry.is_flags_enum && value_expression.contains_char('|')) {
              // NAME = CONSTANT_A | CONSTANT_B
              foreach (name_idx, &name: value_expression.tsplit("|")) {
                if (name_idx != 0) {
                  c.print(" | ");
                }
                c.printf("%s", gen_utils::fix_enum_name(*name, field_prefix));
              }
            } else if (element_names.contains(value_expression)) {
              // NAME = CONSTANT
              c.printf("%s", gen_utils::fix_enum_name(value_expression, field_prefix));
            } else if (try value_expression.trim().index_of_char_from('-', 1)) { // skip the first index if value_expression = "-1"
              // NAME = CONSTANT_END - CONSTANT_BEGIN
              foreach (name_idx, &name: value_expression.tsplit("-")) {
                if (name_idx != 0) {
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

  foreach (idx, entry : api.typedefs) {
    if (gen_utils::enum_name_exist(api, entry.name)) {
      continue;
    }

    c.@print_stmt(entry.comments, idx) {
      c.printf("alias %s", entry.name);
      c.printf(" = %s", misc::type_to_string(&entry.type, api));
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
    foreach (field_idx, field_entry : entry.fields) {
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
        c.@print_stmt(field_entry.comments, field_idx) {
          if (try type_details = field_entry.type.type_details.get()) {
            c.printf("%s_%s %s", entry.name, field_entry.name, utils::to_snake_case(field_entry.name));
          } else {
            c.printf("%s %s", misc::type_to_string(&field_entry.type, api), utils::to_snake_case(field_entry.name));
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

  foreach (idx, entry : api.structs) {
    if (entry.is_anonymous) {
      continue;
    }

    assert(entry.kind == StructKind.STRUCT);

    if (entry.forward_declaration) {
      // TODO: should it really be void*?
      c.@print_stmt(entry.comments, idx) {
        c.printf("alias %s = void*", entry.name);
      };
    } else {
      foreach (field_idx, field_entry : entry.fields) {
        if (try type_details = field_entry.type.type_details.get()) {
          c.@print_stmt(field_entry.comments, field_idx) {
            c.printf("alias %s_%s = %s", entry.name, field_entry.name, misc::type_to_string(&field_entry.type, api));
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

  foreach (idx, entry : api.functions) {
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

    bool is_class_method = entry.original_class.has_value && !entry.is_static;
    String type = misc::type_to_string(&entry.return_type, api);
    String arguments = generate_function_arguments(api, is_class_method, function_name, &entry.arguments);

    foreach (argument_entry : entry.arguments) {
      if (try argument_type = argument_entry.type.get()) {
        if (try argument_type.type_details.get()) {
          c.@print_stmt({}, 0) {
            c.printf("alias %s_%s = %s", utils::to_pascal_case(function_name), argument_entry.name, misc::type_to_string(&argument_type, api));
          };
        }
      }
    }

    c.@print_stmt(entry.comments, idx) {
      c.printf("fn %s %s(", type, function_name);
      c.printf("%s) @cname(\"%s\")", arguments, cname);
      // TODO: fmt must be a String, but the api is CChar*
      // if (try index = gen_utils::function_index_of_fmt(&entry.arguments)) {
      //   c.printf(" @format(%s)", index);
      // }
    };
  }
}
