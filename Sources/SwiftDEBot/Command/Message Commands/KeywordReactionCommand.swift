import DiscordBM

struct KeywordReactionCommand: MessageCommand {
  let helpText = ""

  /// Keys are lowercase because words match case-insensitively. This includes the German "nix" (nothing) on purpose.
  private static let emojiForWord = [
    "nix": "❄️",
    "nixos": "❄️",
    "tailscale": "🔗",
  ]

  /// The emoji to react with for `content`, each at most once.
  static func emoji(for content: String) -> [String] {
    let words = Set(content.split { !$0.isLetter && !$0.isNumber })
    return Array(Set(words.compactMap { emojiForWord[$0.lowercased()] }))
  }

  func run(client: DiscordClient, message: Gateway.MessageCreate) async throws {
    for emoji in Self.emoji(for: message.content) {
      try await client.addReaction(.unicodeEmoji(emoji), to: message.id, in: message.channel_id)
    }
  }
}
