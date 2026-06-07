module generator::generation::misc;

import std::collections::list;

import generator::generation::gen_utils;
import generator::info::type;
import generator::info::api;
import generator::utils;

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
  String type = type_description_to_string(self.description, api);
  // TODO: verify these if CChar* can be ZString
  if (type == "CChar*") {
    return "ZString";
  }
  if (type == "CChar**") {
    return "ZString[]";
  }
  if (type == "CChar*[]") {
    return "ZString[]";
  }
  return type;
}

