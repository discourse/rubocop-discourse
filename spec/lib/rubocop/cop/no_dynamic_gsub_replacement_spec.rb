# frozen_string_literal: true

RSpec.describe RuboCop::Cop::Discourse::NoDynamicGsubReplacement, :config do
  subject(:cop) { described_class.new(config) }

  let(:config) { RuboCop::Config.new }

  it "registers an offense for dynamic replacements in gsub, gsub!, sub, and sub!" do
    expect_offense(<<~RUBY)
      raw.gsub(match, replacement)
                      ^^^^^^^^^^^ Discourse/NoDynamicGsubReplacement: Use block form (`gsub(pattern) { replacement }`) instead of a dynamic replacement argument. String replacements interpret `\\&`, `\\'`, `` \\` ``, `\\+`, and `\\1` as regex backreferences, allowing untrusted input to duplicate surrounding content or amplify output.
      raw.gsub!(pattern, upload.url)
                         ^^^^^^^^^^ Discourse/NoDynamicGsubReplacement: Use block form (`gsub!(pattern) { replacement }`) instead of a dynamic replacement argument. String replacements interpret `\\&`, `\\'`, `` \\` ``, `\\+`, and `\\1` as regex backreferences, allowing untrusted input to duplicate surrounding content or amplify output.
      raw.sub(pattern, "prefix \#{value}")
                       ^^^^^^^^^^^^^^^^^ Discourse/NoDynamicGsubReplacement: Use block form (`sub(pattern) { replacement }`) instead of a dynamic replacement argument. String replacements interpret `\\&`, `\\'`, `` \\` ``, `\\+`, and `\\1` as regex backreferences, allowing untrusted input to duplicate surrounding content or amplify output.
      raw&.sub!(pattern, cond ? a : b)
                         ^^^^^^^^^^^^ Discourse/NoDynamicGsubReplacement: Use block form (`sub!(pattern) { replacement }`) instead of a dynamic replacement argument. String replacements interpret `\\&`, `\\'`, `` \\` ``, `\\+`, and `\\1` as regex backreferences, allowing untrusted input to duplicate surrounding content or amplify output.
      raw.gsub(pattern, @replacement)
                        ^^^^^^^^^^^^ Discourse/NoDynamicGsubReplacement: Use block form (`gsub(pattern) { replacement }`) instead of a dynamic replacement argument. String replacements interpret `\\&`, `\\'`, `` \\` ``, `\\+`, and `\\1` as regex backreferences, allowing untrusted input to duplicate surrounding content or amplify output.
    RUBY
  end

  it "allows literal strings, line-wrapped static strings, hashes, constants, block form, and non-string sub calls" do
    expect_no_offenses(<<~RUBY)
      raw.gsub(/\\s+/, " ")
      raw.sub(/^foo/, '\\1')
      raw.gsub(
        /foo/,
        "first line " \\
        "second line",
      )
      raw.gsub(/[ab]/, "a" => "b", "b" => "a")
      raw.gsub(pattern, REPLACEMENT_MAP)
      raw.gsub(pattern, &:upcase)
      raw.gsub(match) { replacement }
      raw.sub!(pattern) { upload.url }
      raw.gsub(pattern)
      sub(pattern, replacement)
      amount.sub(other, 2)
    RUBY
  end
end
