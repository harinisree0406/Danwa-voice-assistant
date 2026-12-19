class ChatMessage {
  final String text;
  final bool isUser;
  final List<Map<String, dynamic>> cards;

  ChatMessage({required this.text, required this.isUser, this.cards = const []});
}