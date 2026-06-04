module generator;

import std::collections::object;
import std::collections::maybe;
import std::collections::list;
import std::encoding::json;
import std::io;

import generator::info::api;

fn Object* get_file_json(String file_path) {
  io::File handle = file::open(file_path, "r")!!;
  defer (void)handle.close();

  return json::temp_load(&handle, JSON)!!;
}

fn void main() {
  Object* api_json = get_file_json("bindings/imgui.json");

  Api api = api::to_api(api_json);
}
