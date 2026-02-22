import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/post.dart';

class FeedCacheService {
  static const String _key = 'feed_cache_v1';

  Future<void> saveFeed(List<Post> posts) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = posts.map((p) => p.toJson()).toList();
      await prefs.setString(_key, json.encode(jsonList));
    } catch (e) {
      print('Error saving feed cache: $e');
    }
  }

  Future<List<Post>> getFeed() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_key);
      if (jsonString != null) {
        final List<dynamic> jsonList = json.decode(jsonString);
        return jsonList.map((j) => Post.fromJson(j)).toList();
      }
    } catch (e) {
      print('Error loading feed cache: $e');
    }
    return [];
  }
}
