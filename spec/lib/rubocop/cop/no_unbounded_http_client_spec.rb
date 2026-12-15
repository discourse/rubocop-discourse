# frozen_string_literal: true

RSpec.describe RuboCop::Cop::Discourse::NoUnboundedHttpClient, :config do
  subject(:cop) { described_class.new(config) }

  let(:config) { RuboCop::Config.new }

  before { config["Discourse/NoUnboundedHttpClient"]["Enabled"] = true }

  it "registers an offense for Net::HTTP connections" do
    expect_offense(<<~RUBY)
      Net::HTTP.get(URI(url))
      ^^^^^^^^^^^^^^^^^^^^^^^ Discourse/NoUnboundedHttpClient: Make outbound HTTP requests with Faraday or `FinalDestination`, which apply Discourse's request limits.
      Net::HTTP.start(uri.host, uri.port) { |http| http.request(request) }
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Discourse/NoUnboundedHttpClient: Make outbound HTTP requests with Faraday or `FinalDestination`, which apply Discourse's request limits.
      ::Net::HTTP.new(host, port)
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^ Discourse/NoUnboundedHttpClient: Make outbound HTTP requests with Faraday or `FinalDestination`, which apply Discourse's request limits.
      Net::HTTP.post_form(uri, params)
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Discourse/NoUnboundedHttpClient: Make outbound HTTP requests with Faraday or `FinalDestination`, which apply Discourse's request limits.
    RUBY
  end

  it "registers an offense for open-uri" do
    expect_offense(<<~RUBY)
      require "open-uri"
      ^^^^^^^^^^^^^^^^^^ Discourse/NoUnboundedHttpClient: Make outbound HTTP requests with Faraday or `FinalDestination`, which apply Discourse's request limits.
      URI.open(url)
      ^^^^^^^^^^^^^ Discourse/NoUnboundedHttpClient: Make outbound HTTP requests with Faraday or `FinalDestination`, which apply Discourse's request limits.
      URI.parse(url).open
      ^^^^^^^^^^^^^^^^^^^ Discourse/NoUnboundedHttpClient: Make outbound HTTP requests with Faraday or `FinalDestination`, which apply Discourse's request limits.
      URI(url).open.read
      ^^^^^^^^^^^^^ Discourse/NoUnboundedHttpClient: Make outbound HTTP requests with Faraday or `FinalDestination`, which apply Discourse's request limits.
    RUBY
  end

  it "does not register an offense for Faraday and FinalDestination" do
    expect_no_offenses(<<~RUBY)
      Faraday.get(url)
      Faraday.new(url) { |f| f.request :json }
      FinalDestination::HTTP.start(uri.host, uri.port) { |http| http.request(request) }
      FinalDestination::HTTP.get(URI(url))
      FinalDestination.new(url).get { |response, chunk, uri| chunk }
      request = Net::HTTP::Post.new(uri)
      response.is_a?(Net::HTTPSuccess)
      File.open(path)
      URI.parse(url).host
    RUBY
  end
end
