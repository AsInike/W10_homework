import 'dart:convert';

import 'package:http/http.dart' as http;
 
import '../../../model/artist/artist.dart';
import '../../../model/comment/comment.dart';
import '../../../model/songs/song.dart';
import '../../dtos/artist_dto.dart';
import '../../dtos/comment_dto.dart';
import '../../dtos/song_dto.dart';
import 'artist_repository.dart';

class ArtistRepositoryFirebase implements ArtistRepository {
  final Uri artistsUri = Uri.https(
    'week-8-practice-265f7-default-rtdb.asia-southeast1.firebasedatabase.app',
    '/artists.json',
  );

  final Uri songsUri = Uri.https(
    'week-8-practice-265f7-default-rtdb.asia-southeast1.firebasedatabase.app',
    '/songs.json',
  );

  List<Artist>? _cachedArtists;
  List<Song>? _cachedSongs;
  final Map<String, List<Comment>> _cachedCommentsByArtist = {};

  @override
  Future<List<Artist>> fetchArtists({bool forceFetch = false}) async {
    if (forceFetch) {
      _cachedArtists = null;
    }
    if (!forceFetch && _cachedArtists != null) {
      return _cachedArtists!;
    }

    final http.Response response = await http.get(artistsUri);

    if (response.statusCode == 200) {
      // 1 - Send the retrieved list of artists
      Map<String, dynamic> artistJson = json.decode(response.body);

      List<Artist> result = [];
      for (final entry in artistJson.entries) {
        result.add(ArtistDto.fromJson(entry.key, entry.value));
      }

      _cachedArtists = result;
      return result;
    } else {
      // 2- Throw expcetion if any issue
      throw Exception('Failed to load artists');
    }
  }

  @override
  Future<Artist?> fetchArtistById(String id) async {
    final cached = _cachedArtists;
    if (cached != null) {
      final index = cached.indexWhere((a) => a.id == id);
      if (index >= 0) {
        return cached[index];
      }
    }

    final Uri artistUri = Uri.https(
      'week-8-practice-265f7-default-rtdb.asia-southeast1.firebasedatabase.app',
      '/artists/$id.json',
    );

    final http.Response response = await http.get(artistUri);

    if (response.statusCode == 200) {
      Map<String, dynamic> artistJson = json.decode(response.body);
      final artist = ArtistDto.fromJson(id, artistJson);

      final cachedArtists = _cachedArtists;
      if (cachedArtists != null) {
        final index = cachedArtists.indexWhere((a) => a.id == id);
        if (index >= 0) {
          cachedArtists[index] = artist;
        }
      }

      return artist;
    } else {
      throw Exception('Failed to load artist');
    }
  }

  @override
  Future<List<Song>> fetchArtistSongs(String artistId,
      {bool forceFetch = false}) async {
    if (forceFetch) {
      _cachedSongs = null;
    }

    if (_cachedSongs == null) {
      final http.Response response = await http.get(songsUri);
      if (response.statusCode != 200) {
        throw Exception('Failed to load songs');
      }

      final Map<String, dynamic> songJson = json.decode(response.body);
      final List<Song> songs = [];
      for (final entry in songJson.entries) {
        songs.add(SongDto.fromJson(entry.key, entry.value));
      }
      _cachedSongs = songs;
    }

    return _cachedSongs!.where((s) => s.artistId == artistId).toList();
  }

  @override
  Future<List<Comment>> fetchArtistComments(String artistId,
      {bool forceFetch = false}) async {
    if (forceFetch) {
      _cachedCommentsByArtist.remove(artistId);
    }

    final cached = _cachedCommentsByArtist[artistId];
    if (!forceFetch && cached != null) {
      return cached;
    }

    final Uri commentsUri = Uri.https(
      'week-8-practice-265f7-default-rtdb.asia-southeast1.firebasedatabase.app',
      '/artist_comments/$artistId.json',
    );

    final http.Response response = await http.get(commentsUri);
    if (response.statusCode != 200) {
      throw Exception('Failed to load comments');
    }

    if (response.body.trim() == 'null') {
      _cachedCommentsByArtist[artistId] = [];
      return [];
    }

    final Map<String, dynamic> jsonMap = json.decode(response.body);
    final List<Comment> comments = [];
    for (final entry in jsonMap.entries) {
      comments.add(CommentDto.fromJson(entry.key, entry.value));
    }

    comments.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    _cachedCommentsByArtist[artistId] = comments;
    return comments;
  }

  @override
  Future<Comment> postArtistComment(String artistId, String message) async {
    final Uri commentsUri = Uri.https(
      'week-8-practice-265f7-default-rtdb.asia-southeast1.firebasedatabase.app',
      '/artist_comments/$artistId.json',
    );

    final Comment comment = Comment(
      id: '',
      artistId: artistId,
      message: message,
      createdAt: DateTime.now(),
    );

    final http.Response response = await http.post(
      commentsUri,
      headers: {'Content-Type': 'application/json'},
      body: json.encode(CommentDto.toJson(comment)),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to post comment');
    }

    final Map<String, dynamic> resp = json.decode(response.body);
    final String id = resp['name'];
    final Comment saved = Comment(
      id: id,
      artistId: comment.artistId,
      message: comment.message,
      createdAt: comment.createdAt,
    );

    final cached = _cachedCommentsByArtist[artistId];
    if (cached != null) {
      _cachedCommentsByArtist[artistId] = [saved, ...cached];
    }

    return saved;
  }
}
