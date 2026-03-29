// song_repository_mock.dart

import '../../../model/songs/song.dart';
import 'song_repository.dart';

class SongRepositoryMock implements SongRepository {
  final List<Song> _songs = [  ];

  List<Song>? _cachedSongs;

  @override
  Future<List<Song>> fetchSongs({bool forceFetch = false}) async {
    if (forceFetch) {
      _cachedSongs = null;
    }
    if (!forceFetch && _cachedSongs != null) {
      return _cachedSongs!;
    }

    return Future.delayed(Duration(seconds: 1), () {
      _cachedSongs = List.of(_songs);
      return _cachedSongs!;
    });
  }

  @override
  Future<Song?> fetchSongById(String id) async {
    return Future.delayed(Duration(seconds: 4), () {
      final songs = _cachedSongs ?? _songs;
      return songs.firstWhere(
        (song) => song.id == id,
        orElse: () => throw Exception("No song with id $id in the database"),
      );
    });
  }

  @override
  Future<Song?> likeSong(String songId) async {
    final songs = _cachedSongs ?? _songs;
    final index = songs.indexWhere((s) => s.id == songId);
    if (index < 0) {
      throw Exception("No song with id $songId in the database");
    }

    final current = songs[index];
    final updated = Song(
      id: current.id,
      title: current.title,
      artistId: current.artistId,
      duration: current.duration,
      imageUrl: current.imageUrl,
      likes: current.likes + 1,
    );

    songs[index] = updated;
    _cachedSongs = songs;
    return Future.value(updated);
  }
}
