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

struct CodeWriter {
  File file;
  DString indent_string;
}

fn CodeWriter code_writer_init(File file = *io::stdout()) {
  CodeWriter cw = {
    .file = file,
  };
  cw.indent_string.tinit();
  return cw;
}

fn CodeWriter code_writer_init_from_file(String path, String mode = "w") {
  CodeWriter cw = {
    .file = file::open(path, mode)!!,
  };
  cw.indent_string.tinit();
  return cw;
}

fn String CodeWriter.indent(&self) {
  self.indent_string.append_string("  ");
  return self.indent_string.str_view();
}

fn String CodeWriter.unindent(&self) {
  self.indent_string.delete(self.indent_string.len() - 2, 2);
  return self.indent_string.str_view();
}

macro void? CodeWriter.close(&self) {
  if (!self.file.isatty()) {
    return self.file.close();
  }
}

macro void CodeWriter.printn(&self, x = "") {
  io::fprintn(&self.file, x)!!;
}

macro void CodeWriter.print(&self, x = "") {
  io::fprint(&self.file, x)!!;
}

fn void? code_writer_out_fn(void* buffer, char c) @private {
  CodeWriter* self = buffer;
  return self.file.write_byte(c);
}

macro sz? CodeWriter.printf(&self, String format, args...) @format(1) @maydiscard
{
	Formatter formatter;
	PutcharBuffer buff;
	formatter.init(&code_writer_out_fn, self);
	return formatter.vprintf(format, args);
}

macro sz? CodeWriter.printfn(&self, String format, args...) @format(1) @maydiscard
{
	Formatter formatter;
	PutcharBuffer buff;
	formatter.init(&code_writer_out_fn, self);
  sz len = formatter.vprintf(format, args)!;
	self.file.write_byte('\n')!;
  self.file.flush()!;
	return len + 1;
}

macro void CodeWriter.@print_stmt(&self, String end = ";"; @body()) {
  self.print(self.indent_string);
  @body();
  self.printn(end);
}

macro void CodeWriter.@print_body(&self; @body()) {
  self.printn(" {");
  self.indent();
  @body();
  self.unindent();
  self.printfn("%s}", self.indent_string);
}

macro void CodeWriter.@print_struct(&self, String type, String name; @body()) {
  self.printf("%s%s", self.indent_string, type);
  if (name.len > 0) {
    self.printf(" %s", name);
  }
  self.@print_body() {
    @body();
  };
}

macro void CodeWriter.print_module(&self, String name) {
  self.@print_stmt() {
    self.printf("module %s", name);
  };
  self.printn();
}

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

fn String TypeDescription.to_string(&self, Api* api) {
  switch (self.kind) {
    case Kind.TYPE:
      return "<TYPE>";
    case Kind.FUNCTION:
      return "<FUNCTION>";
    case Kind.ARRAY:
      String bounds = self.array.bounds.get() ?? "";
      if (try prefix = enum_field_prefix(api, bounds).get()) {
        String enum_name = prefix.strip_suffix("_");
        String enum_field = utils::to_constant_case(bounds.strip_prefix(prefix));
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
  string_buffer.append_string(utils::to_constant_case(field_name));
  return string_buffer.tcopy_str();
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
      c.printf(" : inline %s", storage_type.to_string(api))!!;
    } else if (try type = api.typedefs.find_enum_type(entry.name).get()) {
      c.printf(" : inline %s", type.to_string(api))!!;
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
          c.printf("%s = ", fix_enum_name(element.name, field_prefix));

          if (try value_expression = element.value_expression.get()) {
            if (entry.is_flags_enum && value_expression.contains_char('|')) {
              // NAME = CONSTANT_A | CONSTANT_B
              foreach (idx, &name: value_expression.tsplit("|")) {
                if (idx != 0) {
                  c.print(" | ");
                }
                c.printf("%s", fix_enum_name(*name, field_prefix));
              }
            } else if (element_names.contains(value_expression)) {
              // NAME = CONSTANT
              c.printf("%s", fix_enum_name(value_expression, field_prefix));
            } else if (try value_expression.trim().index_of_char_from('-', 1)) { // skip the first index if value_expression = "-1"
              // NAME = CONSTANT_END - CONSTANT_BEGIN
              foreach (idx, &name: value_expression.tsplit("-")) {
                if (idx != 0) {
                  c.print(" - ");
                }
                c.printf("%s", fix_enum_name(*name, field_prefix));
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
    if (enum_name_exist(api, entry.name)) {
      continue;
    }

    c.@print_stmt() {
      c.printf("alias %s", entry.name);
      c.printf(" = %s", entry.type.to_string(api));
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
            c.printf("%s %s", field_entry.type.to_string(api), utils::to_snake_case(field_entry.name));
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
            c.printf("alias %s_%s = %s", entry.name, field_entry.name, field_entry.type.to_string(api));
          };
        }
      }
      generate_struct(c, api, &entry, &anonymous_structs);
    }
    c.printn();
  }
}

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
        argument.append(argument_type.to_string(api));
      }
      argument.append(" ");
    }
    argument.appendf("%s", fix_name(entry.name));
  }

  return argument.tcopy_str();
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

    String type = entry.return_type.to_string(api);
    String arguments = generate_function_arguments(api, function_name, &entry.arguments);

    foreach (argument_entry : entry.arguments) {
      if (try argument_type = argument_entry.type.get()) {
        if (try argument_type.type_details.get()) {
          c.@print_stmt() {
            c.printf("alias %s_%s = %s", utils::to_pascal_case(function_name), argument_entry.name, argument_type.to_string(api));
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

fn void generate(Api* api) {
  CodeWriter cw_defines = code_writer_init_from_file("lib/defines.c3");
  defer cw_defines.close()!!;

  CodeWriter cw_enums = code_writer_init_from_file("lib/enums.c3");
  defer cw_enums.close()!!;

  CodeWriter cw_typedefs = code_writer_init_from_file("lib/typedefs.c3");
  defer cw_typedefs.close()!!;

  CodeWriter cw_structs = code_writer_init_from_file("lib/structs.c3");
  defer cw_structs.close()!!;

  CodeWriter cw_functions = code_writer_init_from_file("lib/functions.c3i");
  defer cw_functions.close()!!;

  generate_defines(&cw_defines, api);
  generate_enums(&cw_enums, api);
  generate_typedefs(&cw_typedefs, api);
  generate_structs(&cw_structs, api);
  generate_functions(&cw_functions, api);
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
