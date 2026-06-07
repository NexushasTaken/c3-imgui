module generator::generation::gen_utils;

import std::collections::maybe;
import std::collections::list;
import std::collections::map;
import std::collections::set;

import generator::info::typedefs;
import generator::info::type;
import generator::info::api;
import generator::info::function;
import generator::utils;

HashMap{String, String} user_types @private;
HashMap{String, String} builtin_types @private;
HashSet{String} builtin_keywords @private;
HashMap{String, String} custom_types @private;
HashMap{String, String} custom_names @private;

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

  custom_types.tinit();
  custom_types["CChar*"] = "ZString";
  custom_types["CChar**"] = "ZString[]";
  custom_types["CChar*[]"] = "ZString[]";

  custom_names.tinit();
  custom_names["ImTextureID_Invalid"] = "IM_TEXTURE_ID_INVALID";
  custom_names["ImFontAtlasRectId_Invalid"] = "IM_FONT_ATLAS_RECT_ID_INVALID";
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

  String field_name = name.trim().strip_prefix(field_prefix);
  if (field_name.len > 0 && field_name[0].is_digit()) {
    string_buffer.append_string("KEY_");
  }
  string_buffer.append_string(utils::to_constant_case(field_name));
  return string_buffer.tcopy_str();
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

fn String? fix_builtin_type(String type) {
  return builtin_types.get(type);
}

fn String? get_user_type(String type) {
  return user_types.get(type);
}

fn sz? function_index_of_fmt(List{FunctionArgument}* arguments) {
  foreach (idx, entry : arguments) {
    if (entry.is_varargs) {
      return idx - 1;
    }
  }

  return NOT_FOUND~;
}

fn String? get_custom_type(String type) {
  return custom_types.get(type);
}

fn String? get_custom_name(String name) {
  return custom_names.get(name);
}
