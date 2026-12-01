; extends

; Highlight `shellHook` strings as bash, which nvim-treesitter doesn't highlight.
(binding
  attrpath: (attrpath
    attr: (identifier) @_attr
    (#eq? @_attr "shellHook"))
  ; Only string fragments are injected so that Nix interpolations (`${...}`)
  ; are left to the Nix highlighter.
  expression: [
    (string_expression
      (string_fragment) @injection.content)
    (indented_string_expression
      (string_fragment) @injection.content)
  ]
  (#set! injection.language "bash")
  ; The parser splits an escaped `''${VAR}` into separate fragments
  ; (`$` and `{VAR}...`), so they must be joined to form valid bash.
  (#set! injection.combined))
