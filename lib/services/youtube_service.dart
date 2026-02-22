import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/post.dart';

class YoutubeService {
  Future<List<Post>> getChannelVideos(
      String channelId, String channelName) async {
    final rssUrl =
        'https://www.youtube.com/feeds/videos.xml?channel_id=$channelId';
    // Use a CORS proxy for web
    final url = Uri.parse(
        'https://api.allorigins.win/get?url=${Uri.encodeComponent(rssUrl)}');

    try {
      final response = await http.get(url);
      print('YouTube RSS Status for $channelName: ${response.statusCode}');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final xml = data['contents'];
        final result = _parseRss(xml, channelId, channelName);
        print('Parsed ${result.length} videos for $channelName');
        return result;
      } else {
        print('Failed to fetch YouTube RSS: ${response.body}');
      }
    } catch (e) {
      print('Error fetching YouTube RSS for $channelName: $e');
    }
    return [];
  }

  List<Post> _parseRss(String xml, String channelId, String channelName) {
    try {
      final posts = <Post>[];
      // Regex for parsing basic XML structure (sufficient for YouTube RSS)
      final entryRegex = RegExp(r'<entry>(.*?)</entry>', dotAll: true);
      final idRegex = RegExp(r'<yt:videoId>(.*?)</yt:videoId>');
      final titleRegex = RegExp(r'<title>(.*?)</title>');
      final publishedRegex = RegExp(r'<published>(.*?)</published>');

      // Filter for last 7 days
      final sevenDaysAgo = DateTime.now().subtract(const Duration(days: 7));
      print('Filtering Line: videos must be after $sevenDaysAgo');

      final matches = entryRegex.allMatches(xml);
      print('Found ${matches.length} entries in XML');

      for (final match in matches) {
        final entry = match.group(1)!;
        final idMatch = idRegex.firstMatch(entry);
        final titleMatch = titleRegex.firstMatch(entry);
        final publishedMatch = publishedRegex.firstMatch(entry);

        if (idMatch != null && titleMatch != null && publishedMatch != null) {
          final id = idMatch.group(1)!;
          final title = titleMatch.group(1)!;
          final publishedStr = publishedMatch.group(1)!;

          try {
            final date = DateTime.parse(publishedStr);
            print('Video $title published at $date');
            if (date.isAfter(sevenDaysAgo)) {
              posts.add(Post(
                id: 'yt_$id',
                author: Author(
                    id: channelId,
                    name: channelName,
                    description: 'YouTube Channel',
                    imageUrl:
                        'https://upload.wikimedia.org/wikipedia/commons/e/ef/Youtube_logo.png'),
                date: date,
                type: PostType.video,
                title: title,
                mediaUrl: 'https://www.youtube.com/watch?v=$id',
                externalLink: 'https://www.youtube.com/watch?v=$id',
              ));
            } else {
              print('Video skipped (too old)');
            }
          } catch (e) {
            print('Error parsing date for youtube video: $publishedStr');
          }
        }
      }
      return posts;
    } catch (e) {
      print('Critical error parsing RSS: $e');
      return [];
    }
  }
}
