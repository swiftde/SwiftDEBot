import DiscordBM

struct KeywordReactionCommand: MessageCommand {
  let helpText = ""

  /// Keys are lowercase because these words match case-insensitively.
  private static let emojiForWord = [
    "nixos": "❄️",
    "tailscale": "🔗",
  ]

  /// Words that only match as written, because another spelling is a common German word, e.g. "nix" (nothing).
  private static let emojiForExactWord = ["Nix": "❄️"]

  /// The emoji to react with for `content`, each at most once.
  static func emoji(for content: String) -> [String] {
    let words = Set(content.split { !$0.isLetter && !$0.isNumber })
    return Array(Set(words.compactMap { emojiForExactWord[String($0)] ?? emojiForWord[$0.lowercased()] }))
  }

  func run(client: DiscordClient, message: Gateway.MessageCreate) async throws {
    for emoji in Self.emoji(for: message.content) {
      try await client.addReaction(.unicodeEmoji(emoji), to: message.id, in: message.channel_id)
    }
  }
}
