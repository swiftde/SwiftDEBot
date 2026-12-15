import PropertyBased
import Testing

@testable import SwiftDEBot

private let emojiForKeyword = [
  "nix": "❄️",
  "nixos": "❄️",
  "tailscale": "🔗",
]

/// Keywords in random case, which must not affect matching.
private let keywords = zip(
  Gen<String?>.element(of: Array(emojiForKeyword.keys)).compactMap { $0 },
  Gen.bool.array(of: 9)
)
.map { keyword, flips in
  String(
    keyword.enumerated().map { offset, character in
      flips[offset] ? Character(character.uppercased()) : character
    }
  )
}
.array(of: 0...4)

/// Filler words that never spell a keyword.
private let fillers = Gen.lowercaseLetter.string(of: 1...6)
  .filter { emojiForKeyword[$0] == nil }
  .array(of: 0...6)

/// Non-letter separators that still delimit a whole word.
private let separators = Gen<String?>
  .element(of: [" ", "  ", "\n", "-", "?", "!", ".", ",", "(", ")", ": "])
  .compactMap { $0 }
  .array(of: 11)

struct KeywordReactionTests {
  @Test func reactsOncePerTopicMentioned() async {
    await propertyCheck(count: 500, input: fillers, keywords, separators) {
      fillers, keywords, separators in
      // Alternate fillers and keywords so keywords appear at the start, in the
      // middle and at the end of a message.
      var words: [String] = []
      for index in 0..<max(fillers.count, keywords.count) {
        if index < fillers.count { words.append(fillers[index]) }
        if index < keywords.count { words.append(keywords[index]) }
      }
      let content = zip(words, separators.dropFirst())
        .reduce(separators[0]) { $0 + $1.0 + $1.1 }

      let emoji = KeywordReactionCommand.emoji(for: content)
      #expect(Set(emoji) == Set(keywords.compactMap { emojiForKeyword[$0.lowercased()] }))
      #expect(emoji.count == Set(emoji).count)
    }
  }

  @Test(arguments: [
    "Nixie",
    "MyNix",
    "Tailscales",
  ])
  func ignoresKeywordsInsideLongerWords(content: String) {
    #expect(KeywordReactionCommand.emoji(for: content).isEmpty)
  }
}
