import 'package:flutter/material.dart';
import '../services/author_service.dart';
import '../services/sefaria_service.dart';
import '../services/calendar_preference_service.dart';
import '../models/post.dart';
import 'widgets/add_author_dialog.dart';

class ManageAuthorsScreen extends StatefulWidget {
  const ManageAuthorsScreen({super.key});

  @override
  State<ManageAuthorsScreen> createState() => _ManageAuthorsScreenState();
}

class _ManageAuthorsScreenState extends State<ManageAuthorsScreen> {
  final AuthorService _authorService = AuthorService();
  final SefariaService _sefariaService = SefariaService();
  final CalendarPreferenceService _calendarPreferenceService =
      CalendarPreferenceService();

  List<Author> _authors = [];
  List<dynamic> _calendarItems = []; // Raw JSON items
  final Map<String, bool> _calendarPreferences = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  Future<void> _loadAllData() async {
    setState(() => _isLoading = true);
    await Future.wait([
      _loadAuthors(),
      _loadCalendar(),
    ]);
    setState(() => _isLoading = false);
  }

  Future<void> _loadAuthors() async {
    final authors = await _authorService.getAuthors();
    _authors = authors;
  }

  Future<void> _loadCalendar() async {
    // 1. Load known schedules immediately for UI responsiveness
    _calendarItems = List.from(SefariaService.knownSchedules);
    for (var item in _calendarItems) {
      final title = item['title']['en'];
      final isEnabled = await _calendarPreferenceService.isItemEnabled(title);
      _calendarPreferences[title] = isEnabled;
    }
    setState(() {}); // Show known items

    // 2. Fetch fresh data (background update)
    final calendar = await _sefariaService.getCalendar();
    if (calendar != null && calendar['calendar_items'] != null) {
      if (mounted) {
        setState(() {
          _calendarItems = calendar['calendar_items'];
          // Re-check preferences for any new items or just to be sure
          for (var item in _calendarItems) {
            final title = item['title']['en'];
            // We already loaded prefs for most, but ensure consistency
            if (!_calendarPreferences.containsKey(title)) {
              _calendarPreferenceService.isItemEnabled(title).then((val) {
                if (mounted) setState(() => _calendarPreferences[title] = val);
              });
            }
          }
        });
      }
    }
  }

  Future<void> _toggleCalendarItem(String id, bool enabled) async {
    setState(() {
      _calendarPreferences[id] = enabled;
    });
    await _calendarPreferenceService.setItemEnabled(id, enabled);
  }

  Future<void> _deleteAuthor(String id) async {
    await _authorService.removeAuthor(id);
    _loadAuthors();
    setState(() {}); // Trigger rebuild
  }

  Future<void> _addAuthor(Author author) async {
    await _authorService.addAuthor(author);
    _loadAuthors();
    setState(() {});
  }

  Future<void> _resetDefaults() async {
    await _authorService.resetDefaults();
    _loadAllData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Authors'),
        actions: [
          IconButton(
            icon: const Icon(Icons.restore),
            tooltip: 'Reset to Defaults',
            onPressed: _resetDefaults,
          )
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              slivers: [
                if (_calendarItems.isNotEmpty) ...[
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text(
                        'Daily Schedules (Sefaria)',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final item = _calendarItems[index];
                        final title = item['title']['en'];
                        final isEnabled = _calendarPreferences[title] ?? true;

                        return SwitchListTile(
                          title: Text(title),
                          subtitle: Text(item['displayValue']['en'] ?? ''),
                          secondary: const CircleAvatar(
                            backgroundImage: NetworkImage(
                                'https://www.sefaria.org/static/img/logo.svg'),
                            backgroundColor: Colors.transparent,
                          ),
                          value: isEnabled,
                          onChanged: (val) => _toggleCalendarItem(title, val),
                        );
                      },
                      childCount: _calendarItems.length,
                    ),
                  ),
                  const SliverToBoxAdapter(child: Divider()),
                ],
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text(
                      'My Authors',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final author = _authors[index];
                      // Don't show 'sefaria' legacy author here if we want to hide it
                      if (author.id == 'sefaria') {
                        return const SizedBox.shrink();
                      }

                      return ListTile(
                        leading: CircleAvatar(
                          backgroundImage: author.imageUrl != null
                              ? NetworkImage(author.imageUrl!)
                              : null,
                          child: author.imageUrl == null
                              ? Text(author.name[0])
                              : null,
                        ),
                        title: Text(author.name),
                        subtitle: Text(author.description ?? author.id),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteAuthor(author.id),
                        ),
                      );
                    },
                    childCount: _authors.length,
                  ),
                ),
                // Padding for FAB
                const SliverToBoxAdapter(child: SizedBox(height: 80)),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final Author? newAuthor = await showDialog<Author>(
              context: context, builder: (context) => const AddAuthorDialog());
          if (newAuthor != null) {
            _addAuthor(newAuthor);
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
