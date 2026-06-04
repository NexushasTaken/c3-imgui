module generator::utils;

import std::collections::maybe;

macro @to_maybe(#value) {
  return @ok(#value) ? maybe::value{String}(#value!!) : EMPTY{String};
}

macro @to_maybe_object(#value) {
  return @ok(#value) ? maybe::value{Object*}(#value!!) : EMPTY{Object*};
}

macro @to_maybe_int(#value) {
  return @ok(#value) ? maybe::value{int}(#value!!) : EMPTY{int};
}
