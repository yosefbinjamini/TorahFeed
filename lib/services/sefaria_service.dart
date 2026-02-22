import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/sefaria_ref.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class SefariaService {
  final String baseUrl = 'https://www.sefaria.org/api';

  static const List<Map<String, dynamic>> knownSchedules = [
    {
      'title': {'en': 'Parashat Hashavua'},
      'displayValue': {'en': 'Weekly Portion'},
      'category': 'Torah'
    },
    {
      'title': {'en': 'Haftarah'},
      'displayValue': {'en': 'Prophets'},
      'category': 'Tanakh'
    },
    {
      'title': {'en': 'Daf Yomi'},
      'displayValue': {'en': 'Daily Talmud'},
      'category': 'Talmud'
    },
    {
      'title': {'en': '929'},
      'displayValue': {'en': 'Tanakh'},
      'category': 'Tanakh'
    },
    {
      'title': {'en': 'Daily Mishnah'},
      'displayValue': {'en': 'Mishnah'},
      'category': 'Mishnah'
    },
    {
      'title': {'en': 'Daily Rambam'},
      'displayValue': {'en': 'Mishneh Torah'},
      'category': 'Halakhah'
    },
    {
      'title': {'en': 'Daily Rambam (3 Chapters)'},
      'displayValue': {'en': 'Mishneh Torah'},
      'category': 'Halakhah'
    },
    {
      'title': {'en': 'Daf a Week'},
      'displayValue': {'en': 'Talmud'},
      'category': 'Talmud'
    },
    {
      'title': {'en': 'Halakhah Yomit'},
      'displayValue': {'en': 'Daily Halakhah'},
      'category': 'Halakhah'
    },
    {
      'title': {'en': 'Arukh HaShulchan Yomi'},
      'displayValue': {'en': 'Halakhah'},
      'category': 'Halakhah'
    },
    {
      'title': {'en': 'Tanakh Yomi'},
      'displayValue': {'en': 'Daily Tanakh'},
      'category': 'Tanakh'
    },
    {
      'title': {'en': 'Chok LeYisrael'},
      'displayValue': {'en': 'Daily Study'},
      'category': 'Tanakh'
    },
    {
      'title': {'en': 'Tanya Yomi'},
      'displayValue': {'en': 'Daily Chassidut'},
      'category': 'Chasidut'
    },
    {
      'title': {'en': 'Yerushalmi Yomi'},
      'displayValue': {'en': 'Jerusalem Talmud'},
      'category': 'Talmud'
    },
  ];

  Future<Map<String, dynamic>?> getCalendar() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
      final cachedDate = prefs.getString('calendar_cache_date');
      final cachedData = prefs.getString('calendar_cache_data');

      if (cachedDate == today && cachedData != null) {
        // print('Using cached calendar for $today');
        return json.decode(cachedData);
      }

      final response = await http.get(Uri.parse('$baseUrl/calendars'));
      if (response.statusCode == 200) {
        final body = response.body;
        // Verify it's valid JSON before caching
        final data = json.decode(body);

        // Check if the response date actually matches today (API might return yesterday if timezone differs)
        // But usually we just cache whatever we got for "today"
        await prefs.setString('calendar_cache_date', today);
        await prefs.setString('calendar_cache_data', body);

        return data;
      }
    } catch (e) {
      print('Error fetching calendar: $e');
    }
    return null;
  }

  Future<SefariaRef?> getText(String ref) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      const cacheKeyPrefix =
          'sefaria_text_v7_'; // Final refresh with cleaned entities
      final cacheKey = '$cacheKeyPrefix$ref';

      // Try cache first
      final cachedType = prefs.getString(cacheKey);
      if (cachedType != null) {
        // print('Using cached text for $ref');
        return SefariaRef.fromJson(json.decode(cachedType));
      }

      var path = ref.startsWith('http') ? Uri.parse(ref).path : ref;
      path = path
          .replaceFirst('/api/v3/texts/', '')
          .replaceFirst('/texts/', '')
          .replaceFirst('api/v3/texts/', '')
          .replaceFirst('texts/', '');

      // Strip any query parameters if they were part of the ref string
      if (path.contains('?')) {
        path = path.split('?').first;
      }

      if (path.startsWith('/')) path = path.substring(1);

      final uri = Uri.https('www.sefaria.org', '/api/v3/texts/$path', {
        'version': ['english', 'hebrew'],
        'return_format': 'text_only',
      });

      final response = await http.get(uri);

      if (response.statusCode == 200) {
        // Cache the response
        await prefs.setString(cacheKey, response.body);
        return SefariaRef.fromJson(json.decode(response.body));
      } else {
        print(
            'Error fetching text $ref (at $uri): ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('Error fetching text $ref: $e');
    }
    return null;
  }
}
