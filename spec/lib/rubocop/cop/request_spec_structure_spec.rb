# frozen_string_literal: true

RSpec.describe RuboCop::Cop::Discourse::RequestSpecStructure, :config, :isolated_environment do
  subject(:cop) { described_class.new(config) }

  let(:config) do
    RuboCop::ConfigLoader.load_file(
      File.join(Gem.loaded_specs.fetch("rubocop-rspec").full_gem_path, "config/default.yml"),
    )
  end

  let(:controller_message) { described_class::CONTROLLER_MSG }
  let(:action_message) { described_class::ACTION_MSG }

  before do
    %w[
      app/controllers/bookmarks_controller.rb
      app/controllers/admin/bookmarks_controller.rb
      plugins/chat/app/controllers/chat/messages_controller.rb
    ].each do |path|
      FileUtils.mkdir_p(File.dirname(path))
      FileUtils.touch(path)
    end
  end

  it "accepts a controller with one group per action" do
    expect_no_offenses(<<~RUBY, "spec/requests/admin/bookmarks_controller_spec.rb")
      RSpec.describe Admin::BookmarksController do
        fab!(:user)

        shared_examples "a protected action" do
          context "when anonymous" do
          end
        end

        it "requires login" do
        end

        describe "#create" do
          context "when logged in" do
          end
        end

        describe "#destroy", :aggregate_failures, if: true do
        end
      end
    RUBY
  end

  it "accepts multisite and plugin specs that mirror a controller" do
    expect_no_offenses(<<~RUBY, "spec/requests/bookmarks_controller_multisite_spec.rb")
      RSpec.describe BookmarksController, type: :multisite do
      end
    RUBY

    expect_no_offenses(<<~RUBY, "plugins/chat/spec/requests/chat/messages_controller_spec.rb")
      describe Chat::MessagesController do
      end
    RUBY

    expect_no_offenses(<<~RUBY, "plugins/chat/spec/requests/bookmarks_controller_spec.rb")
      describe BookmarksController do
      end
    RUBY
  end

  it "reports outermost groups that do not describe the mirrored controller" do
    expect_offense(<<~RUBY, "spec/requests/bookmarks_controller_spec.rb", controller_message:)
      RSpec.describe "BookmarksController" do
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ %{controller_message}
        describe "nested groups are not reported again" do
        end
      end

      describe Admin::BookmarksController do
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ %{controller_message}
      end
    RUBY
  end

  it "reports file paths that do not mirror a controller" do
    expect_offense(<<~RUBY, "spec/requests/bookmarks_spec.rb", controller_message:)
      describe BookmarksController do
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^ %{controller_message}
      end
    RUBY

    expect_offense(<<~RUBY, "spec/requests/missing_controller_spec.rb", controller_message:)
      describe MissingController do
      ^^^^^^^^^^^^^^^^^^^^^^^^^^ %{controller_message}
      end
    RUBY
  end

  it "reports groups directly inside the controller that do not name one action" do
    expect_offense(<<~'RUBY', "spec/requests/bookmarks_controller_spec.rb", action_message:)
      RSpec.describe BookmarksController do
        describe "#create and #destroy" do
        ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ %{action_message}
        end

        describe "#create", "#destroy" do
        ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ %{action_message}
        end

        describe "GET #index" do
        ^^^^^^^^^^^^^^^^^^^^^ %{action_message}
        end

        describe "show" do
        ^^^^^^^^^^^^^^^ %{action_message}
        end

        context "when logged in" do
        ^^^^^^^^^^^^^^^^^^^^^^^^ %{action_message}
          describe "#show" do
          end
        end

        describe "##{action}" do
        ^^^^^^^^^^^^^^^^^^^^^ %{action_message}
        end

        describe BookmarkManager do
        ^^^^^^^^^^^^^^^^^^^^^^^^ %{action_message}
        end
      end
    RUBY
  end

  it "invalidates cached results when a controller file is added" do
    expect { FileUtils.touch("app/controllers/users_controller.rb") }.to change {
      cop.external_dependency_checksum
    }
  end
end
