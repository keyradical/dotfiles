" Mojo syntax additions, layered on Neovim's runtime syntax/mojo.vim.
"
" There is no treesitter parser for Mojo (nvim-treesitter ships none), so the
" runtime file is the only regex-level highlighting there is. It dates from
" 2023-09-09 and is derived from the Python one, which leaves two gaps:
"
"   - it matches every `.field` into mojoAttribute but never links that group,
"     so attribute access -- `self.x`, `f.scale()` -- renders as plain text;
"   - its keyword lists predate most of the language as it stands at 1.0.
"
" Identifier-level colour (locals, params, properties, types) comes from
" mojo-lsp-server's semantic tokens instead; see lua/plugins/mojo.lua.

" Defined by the runtime file, never given a colour there.
hi def link mojoAttribute @variable.member

" Declarations and argument conventions. `fn` and `alias` stay highlighted by
" the runtime file: both are deprecated but still all over the stdlib.
syn keyword mojoStatement comptime deinit out ref read mut requires capturing
syn keyword mojoStatement trait nextgroup=mojoFunction skipwhite
syn keyword mojoException raises

" Traits and types introduced since the runtime file was written.
syn keyword mojoType AnyType Copyable Movable ImplicitlyCopyable
syn keyword mojoType ImplicitlyDestructible RegisterPassable TrivialRegisterPassable
syn keyword mojoType Writable Writer Equatable Hashable Sized Iterable Iterator
syn keyword mojoType Bool Optional Span StringSlice StaticString Codepoint Scalar Some
syn keyword mojoType List Dict InlineArray Pointer UnsafePointer OwnedPointer ArcPointer
syn keyword mojoType Origin MutOrigin ImmutOrigin MutAnyOrigin ImmutAnyOrigin
syn keyword mojoType MutExternalOrigin ImmutExternalOrigin StaticConstantOrigin
syn keyword mojoType Self

" Prelude functions.
syn keyword mojoBuiltin origin_of alloc abs min max open
