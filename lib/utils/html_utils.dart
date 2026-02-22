class HtmlUtils {
  static String stripHtml(String htmlString) {
    if (htmlString.isEmpty) return htmlString;

    // Replace <br> with newlines first to preserve formatting
    var text =
        htmlString.replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n');

    // Remove all other HTML tags
    text = text.replaceAll(RegExp(r'<[^>]*>'), '');

    // Replace common HTML entities with their character equivalents
    text = text
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'");

    // Generic regex for other entities if any remain
    text = text.replaceAll(RegExp(r'&[a-zA-Z0-9#]+;'), ' ');

    // Remove extra spaces sequence (except newlines)
    text = text.replaceAll(RegExp(r'[ \t]+'), ' ');

    return text.trim();
  }
}
