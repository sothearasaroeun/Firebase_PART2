import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../model/songs/song.dart';
import '../../dtos/song_dto.dart';
import 'song_repository.dart';

class SongRepositoryFirebase extends SongRepository {
  final Uri songsUri = Uri.https(
    'week8-practice-16a27-default-rtdb.asia-southeast1.firebasedatabase.app',
    '/songs.json',
  );

  List<Song>? _cachedSongs;

  @override
  Future<List<Song>> fetchSongs({bool forceFetch = false}) async {
    if (!forceFetch && _cachedSongs != null) {
      return _cachedSongs!;
    }

    final http.Response response = await http.get(songsUri);

    if (response.statusCode == 200) {
      // 1 - Send the retrieved list of songs
      Map<String, dynamic> songJson = json.decode(response.body);

      List<Song> result = [];
      for (final entry in songJson.entries) {
        final Map<String, dynamic> songMap = Map<String, dynamic>.from(
          entry.value,
        );

        result.add(SongDto.fromJson(entry.key, songMap));
      }
      _cachedSongs = result;
      return result;
    } else {
      // 2- Throw expcetion if any issue
      throw Exception('Failed to load songs');
    }
  }

  @override
  Future<Song?> fetchSongById(String id) async {}

  @override
  Future<void> likeSong(String songId, int currentLikes) async {
    final int updatedLikes = currentLikes + 1;

    final Uri songUri = Uri.https(
      'week8-practice-16a27-default-rtdb.asia-southeast1.firebasedatabase.app',
      '/songs/$songId.json',
    );

    final http.Response response = await http.patch(
      songUri,
      body: json.encode({'likes': updatedLikes}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update likes');
    }
    _cachedSongs = null;
  }

}
