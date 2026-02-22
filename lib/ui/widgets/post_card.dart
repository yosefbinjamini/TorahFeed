import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/post.dart';
import '../../services/feed_manager.dart';
import 'youtube_post_player.dart';

class PostCard extends ConsumerWidget {
  final Post post;

  const PostCard({super.key, required this.post});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = Localizations.localeOf(context);
    final isHebrew = locale.languageCode == 'he';
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Opacity(
      opacity: post.isRead ? 0.6 : 1.0,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(isDark ? 50 : 20),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Container(
            decoration: BoxDecoration(
              color: theme.cardColor.withAlpha(isDark ? 200 : 255),
              border: Border.all(
                color: theme.dividerColor.withAlpha(30),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(context, ref, isHebrew),
                if (post.mediaUrl != null &&
                    (post.type == PostType.image ||
                        post.type == PostType.video))
                  post.type == PostType.video
                      ? YoutubePostPlayer(videoUrl: post.mediaUrl!)
                      : AspectRatio(
                          aspectRatio: 16 / 9,
                          child: Image.network(
                            post.mediaUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (c, o, s) =>
                                const Center(child: Icon(Icons.broken_image)),
                          ),
                        ),
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Text(
                        isHebrew && post.hebrewContent != null
                            ? (post.hebrewTitle ?? post.title)
                            : post.title,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onSurface,
                          fontFamily: isHebrew ? 'David' : null,
                        ),
                        textDirection:
                            isHebrew ? TextDirection.rtl : TextDirection.ltr,
                      ),
                      const SizedBox(height: 12),

                      if (post.hebrewContent != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12.0),
                          child: Directionality(
                            textDirection: TextDirection.rtl,
                            child: Text(
                              post.hebrewContent!,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: theme.colorScheme.onSurface
                                    .withAlpha(post.isRead ? 150 : 220),
                                fontFamily: 'David',
                                fontSize: 18,
                                height: 1.4,
                              ),
                              textAlign: TextAlign.right,
                            ),
                          ),
                        ),

                      if (!isHebrew &&
                          post.content != null &&
                          post.content!.trim().isNotEmpty &&
                          post.content != post.hebrewContent)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Divider(
                                height: 32,
                                thickness: 0.5,
                                color: theme.dividerColor.withAlpha(50)),
                            Text(
                              post.content!,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurface
                                    .withAlpha(post.isRead ? 100 : 180),
                                fontStyle: FontStyle.italic,
                                fontSize: 15,
                              ),
                              maxLines: 15,
                              overflow: TextOverflow.ellipsis,
                              textDirection: TextDirection.ltr,
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                _buildFooter(context, ref),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, WidgetRef ref, bool isHebrew) {
    final theme = Theme.of(context);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: CircleAvatar(
        radius: 24,
        backgroundImage: post.author.imageUrl != null
            ? NetworkImage(post.author.imageUrl!)
            : null,
        backgroundColor: theme.colorScheme.primaryContainer,
        child: post.author.imageUrl == null
            ? Text(post.author.name[0],
                style: TextStyle(color: theme.colorScheme.onPrimaryContainer))
            : null,
      ),
      title: Text(
        post.author.name,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
      subtitle: Text(
        "${post.date.day}/${post.date.month}/${post.date.year}",
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      trailing: IconButton(
        icon: Icon(
          post.isRead ? Icons.check_circle : Icons.check_circle_outline,
          color: post.isRead
              ? Colors.green
              : theme.colorScheme.onSurfaceVariant.withAlpha(100),
        ),
        onPressed: () {
          ref.read(feedProvider.notifier).toggleReadStatus(post.id);
        },
        tooltip: post.isRead ? 'Mark as unread' : 'Mark as read',
      ),
    );
  }

  Widget _buildFooter(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: OverflowBar(
        alignment: MainAxisAlignment.end,
        children: [
          if (post.externalLink != null)
            TextButton.icon(
              icon: const Icon(Icons.open_in_new, size: 18),
              label: const Text("Open Source"),
              onPressed: () async {
                final uri = Uri.parse(post.externalLink!);
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri);
                }
              },
            ),
        ],
      ),
    );
  }
}
