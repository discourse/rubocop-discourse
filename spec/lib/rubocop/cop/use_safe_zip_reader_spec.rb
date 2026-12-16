# frozen_string_literal: true

RSpec.describe RuboCop::Cop::Discourse::UseSafeZipReader, :config do
  subject(:cop) { described_class.new(config) }

  let(:config) { RuboCop::Config.new }

  it "registers an offense for direct Zip::File and Zip::InputStream reads" do
    expect_offense(<<~RUBY)
      Zip::File.open(path) { |zf| zf.entries }
      ^^^^^^^^^^^^^^^^^^^^ Discourse/UseSafeZipReader: Use `Compression::SafeZipReader.open` for reading ZIP archives.
      ::Zip::File.open(path)
      ^^^^^^^^^^^^^^^^^^^^^^ Discourse/UseSafeZipReader: Use `Compression::SafeZipReader.open` for reading ZIP archives.
      Zip::File.foreach(path) { |entry| entry.name }
      ^^^^^^^^^^^^^^^^^^^^^^^ Discourse/UseSafeZipReader: Use `Compression::SafeZipReader.open` for reading ZIP archives.
      Zip::File.new(path)
      ^^^^^^^^^^^^^^^^^^^ Discourse/UseSafeZipReader: Use `Compression::SafeZipReader.open` for reading ZIP archives.
      Zip::File.open_buffer(io)
      ^^^^^^^^^^^^^^^^^^^^^^^^^ Discourse/UseSafeZipReader: Use `Compression::SafeZipReader.open` for reading ZIP archives.
      Zip::InputStream.open(path) { |io| io.get_next_entry }
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^ Discourse/UseSafeZipReader: Use `Compression::SafeZipReader.open` for reading ZIP archives.
      ::Zip::InputStream.new(io)
      ^^^^^^^^^^^^^^^^^^^^^^^^^^ Discourse/UseSafeZipReader: Use `Compression::SafeZipReader.open` for reading ZIP archives.
    RUBY
  end

  it "allows Compression::SafeZipReader, count_entries, and creating new ZIP archives" do
    expect_no_offenses(<<~RUBY)
      Compression::SafeZipReader.open(path, max_entries: 100) { |reader| reader.entries }
      Zip::File.count_entries(path)
      Zip::File.open(output_path, create: true) { |zf| zf.add("a.txt", src) }
      ::Zip::File.open(output_path, create: true) { |zf| zf.add("a.txt", src) }
    RUBY
  end
end
