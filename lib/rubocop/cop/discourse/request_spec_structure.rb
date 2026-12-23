# frozen_string_literal: true

module RuboCop
  module Cop
    module Discourse
      # Request specs test controllers. The spec file mirrors the controller file,
      # the outermost group describes that controller by its full name, and each
      # group directly inside it describes one action.
      #
      # A plugin spec may mirror a controller in the plugin, or one in Discourse core
      # when the plugin is checked out under `plugins/`.
      # Multisite specs live in a separate `*_controller_multisite_spec.rb` file.
      #
      # @example
      #   # app/controllers/admin/users_controller.rb
      #   # spec/requests/admin/users_controller_spec.rb
      #
      #   # bad
      #   RSpec.describe "Admin users" do
      #   end
      #
      #   # bad
      #   RSpec.describe UsersController do
      #   end
      #
      #   # good
      #   RSpec.describe Admin::UsersController do
      #   end
      #
      # @example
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
          "Mirror a controller: `spec/requests/admin/users_controller_spec.rb` describes `Admin::UsersController` from `app/controllers/admin/users_controller.rb`. Move other specs out of `spec/requests`."
        ACTION_MSG =
          'Describe a single controller action, such as `describe "#show"`, directly inside the controller group.'

        def on_block(node)
          return unless example_group?(node)

          enclosing_groups = node.each_ancestor(:any_block).select { |block| spec_group?(block) }

          if enclosing_groups.empty?
            add_offense(node.send_node, message: CONTROLLER_MSG) unless mirrors_controller?(node)
          elsif enclosing_groups.one? && controller_group?(enclosing_groups.first)
            add_offense(node.send_node, message: ACTION_MSG) unless action_group?(node)
          end
        end
        alias on_numblock on_block
        alias on_itblock on_block

        def external_dependency_checksum
          controller_paths = Dir.glob("{,plugins/*/}app/controllers/**/*_controller.rb").sort
          Digest::SHA1.hexdigest(controller_paths.join("\n"))
        end

        private

        def_node_matcher :described_constant, <<~PATTERN
          (any_block (send _ _ $const ...) ...)
        PATTERN

        def_node_matcher :controller_group?, <<~'PATTERN'
          (any_block (send #rspec? #ExampleGroups.all (const _ /Controller\z/) ...) ...)
        PATTERN

        def_node_matcher :action_group?, <<~'PATTERN'
          (any_block (send _ _ (str /\A#\w+\z/) {hash sym}*) ...)
        PATTERN

        def mirrors_controller?(node)
          constant_name = described_constant(node)&.const_name
          return false unless constant_name && mirrored_controller

          constant_name.gsub("::", "/").casecmp?(mirrored_controller.delete("_"))
        end

        def mirrored_controller
          app_root, spec_path =
            File.expand_path(processed_source.file_path).split("/spec/requests/", 2)
          controller = spec_path&.slice(/\A(.+_controller)(?:_multisite)?_spec\.rb\z/, 1)
          return unless controller

          core_root = app_root.sub(%r{/plugins/[^/]+\z}, "")
          paths = [app_root, core_root].map { |root| "#{root}/app/controllers/#{controller}.rb" }
          controller if paths.any? { |path| File.exist?(path) }
        end
      end
    end
  end
end
