# frozen_string_literal: true

RSpec.describe RuboCop::Cop::Discourse::UseSafeHttpClient, :config do
  subject(:cop) { described_class.new(config) }

  let(:config) { RuboCop::Config.new }

  before { config["Discourse/UseSafeHttpClient"]["Enabled"] = true }

  it "registers an offense for Net::HTTP" do
    expect_offense(<<~RUBY)
      Net::HTTP.get(URI(url))
      ^^^^^^^^^ Discourse/UseSafeHttpClient: Make outbound HTTP requests with Faraday or `FinalDestination`. Use `FinalDestination::HTTP` in place of `Net::HTTP`.
      Net::HTTP.start(uri.host, uri.port) { |http| http.request(request) }
      ^^^^^^^^^ Discourse/UseSafeHttpClient: Make outbound HTTP requests with Faraday or `FinalDestination`. Use `FinalDestination::HTTP` in place of `Net::HTTP`.
      ::Net::HTTP.new(host, port)
      ^^^^^^^^^^^ Discourse/UseSafeHttpClient: Make outbound HTTP requests with Faraday or `FinalDestination`. Use `FinalDestination::HTTP` in place of `Net::HTTP`.
      request = Net::HTTP::Post.new(uri)
                ^^^^^^^^^ Discourse/UseSafeHttpClient: Make outbound HTTP requests with Faraday or `FinalDestination`. Use `FinalDestination::HTTP` in place of `Net::HTTP`.
      class Client < Net::HTTP; end
                     ^^^^^^^^^ Discourse/UseSafeHttpClient: Make outbound HTTP requests with Faraday or `FinalDestination`. Use `FinalDestination::HTTP` in place of `Net::HTTP`.
    RUBY
  end

  it "registers an offense for open-uri" do
    expect_offense(<<~RUBY)
      require "open-uri"
      ^^^^^^^^^^^^^^^^^^ Discourse/UseSafeHttpClient: Make outbound HTTP requests with Faraday or `FinalDestination`. Use `FinalDestination::HTTP` in place of `Net::HTTP`.
      URI.open(url)
      ^^^^^^^^^^^^^ Discourse/UseSafeHttpClient: Make outbound HTTP requests with Faraday or `FinalDestination`. Use `FinalDestination::HTTP` in place of `Net::HTTP`.
      URI.parse(url).open
      ^^^^^^^^^^^^^^^^^^^ Discourse/UseSafeHttpClient: Make outbound HTTP requests with Faraday or `FinalDestination`. Use `FinalDestination::HTTP` in place of `Net::HTTP`.
      URI(url).open.read
      ^^^^^^^^^^^^^ Discourse/UseSafeHttpClient: Make outbound HTTP requests with Faraday or `FinalDestination`. Use `FinalDestination::HTTP` in place of `Net::HTTP`.
    RUBY
  end

  it "does not register an offense for Faraday and FinalDestination" do
    expect_no_offenses(<<~RUBY)
      Faraday.get(url)
      Faraday.new(url) { |f| f.request :json }
      FinalDestination::HTTP.start(uri.host, uri.port) { |http| http.request(request) }
      FinalDestination::HTTP::Post.new(uri)
      FinalDestination.new(url).get { |response, chunk, uri| chunk }
      response.is_a?(Net::HTTPSuccess)
      rescue_from Net::ReadTimeout
      File.open(path)
      URI.parse(url).host
    RUBY
  end
end
