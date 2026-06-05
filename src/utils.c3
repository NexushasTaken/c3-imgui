module generator::utils;

import std::collections::maybe;

macro @to_maybe($Type, #opt) {
  return @ok(#opt) ? maybe::value{$Type}(#opt!!) : EMPTY{$Type};
}
