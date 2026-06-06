module generator::generation::filters;

import generator::generation::misc;
import generator::info::api;
import generator::info::define;
import generator::info::function;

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
      if (misc::type_to_string(&type, api) == "va_list") {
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
