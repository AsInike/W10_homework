import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/repositories/artist/artist_repository.dart';
import '../../../model/artist/artist.dart';
import '../../theme/theme.dart';
import '../../utils/async_value.dart';
import '../library/view_model/library_item_data.dart';
import '../library/widgets/library_item_tile.dart';
import 'view_model/artist_details_view_model.dart';
import 'widgets/comment_tile.dart';

class ArtistDetailsScreen extends StatelessWidget {
  const ArtistDetailsScreen({super.key, required this.artist});

  final Artist artist;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ArtistDetailsViewModel(
        artistRepository: context.read<ArtistRepository>(),
        artistId: artist.id,
      ),
      child: _ArtistDetailsContent(artist: artist),
    );
  }
}

class _ArtistDetailsContent extends StatefulWidget {
  const _ArtistDetailsContent({required this.artist});

  final Artist artist;

  @override
  State<_ArtistDetailsContent> createState() => _ArtistDetailsContentState();
}

class _ArtistDetailsContentState extends State<_ArtistDetailsContent> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mv = context.watch<ArtistDetailsViewModel>();

    Widget body;
    if (mv.songsValue.state == AsyncValueState.loading ||
        mv.commentsValue.state == AsyncValueState.loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (mv.songsValue.state == AsyncValueState.error ||
        mv.commentsValue.state == AsyncValueState.error) {
      body = Center(
        child: Text(
          'error = ${mv.songsValue.error ?? mv.commentsValue.error}',
          style: const TextStyle(color: Colors.red),
        ),
      );
    } else {
      final songs = mv.songsValue.data ?? [];
      final comments = mv.commentsValue.data ?? [];

      body = RefreshIndicator(
        onRefresh: mv.refresh,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 140),
          children: [
            const SizedBox(height: 16),
            Text(widget.artist.name, style: AppTextStyles.heading),
            const SizedBox(height: 8),
            Text('Genre: ${widget.artist.genre}'),
            const SizedBox(height: 30),

            const Text('Songs', style: TextStyle(fontSize: 18)),
            const SizedBox(height: 10),
            if (songs.isEmpty)
              const Text('No songs for this artist.'),
            ...songs.map(
              (s) => LibraryItemTile(
                data: LibraryItemData(song: s, artist: widget.artist),
                isPlaying: false,
                onTap: () {},
                onLike: () {},
                isLiking: false,
              ),
            ),

            const SizedBox(height: 30),
            const Text('Comments', style: TextStyle(fontSize: 18)),
            const SizedBox(height: 10),
            if (comments.isEmpty)
              const Text('No comments yet. Be the first!'),
            ...comments.map((c) => CommentTile(comment: c)),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Artist')),
      body: body,
      bottomSheet: Container(
        padding: const EdgeInsets.all(12),
        color: Theme.of(context).scaffoldBackgroundColor,
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                decoration: const InputDecoration(
                  hintText: 'Write a comment...',
                ),
              ),
            ),
            const SizedBox(width: 10),
            ElevatedButton(
              onPressed: mv.isPosting
                  ? null
                  : () async {
                      final text = _controller.text;
                      if (text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Comment cannot be empty')),
                        );
                        return;
                      }

                      await mv.addComment(text);
                      _controller.clear();
                    },
              child: mv.isPosting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Post'),
            ),
          ],
        ),
      ),
    );
  }
}
