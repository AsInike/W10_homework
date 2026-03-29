import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../model/songs/song.dart';
import '../../dtos/song_dto.dart';
import 'song_repository.dart';

class SongRepositoryFirebase extends SongRepository {
  final Uri songsUri = Uri.https(
    'week-8-practice-265f7-default-rtdb.asia-southeast1.firebasedatabase.app',
    '/songs.json',
  );

  List<Song>? _cachedSongs;

  @override
  Future<List<Song>> fetchSongs({bool forceFetch = false}) async {
    if (forceFetch) {
      _cachedSongs = null;
    }
    if (!forceFetch && _cachedSongs != null) {
      return _cachedSongs!;
    }

    final http.Response response = await http.get(songsUri);

    if (response.statusCode == 200) {
      // 1 - Send the retrieved list of songs
      Map<String, dynamic> songJson = json.decode(response.body);

      List<Song> result = [];
      for (final entry in songJson.entries) {
        result.add(SongDto.fromJson(entry.key, entry.value));
      }

      _cachedSongs = result;
      return result;
    } else {
      // 2- Throw expcetion if any issue
      throw Exception('Failed to load posts');
    }
  }

  @override
  Future<Song?> fetchSongById(String id) async {
    final cached = _cachedSongs;
    if (cached != null) {
      final index = cached.indexWhere((s) => s.id == id);
      if (index >= 0) {
        return cached[index];
      }
    }

    final Uri songUri = Uri.https(
      'week-8-practice-265f7-default-rtdb.asia-southeast1.firebasedatabase.app',
      '/songs/$id.json',
    );

    final http.Response response = await http.get(songUri);

    if (response.statusCode == 200) {
      Map<String, dynamic> songJson = json.decode(response.body);
      final song = SongDto.fromJson(id, songJson);

      // keep cache in sync
      final cachedSongs = _cachedSongs;
      if (cachedSongs != null) {
        final index = cachedSongs.indexWhere((s) => s.id == id);
        if (index >= 0) {
          cachedSongs[index] = song;
        }
      }

      return song;
    } else {
      throw Exception('Failed to load song');
    }
  }

  @override
  Future<Song?> likeSong(String songId) async {
    final Uri likesUri = Uri.https(
      'week-8-practice-265f7-default-rtdb.asia-southeast1.firebasedatabase.app',
      '/songs/$songId/likes.json',
    );

    try {
      // 1- Fetch current likes value
      final http.Response getResponse = await http.get(likesUri);
      
      if (getResponse.statusCode == 200) {
        final body = getResponse.body.trim();
        final int currentLikes = (body == 'null' || body.isEmpty) ? 0 : int.parse(body);
        
        // 2- Increment likes
        int newLikes = currentLikes + 1;
        
        // 3- Send PUT request to update the likes in Firebase (primitive JSON number)
        final http.Response putResponse = await http.put(
          likesUri,
          headers: {'Content-Type': 'application/json'},
          body: json.encode(newLikes),
        );
        
        if (putResponse.statusCode == 200) {
          // 4- Fetch and return the updated song
          return fetchSongById(songId);
        } else {
          throw Exception('Failed to update likes: ${putResponse.statusCode} - ${putResponse.body}');
        }
      } else {
        throw Exception('Failed to fetch current likes: ${getResponse.statusCode}');
      }
    } catch (e) {
      throw Exception('Error liking song: $e');
    }
  }
}
