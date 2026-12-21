# frozen_string_literal: true

module RuboCop
  module Cop
    module Discourse
      class NoDynamicGsubReplacement < Base
        MSG =
          "Use block form (`%<method>s(pattern) { replacement }`) instead of a dynamic " \
            "replacement argument so backslash sequences are not interpreted as backreferences."

        TARGET_METHODS = %i[gsub gsub! sub sub!].freeze
        SAFE_LITERAL_TYPES = %i[
          str
          hash
          const
          block_pass
          int
          float
          rational
          complex
          sym
          true
          false
          nil
        ].freeze

        def on_send(node)
          return unless target_call?(node)

          replacement = node.arguments[1]
          return if safe_replacement?(replacement)

          add_offense(replacement, message: format(MSG, method: node.method_name))
        end
        alias on_csend on_send

        private

        def target_call?(node)
          node.receiver && TARGET_METHODS.include?(node.method_name) && node.arguments.size == 2
        end

        def safe_replacement?(node)
          return true if SAFE_LITERAL_TYPES.include?(node.type)
          return true if static_dstr?(node)

          false
        end

        def static_dstr?(node)
          node.dstr_type? && node.children.all? { |child| child.str_type? || static_dstr?(child) }
        end
      end
    end
  end
end
