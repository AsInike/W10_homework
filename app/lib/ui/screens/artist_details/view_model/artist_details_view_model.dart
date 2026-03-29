import 'package:flutter/material.dart';

import '../../../../data/repositories/artist/artist_repository.dart';
import '../../../../model/comment/comment.dart';
import '../../../../model/songs/song.dart';
import '../../../utils/async_value.dart';

class ArtistDetailsViewModel extends ChangeNotifier {
  final ArtistRepository artistRepository;
  final String artistId;

  AsyncValue<List<Song>> songsValue = AsyncValue.loading();
  AsyncValue<List<Comment>> commentsValue = AsyncValue.loading();

  bool isPosting = false;

  ArtistDetailsViewModel({
    required this.artistRepository,
    required this.artistId,
  }) {
    fetchData();
  }

  Future<void> fetchData({bool forceFetch = false}) async {
    songsValue = AsyncValue.loading();
    commentsValue = AsyncValue.loading();
    notifyListeners();

    try {
      final results = await Future.wait([
        artistRepository.fetchArtistSongs(artistId, forceFetch: forceFetch),
        artistRepository.fetchArtistComments(artistId, forceFetch: forceFetch),
      ]);

      songsValue = AsyncValue.success(results[0] as List<Song>);
      commentsValue = AsyncValue.success(results[1] as List<Comment>);
    } catch (e) {
      // keep both in error to simplify UI
      songsValue = AsyncValue.error(e);
      commentsValue = AsyncValue.error(e);
    }

    notifyListeners();
  }

  Future<void> refresh() => fetchData(forceFetch: true);

  Future<void> addComment(String message) async {
    final trimmed = message.trim();
    if (trimmed.isEmpty) {
      return;
    }

    isPosting = true;
    notifyListeners();

    try {
      final Comment created =
          await artistRepository.postArtistComment(artistId, trimmed);

      final current = commentsValue.data ?? [];
      commentsValue = AsyncValue.success([created, ...current]);
    } catch (e) {
      commentsValue = AsyncValue.error(e);
    } finally {
      isPosting = false;
      notifyListeners();
    }
  }
}
