import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/post.dart';

class AuthorService {
  static const String _authorsKey = 'subscribed_authors';

  // Default authors
  static const List<Author> defaultAuthors = [
    Author(
      id: 'sefaria',
      name: 'Sefaria - Text',
      imageUrl: 'https://www.sefaria.org/static/img/logo.png',
      description: 'Weekly Torah Portion',
    ),
    Author(
      id: 'UCwiVeBUpUQGOLhEd9DSMMrg',
      name: 'Rabbi YY Jacobson',
      description: 'TheYYJacobson (English)',
      language: 'en',
    ),
    Author(
      id: 'UCsTNCBDycmpmxZ3nDt_2rig',
      name: "הרב יוסף יצחק ג'ייקובסון",
      description: 'YY Jacobson (Hebrew)',
      language: 'he',
    ),
  ];

  Future<List<Author>> getAuthors() async {
    final prefs = await SharedPreferences.getInstance();
    final String? authorsJson = prefs.getString(_authorsKey);

    if (authorsJson == null) {
      // First run: save defaults and return them
      await saveAuthors(defaultAuthors);
      return defaultAuthors;
    }

    try {
      final List<dynamic> decoded = jsonDecode(authorsJson);
      return decoded.map((item) => Author.fromJson(item)).toList();
    } catch (e) {
      print('Error parsing authors: $e');
      return defaultAuthors;
    }
  }

  Future<void> saveAuthors(List<Author> authors) async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(authors.map((a) => a.toJson()).toList());
    await prefs.setString(_authorsKey, encoded);
  }

  Future<void> addAuthor(Author author) async {
    final authors = await getAuthors();
    // Check for duplicates
    if (!authors.any((a) => a.id == author.id)) {
      authors.add(author);
      await saveAuthors(authors);
    }
  }

  Future<void> removeAuthor(String authorId) async {
    final authors = await getAuthors();
    authors.removeWhere((a) => a.id == authorId);
    await saveAuthors(authors);
  }

  Future<void> resetDefaults() async {
    await saveAuthors(defaultAuthors);
  }
}
