class HelpArticle {
  const HelpArticle(this.title, this.body);

  final String title;
  final String body;

  /// Case-insensitive match on the title or the text. Empty matches all.
  bool matches(String query) {
    final needle = query.trim().toLowerCase();
    return title.toLowerCase().contains(needle) ||
        body.toLowerCase().contains(needle);
  }
}
