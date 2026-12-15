# frozen_string_literal: true

RSpec.describe RuboCop::Cop::Discourse::UseSafeHttpClient, :config do
  subject(:cop) { described_class.new(config) }

  let(:config) { RuboCop::Config.new }

  it "registers an offense for Net::HTTP" do
    expect_offense(<<~RUBY)
      Net::HTTP.get(URI(url))
      ^^^^^^^^^ Discourse/UseSafeHttpClient: Use `FinalDestination::HTTP` for outbound HTTP requests.
      Net::HTTP.start(uri.host, uri.port) { |http| http.request(request) }
      ^^^^^^^^^ Discourse/UseSafeHttpClient: Use `FinalDestination::HTTP` for outbound HTTP requests.
      ::Net::HTTP.new(host, port)
      ^^^^^^^^^^^ Discourse/UseSafeHttpClient: Use `FinalDestination::HTTP` for outbound HTTP requests.
      request = Net::HTTP::Post.new(uri)
                ^^^^^^^^^ Discourse/UseSafeHttpClient: Use `FinalDestination::HTTP` for outbound HTTP requests.
      class Client < Net::HTTP; end
                     ^^^^^^^^^ Discourse/UseSafeHttpClient: Use `FinalDestination::HTTP` for outbound HTTP requests.
    RUBY
  end

  it "registers an offense for open-uri" do
    expect_offense(<<~RUBY)
      require "open-uri"
      ^^^^^^^^^^^^^^^^^^ Discourse/UseSafeHttpClient: Use `FinalDestination::HTTP` for outbound HTTP requests.
      URI.open(url)
      ^^^^^^^^^^^^^ Discourse/UseSafeHttpClient: Use `FinalDestination::HTTP` for outbound HTTP requests.
      URI.parse(url).open
      ^^^^^^^^^^^^^^^^^^^ Discourse/UseSafeHttpClient: Use `FinalDestination::HTTP` for outbound HTTP requests.
      URI(url).open.read
      ^^^^^^^^^^^^^ Discourse/UseSafeHttpClient: Use `FinalDestination::HTTP` for outbound HTTP requests.
    RUBY
  end

  it "rejects direct clients and aliases" do
    expect_offense(<<~RUBY)
      Faraday.get(url)
      ^^^^^^^ Discourse/UseSafeHttpClient: Use `FinalDestination::HTTP` for outbound HTTP requests.
      ::Faraday.new(url)
      ^^^^^^^^^ Discourse/UseSafeHttpClient: Use `FinalDestination::HTTP` for outbound HTTP requests.
      Faraday::Connection.new(url)
      ^^^^^^^ Discourse/UseSafeHttpClient: Use `FinalDestination::HTTP` for outbound HTTP requests.
      Faraday::RackBuilder.new
      ^^^^^^^ Discourse/UseSafeHttpClient: Use `FinalDestination::HTTP` for outbound HTTP requests.
      client = Faraday
               ^^^^^^^ Discourse/UseSafeHttpClient: Use `FinalDestination::HTTP` for outbound HTTP requests.
      Excon.post(url)
      ^^^^^ Discourse/UseSafeHttpClient: Use `FinalDestination::HTTP` for outbound HTTP requests.
      require "faraday"
      ^^^^^^^^^^^^^^^^^ Discourse/UseSafeHttpClient: Use `FinalDestination::HTTP` for outbound HTTP requests.
    RUBY
  end

  it "allows the HTTP client and integrations with third party gems" do
    expect_no_offenses(<<~RUBY)
      rescue_from Faraday::Error
      rescue_from Faraday::TimeoutError
      class Formatter < Faraday::Logging::Formatter; end
      class Adapter < Faraday::Adapter::NetHttp; end
      builder.adapter FinalDestination::FaradayAdapter
      FinalDestination::HTTP.get_response(uri)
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
