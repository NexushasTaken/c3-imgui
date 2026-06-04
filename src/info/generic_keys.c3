module generator::info::generic_keys;

import std::io;
import std::collections::object;
import std::collections::maybe;
import std::collections::list;

import generator::info::define;
import generator::utils;

alias PrecedingComments = List{String};
struct Comments {
  PrecedingComments preceding;
  Maybe{String} attached;
}

enum Condition {
  IFDEF,  // Checks if a define is set (`#ifdef DEFINE`)
  IFNDEF, // Checks if a define is not set (`#ifndef DEFINE`)
  IF,     // Checks if the expression evaluates to a non-zero value (`#if EXPRESSION`)
  IFNOT,  // Checks if the expression evaluates to a zero value (no direct C equivalent, but behaves the same as `#if !(EXPRESSION)`)
}

struct Conditional {
  Condition condition;
  String expression;
}

struct SourceLocation {
  String filename;
  Maybe{int} line;
}

struct GenericKeys {
  Comments comments;          // Any comments related to this element (see "comments")
  bool is_internal;      // Is this an internal API member?
  List{Conditional} conditionals;     // What preprocessor conditionals apply to this element (see "Conditionals")
  SourceLocation source_location;  // The location of this element in the original source header
}

const Comments COMMENT_DEFAULT = {
  .preceding = {},
  .attached = EMPTY{String},
};

const GenericKeys GENERIC_KEYS_DEFAULT = {
  .comments = COMMENT_DEFAULT,
  .is_internal = false,
  .conditionals = {},
};

fn List{Conditional} to_conditional(Object* conditionals) @private {
  if (conditionals.is_null() || conditionals.is_empty()) {
    return {};
  }

  assert(conditionals.is_array());

  List{Conditional} conditions;

  foreach (entry : conditionals.array) {
    Conditional conditional = {
      .expression = entry.get_string("expression")!!,
    };

    switch (entry.get_string("condition")!!) {
      case "ifdef":
        conditional.condition = Condition.IFDEF;
      case "ifndef":
        conditional.condition = Condition.IFNDEF;
      case "if":
        conditional.condition = Condition.IF;
      case "ifnot":
        conditional.condition = Condition.IFNOT;
      default:
        unreachable("unknown condition");
    }
    conditions.push(conditional);
  }

  return conditions;
}

fn Comments to_comments(Object* comments) @private {
  if (comments.is_null()) {
    return COMMENT_DEFAULT;
  }

  assert(comments.is_map());

  Comments out = COMMENT_DEFAULT;

  if (try preceding = comments.get("preceding")) {
    assert(preceding.is_array());
    PrecedingComments list;
    list.tinit();

    foreach (pre : preceding.array) {
      list.push(pre.to_value(String)!!);
    }

    out.preceding = list;
  }

  out.attached = utils::@to_maybe(comments.get_string("attached"));

  return out;
}

fn SourceLocation to_source_location(Object* source_location) @private {
  assert(source_location.is_map());

  return {
    .filename = source_location.get_string("filename")!!,
    .line = utils::@to_maybe_int(source_location.get_int("line")),
  };
}

fn GenericKeys init(Object* obj) {
  assert(obj.is_map());
  return {
    .comments = to_comments(obj.get("comments") ?? object::new_null()),
    .is_internal = obj.get_bool("is_internal")!!,
    .conditionals = to_conditional(obj.get("conditionals") ?? object::new_null()),
    .source_location = to_source_location(obj.get("source_location")!!),
  };
}

// TODO: This is too much hassle, why not directly generate the condition?
fn bool List{Conditional}.check_condition(&self, List{Define}* typedefs) {
  if (self.is_empty()) {
    return true;
  }

  foreach (condition : self) {
    bool variable_found = false;

    foreach (entry : typedefs) {
      String expr_left = condition.expression;
      String expr_right = entry.name;

      switch (condition.condition) {
        case IFDEF:
          nextcase;
        case IFNDEF:
          if (expr_left == expr_right) {
            variable_found = true;
          }
        case IF:
          unreachable("IF");
        case IFNOT:
          unreachable("IFNOT");
      }
    }
    switch (condition.condition) {
      case IFDEF:
        if (variable_found) {
          return true;
        }
      case IFNDEF:
        if (!variable_found) {
          return true;
        }
      default:
    }
  }

  return false;
}
