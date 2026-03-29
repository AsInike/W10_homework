import '../../../model/songs/song.dart';

abstract class SongRepository {
  Future<List<Song>> fetchSongs({bool forceFetch = false});
  
  Future<Song?> fetchSongById(String id);
  
  /// Increment the likes for a song
  /// Returns the updated Song with new likes count
  Future<Song?> likeSong(String songId);
}
