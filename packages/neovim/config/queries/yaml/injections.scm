; extends

; Backbone project repos (backbone.yaml in the root), see plugin/treesitter.lua.
(block_mapping_pair
  key: (flow_node) @_key
  (#eq? @_key "python")
  (#backbone-repo?)
  value: (block_node
    (block_scalar) @injection.content
    (#set! injection.language "python")
    (#offset! @injection.content 0 1 0 0)))

(block_mapping_pair
  key: (flow_node) @_key
  (#any-of? @_key "sql" "query")
  (#backbone-repo?)
  value: (block_node
    (block_scalar) @injection.content
    (#set! injection.language "sql")
    (#offset! @injection.content 0 1 0 0)))
