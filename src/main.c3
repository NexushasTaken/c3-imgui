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

fn Object* get_json_from_file(String file_path) {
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

fn bool enum_name_exist(Api* api, String name) {
  foreach (enum_entry : api.enums) {
    if (enum_entry.name.starts_with(name)) {
      return true;
    }
  }
  return false;
}

fn void generate_defines(OutStream out, Api* api) {
  io::fprintfn(out, "module imgui;\n");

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
    io::fprintf(out, "const %s = ", entry.name)!!;
    if (try content = entry.content.get()) {
      io::fprintf(out, "%s", content)!!;
    } else {
      io::fprintf(out, "true")!!;
    }
    io::fprintn(out, ";")!!;
    io::fprintn(out)!!;
  }
}

fn String TypeDescription.to_string(&self, Api* api) {
  switch (self.kind) {
    case Kind.TYPE:
      return "<TYPE>";
    case Kind.FUNCTION:
      return "<FUNCTION>";
    case Kind.ARRAY:
      DString string_buffer;
      string_buffer.tinit();

      String bounds = self.array.bounds.get() ?? "";
      if (try prefix = enum_field_prefix(api, bounds).get()) {
        String enum_name = prefix.strip_suffix("_");
        String enum_field = utils::to_constant_case(&string_buffer, bounds.strip_prefix(prefix));
        bounds = string::tformat("%s.%s", enum_name, enum_field);
      }

      return string::tformat("%s[%s]", self.array.inner_type.to_string(api), bounds);
    case Kind.POINTER:
      return string::tformat("%s*", self.pointer.inner_type.to_string(api));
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

fn String List{TypeArgument}.to_string(&self, Api* api) {
  DString buffer;
  buffer.tinit();

  foreach (idx, arg : *self) {
    if (idx != 0) {
      buffer.append(", ");
    }
    buffer.appendf("%s %s", arg.type.to_string(api), fix_name(arg.name));
  }
  return buffer.tcopy_str();
}

fn String Type.to_string(&self, Api* api) {
  if (try type_details = self.type_details.get()) {
    return string::tformat("fn %s(%s)", type_details.return_type.to_string(api), type_details.arguments.to_string(api));
  }
  return self.description.to_string(api);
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

fn Maybe{String} enum_field_prefix(Api* api, String name) {
  foreach (entry : api.enums) {
    foreach (element : entry.elements) {
      if (element.name == name) {
        return maybe::value(entry.name);
      }
    }
  }
  return EMPTY{String};
}

fn String fix_enum_name(String name, String field_prefix) {
  DString string_buffer;
  string_buffer.tinit();
  // string_buffer.clear();

  String field_name = name.trim().strip_prefix(field_prefix);
  if (field_name.len > 0 && field_name[0].is_digit()) {
    string_buffer.append_string("KEY_");
  }
  return utils::to_constant_case(&string_buffer, field_name, false);
}

fn void generate_enums(OutStream out, Api* api) {
  io::fprintfn(out, "module imgui;\n");

  foreach (entry : api.enums) {
    String field_prefix = string::tformat("%s_", entry.name.strip_suffix("_"));

    io::fprintf(out, "constdef %s", entry.name.strip_suffix("_"))!!;
    if (field_prefix == "ImGuiDir_") {
      assert(true);
    }

    if (try storage_type = entry.storage_type.get()) {
      io::fprintf(out, " : inline %s", storage_type.to_string(api))!!;
    } else if (try type = api.typedefs.find_enum_type(entry.name).get()) {
      io::fprintf(out, " : inline %s", type.to_string(api))!!;
    }

    io::fprintfn(out, " {")!!;

    HashSet{String} element_names;
    element_names.tinit();

    foreach (element : entry.elements) {
      element_names.add(element.name);
    }

    foreach (element : entry.elements) {
      DString string_buffer;
      string_buffer.tinit();

      io::fprintf(out, "  %s = ", fix_enum_name(element.name, field_prefix))!!;

      if (try value_expression = element.value_expression.get()) {
        if (entry.is_flags_enum && value_expression.contains_char('|')) {
          // NAME = CONSTANT_A | CONSTANT_B
          foreach (idx, &name: value_expression.tsplit("|")) {
            if (idx != 0) {
              io::fprint(out, " | ")!!;
            }
            io::fprintf(out, "%s", fix_enum_name(*name, field_prefix))!!;
          }
        } else if (element_names.contains(value_expression)) {
          // NAME = CONSTANT
          io::fprintf(out, "%s", fix_enum_name(value_expression, field_prefix))!!;
        } else if (try value_expression.trim().index_of_char_from('-', 1)) { // skip the first index if value_expression = "-1"
          // NAME = CONSTANT_END - CONSTANT_BEGIN
          foreach (idx, &name: value_expression.tsplit("-")) {
            if (idx != 0) {
              io::fprint(out, " - ")!!;
            }
            io::fprintf(out, "%s", fix_enum_name(*name, field_prefix))!!;
          }
        } else {
          // NAME = EXPRESSION
          io::fprintf(out, "%s", value_expression)!!;
        }
      } else {
        // NAME = VALUE
        io::fprintf(out, "%s", element.value)!!;
      }
      io::fprint(out, ",")!!;

      io::fprintn(out)!!;
    }

    io::fprintn(out, "}")!!;
    io::fprintn(out)!!;
  }
}

fn void generate_typedefs(OutStream out, Api* api) {
  io::fprintfn(out, "module imgui;\n");

  foreach (entry : api.typedefs) {
    if (enum_name_exist(api, entry.name)) {
      continue;
    }

    io::fprintf(out, "alias %s", entry.name)!!;
    io::fprintf(out, " = %s", entry.type.to_string(api))!!;
    io::fprintn(out, ";")!!;
    io::fprintn(out)!!;
  }
}

fn void generate_struct(OutStream out, Api* api, Struct* entry, List{Struct*}* anonymous_structs, String indent = "") {
  DString buffer;
  buffer.tinit();

  switch (entry.kind) {
    case StructKind.STRUCT:
      io::fprintfn(out, "%sstruct %s {", indent, entry.name)!!;
    case StructKind.UNION:
      io::fprintfn(out, "%sunion {", indent)!!;
  }

  foreach (field_entry : entry.fields) {
    if (field_entry.is_anonymous) {
      Struct* anonymous_struct = null;
      foreach (anonymous_struct_entry : anonymous_structs.array_view()) {
        if (field_entry.name == anonymous_struct_entry.name) {
          anonymous_struct = anonymous_struct_entry;
        }
      }
      assert(anonymous_struct != null);
      generate_struct(out, api, anonymous_struct, anonymous_structs, string::tformat("%s  ", indent));
    } else {
      if (try type_details = field_entry.type.type_details.get()) {
        io::fprintf(out, "%s  %s_%s %s", indent, entry.name, field_entry.name, utils::to_snake_case(&buffer, field_entry.name))!!;
      } else {
        io::fprintf(out, "%s  %s %s", indent, field_entry.type.to_string(api), utils::to_snake_case(&buffer, field_entry.name))!!;
      }
      io::fprintfn(out, ";")!!;
    }
  }
  io::fprintfn(out, "%s}", indent)!!;
}

fn void generate_structs(OutStream out, Api* api) {
  io::fprintfn(out, "module imgui;\n");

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
      io::fprintfn(out, "alias %s = void*;", entry.name)!!;
    } else {
      foreach (field_entry : entry.fields) {
        if (try type_details = field_entry.type.type_details.get()) {
          io::fprintfn(out, "alias %s_%s = %s;", entry.name, field_entry.name, field_entry.type.to_string(api))!!;
        }
      }
      generate_struct(out, api, &entry, &anonymous_structs);
    }
    io::fprintn(out)!!;
  }
}

fn String generate_function_arguments(Api* api, String function_name, List{FunctionArgument}* arguments) {
  DString argument;
  argument.tinit();

  DString buffer;
  buffer.tinit();

  foreach (idx, entry : arguments) {
    if (idx != 0) {
      argument.append(", ");
    }
    if (try argument_type = entry.type.get()) {
      if (try argument_type.type_details.get()) {
        argument.appendf("%s_%s", utils::to_pascal_case(&buffer, function_name), entry.name)!!;
      } else {
        argument.append(argument_type.to_string(api));
      }
      argument.append(" ");
    }
    argument.appendf("%s", fix_name(entry.name));
  }

  return argument.tcopy_str();
}

fn void generate_functions(OutStream out, Api* api) {
  io::fprintfn(out, "module imgui;\n");

  foreach (entry : api.functions) {
    String cname = entry.name;
    String function_name = entry.name;

    DString buffer;
    buffer.tinit();

    if (try original_class = entry.original_class.get()) {
      function_name = function_name.strip_prefix(string::tformat("%s_", original_class)).tcopy(); // FIX: remove .tcopy()
      function_name = utils::to_snake_case(&buffer, function_name);
      if (entry.is_static) { // TODO: temporary?, think of a better way to generate static functions
        function_name = string::tformat("%s_%s", utils::to_snake_case(&buffer, original_class), function_name);
      } else {
        function_name = string::tformat("%s.%s", original_class, function_name);
      }
    } else {
      // ImGui::* function
      function_name = function_name.strip_prefix("ImGui_");
      function_name = utils::to_snake_case(&buffer, function_name).tcopy(); // FIX: remove .tcopy()
    }

    String type = entry.return_type.to_string(api);
    String arguments = generate_function_arguments(api, function_name, &entry.arguments);

    foreach (argument_entry : entry.arguments) {
      if (try argument_type = argument_entry.type.get()) {
        if (try argument_type.type_details.get()) {
          io::fprintfn(out, "alias %s_%s = %s;", utils::to_pascal_case(&buffer, function_name), argument_entry.name, argument_type.to_string(api))!!;
        }
      }
    }
    io::fprintf(out, "fn %s %s(", type, function_name)!!;
    io::fprintf(out, "%s) @cname(\"%s\");", arguments, cname)!!;

    io::fprintn(out)!!;
  }
}

fn void generate(Api* api) {
  File file_defines = file::open("lib/defines.c3", "w")!!;
  defer file_defines.close();

  File file_enums = file::open("lib/enums.c3", "w")!!;
  defer file_enums.close();

  File file_typedefs = file::open("lib/typedefs.c3", "w")!!;
  defer file_typedefs.close();

  File file_structs = file::open("lib/structs.c3", "w")!!;
  defer file_structs.close();

  File file_functions = file::open("lib/functions.c3i", "w")!!;
  defer file_functions.close();

  generate_defines(&file_defines, api);
  generate_enums(&file_enums, api);
  generate_typedefs(&file_typedefs, api);
  generate_structs(&file_structs, api);
  generate_functions(&file_functions, api);
}

macro filter_api_list(Api* imconfig_data, list) {
  list.retain_using_test(
    fn (entry, imconfig_data) =>
      entry.conditionals.evaluate(&((Api*)imconfig_data).defines),
    imconfig_data
  );
}

fn bool filter_defines(Define* entry) {
  if (entry.name.starts_with("IM_MSVC")) {
    return true;
  }
  // unused in the generated bindings
  // TODO: should these really be ignored?
  if (entry.name == "ImTextureID_Invalid") {
    return true;
  }
  if (entry.name == "ImFontAtlasRectId_Invalid") {
    return true;
  }

  if (try content = entry.content.get()) {
    if (content == "IM_COUNTOF") {
      return true;
    }
  }

  return false;
}

fn bool filter_functions_vaargs(Function* entry, any _api) {
  Api* api = (Api*)_api;
  foreach (idx, argument_entry : entry.arguments) {
    if (argument_entry.is_varargs) {
      return true;
    }
    if (try type = argument_entry.type.get()) {
      if (type.to_string(api) == "va_list") {
        return true;
      }
    }
  }
  return false;
}

fn void filter_api(Api* imgui_data, Api* imconfig_data) {
  imgui_data.defines.remove_if(&filter_defines);
  filter_api_list(imconfig_data, &imgui_data.defines);
  filter_api_list(imconfig_data, &imgui_data.enums);
  filter_api_list(imconfig_data, &imgui_data.typedefs);
  filter_api_list(imconfig_data, &imgui_data.structs);
  foreach_r (struct_idx, &entry_struct : imgui_data.structs) {
    foreach_r (field_idx, &entry_field : entry_struct.fields) {
      filter_api_list(imconfig_data, &entry_struct.fields);
    }
  }
  imgui_data.functions.remove_using_test(&filter_functions_vaargs, imgui_data);
  filter_api_list(imconfig_data, &imgui_data.functions);
}

fn void main() {
  Object* imgui_data = get_json_from_file("bindings/imgui.json");
  Object* imconfig_data = get_json_from_file("bindings/imgui_imconfig.json");

  Api imgui_api = api::to_api(imgui_data);
  Api imconfig_api = api::to_api(imconfig_data);
  filter_api(&imgui_api, &imconfig_api);
  generate(&imgui_api);
}
