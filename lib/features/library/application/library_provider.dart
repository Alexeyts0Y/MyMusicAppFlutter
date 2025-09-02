import 'dart:io';

import 'package:demo/features/library/domain/song.dart';
import 'package:demo/shared/services/song_service.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

class LibraryProvider extends ChangeNotifier {

    SongService _songService;

    bool _isLoading = false;

    List<Song> get songs => _songService.songs;
    bool get isLoading => _isLoading;

    LibraryProvider(this._songService) {
        _songService.addListener(() {
            notifyListeners();
        });
    }

    Future<void> addSongsFromFiles(List<File> songs) async {
        _isLoading = true;
        notifyListeners();

        try {
            for (File songFile in songs) {
                await _songService.addSong(songFile);
            }
        } catch(e) {
            print("Failed to upload song: $e");
            rethrow;
        } finally {
            _isLoading = false;
            notifyListeners();
        }
    }

    Future<void> pickAndAddSongs() async {
        final result = await FilePicker.platform.pickFiles(
            allowMultiple: true,
            lockParentWindow: true,
            allowedExtensions: ["mp3", "wav", "ogg", "m4a"],
            type: FileType.custom
        );

        if (result != null) {
            final files = result.paths.map((path) => File(path!)).toList();
            await addSongsFromFiles(files);
        }
        final songs = _songService.songs;
        print(songs[0]);
    }

    Future<void> deleteSong(String id) async {
        await _songService.deleteSong(id);
        print(_songService.songs);
        notifyListeners();
    }
}