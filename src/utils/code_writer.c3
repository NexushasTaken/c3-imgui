module generator::utils::code_writer;

import generator::info::generic_keys;
import std::io;

struct CodeWriter {
  File file;
  DString indent_string;
}

fn CodeWriter init(File file = *io::stdout()) {
  CodeWriter cw = {
    .file = file,
  };
  cw.indent_string.tinit();
  return cw;
}

fn CodeWriter init_from_file(String path, String mode = "w") {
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

macro void CodeWriter.@print_stmt(&self, Comments comments, sz idx, String end = ";"; @body()) {
  if (idx > 0 && comments.preceding.len() > 0) {
    self.printn();
  }

  foreach (comment : comments.preceding) {
    self.printfn("%s%s", self.indent_string, comment);
  }
  self.print(self.indent_string);
  @body();
  if (try comment = comments.attached.get()) {
    // TODO: align the comments properly
    self.printfn("%s %s", end, comment);
  } else {
    self.printn(end);
  }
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
  self.@print_stmt({}, 0) {
    self.printf("module %s", name);
  };
  self.printn();
}
