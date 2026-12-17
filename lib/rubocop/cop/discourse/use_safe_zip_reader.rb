# frozen_string_literal: true

module RuboCop
  module Cop
    module Discourse
      class UseSafeZipReader < Base
        MSG = "Use `Compression::SafeZipReader.open` for reading ZIP archives."

        def_node_matcher :zip_file_read?, <<~PATTERN
          (send (const (const {nil? cbase} :Zip) :File) {:open :foreach :new :open_buffer} ...)
        PATTERN

        def_node_matcher :zip_input_stream?, <<~PATTERN
          (send (const (const {nil? cbase} :Zip) :InputStream) {:open :new} ...)
        PATTERN

        def_node_matcher :create_true_kwarg?, <<~PATTERN
          (hash <$(pair (sym :create) (true)) ...>)
        PATTERN

        def on_send(node)
          if zip_input_stream?(node)
            add_offense(node)
          elsif zip_file_read?(node) && !creating_archive?(node)
            add_offense(node)
          end
        end
        alias on_csend on_send

        private

        def creating_archive?(node)
          node.arguments.any? { |arg| create_true_kwarg?(arg) }
        end
      end
    end
  end
end
