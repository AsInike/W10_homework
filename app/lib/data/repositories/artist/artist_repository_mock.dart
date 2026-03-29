import '../../../model/artist/artist.dart';
import '../../../model/comment/comment.dart';
import '../../../model/songs/song.dart';
import 'artist_repository.dart';

class ArtistRepositoryMock implements ArtistRepository {
  final List<Artist> _artists = [];
  final List<Song> _songs = [];

  final Map<String, List<Comment>> _commentsByArtist = {};

  List<Artist>? _cachedArtists;

  @override
  Future<List<Artist>> fetchArtists({bool forceFetch = false}) async {
    if (forceFetch) {
      _cachedArtists = null;
    }
    if (!forceFetch && _cachedArtists != null) {
      return _cachedArtists!;
    }

    return Future.delayed(Duration(seconds: 1), () {
      _cachedArtists = List.of(_artists);
      return _cachedArtists!;
    });
  }

  @override
  Future<Artist?> fetchArtistById(String id) async {
    return Future.delayed(Duration(seconds: 4), () {
      final artists = _cachedArtists ?? _artists;
      return artists.firstWhere(
        (artist) => artist.id == id,
        orElse: () => throw Exception("No artist with id $id in the database"),
      );
    });
  }

  @override
  Future<List<Song>> fetchArtistSongs(String artistId,
      {bool forceFetch = false}) async {
    return Future.value(_songs.where((s) => s.artistId == artistId).toList());
  }

  @override
  Future<List<Comment>> fetchArtistComments(String artistId,
      {bool forceFetch = false}) async {
    return Future.value(List.of(_commentsByArtist[artistId] ?? const []));
  }

  @override
  Future<Comment> postArtistComment(String artistId, String message) async {
    final comment = Comment(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      artistId: artistId,
      message: message,
      createdAt: DateTime.now(),
    );

    final list = _commentsByArtist[artistId] ?? [];
    _commentsByArtist[artistId] = [comment, ...list];
    return Future.value(comment);
  }
}
