# frozen_string_literal: true

module RuboCop
  module Cop
    module Discourse
      class NoUnsandboxedPdfReader < Base
        MSG = "Run `PDF::Reader` in a sandboxed subprocess via `Discourse::SafeExec.capture`."

        def_node_matcher :pdf_reader_call?, <<~PATTERN
          (send (const (const {nil? cbase} :PDF) :Reader) {:new :open} ...)
        PATTERN

        def on_send(node)
          add_offense(node) if pdf_reader_call?(node)
        end
        alias on_csend on_send
      end
    end
  end
end
