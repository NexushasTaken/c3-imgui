struct Foo {
  String foo_name;
}

struct Bar {
  inline Foo foo;
  String bar_name;
}

fn Foo* init_foo(Foo* foo) {
  foo.foo_name = "FOO";
  return foo;
}

fn void main() {
  Bar bar = {.bar_name = "BAR"};
  Foo foo = bar;
  Bar after = *(Bar*)init_foo(&foo);
}
