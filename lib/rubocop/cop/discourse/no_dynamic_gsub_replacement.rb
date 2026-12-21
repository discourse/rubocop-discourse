# frozen_string_literal: true

module RuboCop
  module Cop
    module Discourse
      # Disallows passing a dynamic replacement string as the second argument to
      # `gsub`, `gsub!`, `sub`, and `sub!`.
      #
      # When Ruby receives a string replacement, it parses backslash sequences
      # (`\&`, `\0`, `` \` ``, `\'`, `\+`, `\1`..`\9`, `\k<name>`) as regex
      # backreferences. If the replacement incorporates untrusted or user-derived
      # text (such as titles, display names, markup attributes, or URLs), an
      # attacker can include sequences like `\'` (the entire string after the
      # match) or `` \` `` (the entire string before the match) to:
      #
      # 1. Inject or relocate surrounding content across structural boundaries
      #    (for example, duplicating text from inside a code fence or quote into
      #    an active markup context during a rewrite).
      # 2. Trigger exponential string amplification when backreferences expand
      #    across multiple matches, exhausting CPU or memory.
      #
      # Passing a block (`gsub(pattern) { replacement }`) disables backreference
      # expansion and inserts the returned string literally.
      #
      # @example
      #   # bad
      #   text.gsub(pattern, replacement)
      #   text.sub!(placeholder, "prefix #{user_input}")
      #
      #   # good
      #   text.gsub(pattern) { replacement }
      #   text.sub!(placeholder) { "prefix #{user_input}" }
      #   text.gsub(/\s+/, " ")
      #   text.gsub(/[ab]/, "a" => "b")
      class NoDynamicGsubReplacement < Base
        MSG =
          "Use block form (`%<method>s(pattern) { replacement }`) instead of a dynamic " \
            "replacement argument. String replacements interpret `\\&`, `\\'`, `` \\` ``, `\\+`, " \
            "and `\\1` as regex backreferences, allowing untrusted input to duplicate surrounding " \
            "content or amplify output."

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
