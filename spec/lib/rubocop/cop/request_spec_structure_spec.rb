# frozen_string_literal: true

RSpec.describe RuboCop::Cop::Discourse::RequestSpecStructure, :config do
  subject(:cop) { described_class.new(config) }

  let(:config) do
    RuboCop::ConfigLoader.load_file(
      File.join(Gem.loaded_specs.fetch("rubocop-rspec").full_gem_path, "config/default.yml"),
    )
  end

  let(:controller_message) { described_class::CONTROLLER_MSG }
  let(:action_message) { described_class::ACTION_MSG }

  it "accepts a controller with one group per action" do
    expect_no_offenses(<<~RUBY)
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

  it "accepts a controller described inside a module" do
    expect_no_offenses(<<~RUBY)
      module Chat
        describe MessagesController do
          describe "#index" do
          end
        end
      end
    RUBY
  end

  it "reports outermost groups that do not describe a controller class" do
    expect_offense(<<~RUBY, controller_message:)
      RSpec.describe "BookmarksController" do
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ %{controller_message}
        describe "nested groups are not reported again" do
        end
      end

      describe Middleware::DefaultHeaders do
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ %{controller_message}
      end
    RUBY
  end

  it "reports groups directly inside the controller that do not name one action" do
    expect_offense(<<~'RUBY', action_message:)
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
end
