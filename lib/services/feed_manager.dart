import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/post.dart';
import 'calendar_preference_service.dart';
import 'sefaria_service.dart';
import 'youtube_service.dart';
import 'author_service.dart';
import 'feed_cache_service.dart';
import '../utils/html_utils.dart';
import '../providers/locale_provider.dart';
import 'package:flutter/material.dart';

final feedProvider =
    StateNotifierProvider<FeedNotifier, AsyncValue<List<Post>>>((ref) {
  return FeedNotifier(
    sefariaService: SefariaService(),
    youtubeService: YoutubeService(),
    authorService: AuthorService(),
    calendarPreferenceService: CalendarPreferenceService(),
    feedCacheService: FeedCacheService(),
    locale: ref.watch(localeProvider),
  );
});

class FeedNotifier extends StateNotifier<AsyncValue<List<Post>>> {
  final SefariaService sefariaService;
  final YoutubeService youtubeService;
  final AuthorService authorService;
  final CalendarPreferenceService calendarPreferenceService;
  final FeedCacheService feedCacheService;
  final Locale locale;

  FeedNotifier({
    required this.sefariaService,
    required this.youtubeService,
    required this.authorService,
    required this.calendarPreferenceService,
    required this.feedCacheService,
    required this.locale,
  }) : super(const AsyncValue.loading()) {
    _init();
  }

  Future<void> _init() async {
    // 1. Load from cache immediately
    final cachedPosts = await feedCacheService.getFeed();
    if (cachedPosts.isNotEmpty) {
      state = AsyncValue.data(cachedPosts);
    }

    // 2. Fetch fresh data in background
    await loadFeed();
  }

  Future<void> loadFeed() async {
    try {
      // Only show loading if we have no data at all
      if (state.value == null || state.value!.isEmpty) {
        state = const AsyncValue.loading();
      }

      final List<Post> posts = [];

      // 1. Load Calendar Content (Dynamic Authors)
      await _loadCalendarContent(posts);

      // 2. Load Manually Added Authors
      final authors = await authorService.getAuthors();
      for (var author in authors) {
        try {
          if (author.id == 'sefaria') {
            // Legacy/Deprecated: handled by calendar now, skipping to avoid duplicates
            // OR keep if user specifically enabled "Sefaria" generic author?
            // For now, let's assume 'sefaria' in generic author list is redundant.
            continue;
          } else {
            // Filter authors by language if specified
            if (author.language != null &&
                author.language != locale.languageCode) {
              continue;
            }

            // Assume YouTube channel for now
            final videos =
                await youtubeService.getChannelVideos(author.id, author.name);
            posts.addAll(videos);
          }
        } catch (e) {
          print('Error loading content for ${author.name}: $e');
        }
      }

      if (posts.isEmpty) {
        posts.add(Post(
          id: 'welcome_post',
          author: const Author(id: 'system', name: 'TorahFeed'),
          date: DateTime.now(),
          type: PostType.text,
          title: 'Welcome to TorahFeed',
          content:
              'It looks like your feed is empty. Manage authors to add content!',
        ));
      }

      posts.shuffle(); // Randomize feed
      state = AsyncValue.data(posts);

      // 3. Save to cache
      await feedCacheService.saveFeed(posts);
    } catch (e, stack) {
      // If we have cached data, don't show error screen, just log
      if (state.hasValue && state.value!.isNotEmpty) {
        print('Error refreshing feed: $e');
      } else {
        state = AsyncValue.error(e, stack);
      }
    }
  }

  Future<void> toggleReadStatus(String postId) async {
    final updatedPosts = state.value!.map((post) {
      if (post.id == postId) {
        return post.copyWith(isRead: !post.isRead);
      }
      return post;
    }).toList();
    state = AsyncValue.data(updatedPosts);
    await _saveToCache(updatedPosts);
  }

  Future<void> _saveToCache(List<Post> posts) async {
    // This method is intended to save the current list of posts to cache.
    // The provided snippet for _saveToCache in the instruction was incomplete
    // and appeared to be a copy of the beginning of _loadCalendarContent.
    // Assuming the intent was to save the posts to the feed cache service.
    await feedCacheService.saveFeed(posts);
  }

  Future<void> _loadCalendarContent(List<Post> posts) async {
    final calendar = await sefariaService.getCalendar();
    if (calendar != null && calendar['calendar_items'] != null) {
      final items = calendar['calendar_items'] as List;

      for (var item in items) {
        // Use english title as ID since it's stable enough for this context
        final String title = item['title']['en'];
        var ref = item['ref'] ?? item['url'] ?? '';

        // If it's a full URL, try to extract the last part which is likely the tref
        if (ref.startsWith('http')) {
          final uri = Uri.parse(ref);
          // For Sefaria URLs like https://www.sefaria.org/Genesis.1.1, path is /Genesis.1.1
          ref = uri.path.startsWith('/') ? uri.path.substring(1) : uri.path;
          // Strip any query params from the path if they were wrongly included
          if (ref.contains('?')) {
            ref = ref.split('?').first;
          }
        }

        // Check if enabled
        if (await calendarPreferenceService.isItemEnabled(title)) {
          // Fetch text content if it's a text-based item
          // Optimization: We could lazy load text, but for feed we likely want it ready.
          // However, simply using the description from calendar might be enough for a preview?
          // User requested "show these authors in the feed".

          String content =
              item['description']?['en'] ?? item['displayValue']['en'];
          String? hebrewContent =
              item['description']?['he'] ?? item['displayValue']['he'];

          // If it's a Ref type (like Tanakh, Talmud), we might want the actual text.
          // Let's try to fetch text if it's a specific ref type that usually has text logic.
          // But 'Parashat Hashavua' logic returned earlier was complex (aliyot etc).
          // Let's stick to the previous logic of fetching text for "Parashat Hashavua"
          // or generalized for any Ref if possible, otherwise fall back to description.

          try {
            if (item['category'] == 'Tanakh' ||
                item['category'] == 'Talmud' ||
                item['category'] == 'Mishnah' ||
                item['category'] == 'Halakhah') {
              final textData = await sefariaService.getText(ref);
              if (textData != null) {
                if (textData.text.isNotEmpty) {
                  // If V3 returns text, it might be a list of strings
                  content = HtmlUtils.stripHtml(textData.text.join('\n\n'));
                }
                if (textData.he.isNotEmpty) {
                  hebrewContent = HtmlUtils.stripHtml(textData.he.join('\n\n'));
                }
              }
            }
          } catch (e) {
            print('Failed to fetch text for $ref: $e');
          }

          posts.add(Post(
            id: 'calendar_${item['order']}_$ref',
            author: Author(
              id: title, // ID is the Title (e.g. "Daf Yomi")
              name: title,
              description: item['category'],
              imageUrl: 'https://www.sefaria.org/static/img/logo.png',
            ),
            date: DateTime.now(),
            type: PostType.text,
            title: item['displayValue']['en'],
            hebrewTitle: item['displayValue']['he'] ?? item['title']['he'],
            content: content,
            hebrewContent: hebrewContent,
            sefariaRef: ref,
            externalLink: 'https://www.sefaria.org/$ref',
          ));
        }
      }
    }
  }
}
