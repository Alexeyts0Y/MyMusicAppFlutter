import 'dart:io';

import 'package:demo/core/utils/file_utils.dart';
import 'package:demo/core/utils/metadata_utils.dart';
import 'package:demo/data/repositories/song_datasource.dart';
import 'package:demo/features/library/domain/song.dart';
import 'package:uuid/uuid.dart';
import 'package:path_provider/path_provider.dart';

abstract class SongRepository {
    Future<List<Song>> getSongs();
    Future<void> addSong(File file);

    Future<void> deleteSong(String id);
}

class SongRepositoryImpl implements SongRepository {

    final SongDatasource _datasource;

    SongRepositoryImpl(this._datasource);
    
    @override
    Future<void> addSong(File originalFile) async {
        if (await FileUtils.isAudioFile(originalFile)) {
            final id = Uuid().v4();
            final fileName = "${id}_${originalFile.uri.pathSegments.last}";
            final localFile = await _copyFileToAppDocuments(originalFile, id);
            final song = await MetadataUtils.createSongFromFile(localFile, id, fileName);
            await _datasource.addSong(song);
        } else {
            throw Exception("file is not an audio foramt");
        }
    }

    @override
    Future<List<Song>> getSongs() => _datasource.getAll();

    @override
    Future<void> deleteSong(String id) async{
        try {
            final songs = await _datasource.getAll();
            final songToDelete = songs.firstWhere((song) => song.id == id, orElse: () => throw Exception('Song not found'));
            await _deleteSongFile(songToDelete.filePath);
            await _datasource.deleteSong(id);
        } catch (e) {
            print("Failed to delete song: $e");
        }
    }

    Future<File> _copyFileToAppDocuments(File originalFile, String id) async {
        final appDocDir = await getApplicationDocumentsDirectory();
        final fileName = "${id}_${originalFile.uri.pathSegments.last}";
        final newPath = '${appDocDir.path}/songs/$fileName';

        await Directory('${appDocDir.path}/songs').create(recursive: true);
        final copiedFile =  await originalFile.copy(newPath);
        if (await copiedFile.exists()) {
            print('File successfully copied to: $newPath');
            print('File size: ${await copiedFile.length()} bytes');
            print('File path: ${copiedFile.path}');
        } else {
            print('ERROR: File copy failed');
        }
        await _printDirectoryContents('${appDocDir.path}/songs');
        return copiedFile;
    }

    Future<void> _deleteSongFile(String filePath) async {
        try {
            final file = File(filePath);
            if (await file.exists()) {
                await file.delete();
                print('File deleted: $filePath');
            } else {
                print('File not found, skipping deletion: $filePath');
            }
        } catch (e) {
            print('Error deleting file $filePath: $e');
            throw Exception('Could not delete audio file: $e');
        }
    }

    Future<void> _printDirectoryContents(String path) async {
    try {
        final directory = Directory(path);
        if (await directory.exists()) {
            print('=== CONTENTS OF DIRECTORY: $path ===');
            final contents = await directory.list().toList();
            
            if (contents.isEmpty) {
                print('Directory is empty');
                return;
            }
            
            for (var entity in contents) {
                if (entity is File) {
                    final size = await entity.length();
                    print('FILE: ${entity.path} (${size} bytes)');
                } else if (entity is Directory) {
                    print('DIRECTORY: ${entity.path}');
                }
            }
            print('=== END OF DIRECTORY CONTENTS ===');
        } else {
            print('Directory does not exist: $path');
        }
    } catch (e) {
        print('Error reading directory contents: $e');
    }
}
}