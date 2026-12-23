# frozen_string_literal: true

module RuboCop
  module Cop
    module Discourse
      # Request specs test controllers. The outermost group describes the
      # controller class, and each group directly inside it describes one action.
      #
      # @example
      #   # bad
      #   RSpec.describe "Bookmarks" do
      #   end
      #
      #   # bad
      #   RSpec.describe BookmarksController do
      #     describe "#create and #destroy" do
      #     end
      #
      #     describe "GET #index" do
      #     end
      #
      #     context "when logged in" do
      #     end
      #   end
      #
      #   # good
      #   RSpec.describe BookmarksController do
      #     describe "#create" do
      #       context "when logged in" do
      #       end
      #     end
      #
      #     describe "#destroy" do
      #     end
      #   end
      class RequestSpecStructure < RuboCop::Cop::RSpec::Base
        CONTROLLER_MSG =
          "Describe a controller class in request specs. Move specs for anything else out of `spec/requests`."
        ACTION_MSG =
          'Describe a single controller action, such as `describe "#show"`, directly inside the controller group.'

        def on_block(node)
          return unless example_group?(node)

          enclosing_groups = node.each_ancestor(:any_block).select { |block| spec_group?(block) }

          if enclosing_groups.empty?
            add_offense(node.send_node, message: CONTROLLER_MSG) unless controller_group?(node)
          elsif enclosing_groups.one? && controller_group?(enclosing_groups.first)
            add_offense(node.send_node, message: ACTION_MSG) unless action_group?(node)
          end
        end
        alias on_numblock on_block
        alias on_itblock on_block

        private

        def_node_matcher :controller_group?, <<~'PATTERN'
          (any_block (send #rspec? #ExampleGroups.all (const _ /Controller\z/) ...) ...)
        PATTERN

        def_node_matcher :action_group?, <<~'PATTERN'
          (any_block (send _ _ (str /\A#\w+\z/) {hash sym}*) ...)
        PATTERN
      end
    end
  end
end
