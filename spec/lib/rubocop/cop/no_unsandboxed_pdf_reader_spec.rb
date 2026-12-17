# frozen_string_literal: true

RSpec.describe RuboCop::Cop::Discourse::NoUnsandboxedPdfReader, :config do
  subject(:cop) { described_class.new(config) }

  let(:config) { RuboCop::Config.new }

  it "registers an offense for PDF::Reader calls" do
    expect_offense(<<~RUBY)
      PDF::Reader.open(path) { |reader| reader.pages.map(&:text) }
      ^^^^^^^^^^^^^^^^^^^^^^ Discourse/NoUnsandboxedPdfReader: Run `PDF::Reader` in a sandboxed subprocess via `Discourse::SafeExec.capture`.
      ::PDF::Reader.new(StringIO.new(bytes))
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Discourse/NoUnsandboxedPdfReader: Run `PDF::Reader` in a sandboxed subprocess via `Discourse::SafeExec.capture`.
    RUBY
  end

  it "allows PDF::Reader error constants and SafeExec extraction" do
    expect_no_offenses(<<~RUBY)
      begin
        DiscourseAi::Completions::SandboxedDocumentExtractor.extract_pdf_pages(path)
      rescue PDF::Reader::MalformedPDFError
        nil
      end
    RUBY
  end
end
