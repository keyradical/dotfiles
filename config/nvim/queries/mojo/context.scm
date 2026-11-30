; Sticky scope for nvim-treesitter-context: the enclosing struct, trait,
; function and block headers pinned at the top of the window.
;
; nvim-treesitter-context ships no query for Mojo, so .mojo files showed no
; context at all while every other language had it. It looks up
; queries/<lang>/context.scm on the runtimepath, so this file is all it needs.
;
; Deliberately NOT `; inherits: python`. The grammar is Python-shaped, but the
; node names are not: Python's class_definition/function_definition are Mojo's
; struct_declaration/function_declaration, so inheriting would match nothing.
; These names were read off dmitry-salin/tree-sitter-mojo v1.0.5 by parsing 60
; stdlib and kernel files -- bump them with the grammar.
;
; @context marks the scope, @context.end the start of its body, so the pinned
; line is the header rather than the whole node.
;
; `comptime for` and `comptime if` need no rules of their own: they parse as
; plain for_statement and if_statement.

(struct_declaration
  body: (_) @context.end) @context

(trait_declaration
  body: (_) @context.end) @context

(extension_declaration
  body: (_) @context.end) @context

(function_declaration
  body: (_) @context.end) @context

; Control flow, so a branch deep in a long function still says which one it is.
; decorated_declaration is left out on purpose: it wraps function_declaration,
; so matching both would spend a context line on `@staticmethod` and another on
; the `def` that follows it.

(if_statement
  consequence: (_) @context.end) @context

(elif_clause
  consequence: (_) @context.end) @context

(else_clause
  body: (_) @context.end) @context

(for_statement
  body: (_) @context.end) @context

(while_statement
  body: (_) @context.end) @context

(with_statement
  body: (_) @context.end) @context

(try_statement
  body: (_) @context.end) @context

(except_clause
  (block) @context.end) @context

(finally_clause
  (block) @context.end) @context

(match_statement
  body: (_) @context.end) @context

(case_clause
  consequence: (_) @context.end) @context
