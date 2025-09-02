import 'dart:io';
import 'dart:typed_data';

import 'package:demo/features/library/domain/song.dart';
import 'package:flutter/material.dart';
import 'package:flutter_media_metadata/flutter_media_metadata.dart';

class MetadataUtils {

    static Future<Uint8List?> getMusicCover(String filePath) async {
        try {
            final Metadata metadata = await MetadataRetriever.fromFile(File(filePath));
            return metadata.albumArt;
        } catch(e) {
            return null;
        }
    }

    static Future<Song> createSongFromFile(File file, String id, String fileName) async {
        final metadata = await MetadataRetriever.fromFile(file);
        final cover = await getMusicCover(file.path);
        final artist = metadata.trackArtistNames;

        return Song(
            id: id,
            title: metadata.trackName ?? file.path.split("/").last,
            artist: artist != null && artist.isNotEmpty ? artist.join(", ") : "Unknown",
            filePath: fileName,
            duration: metadata.trackDuration!,
            coverArt: cover
        );
    }

    static Widget buildDefaultImage() {
        return Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(8)
            ),
            child: Icon(
                Icons.music_note,
                size: 30,
                color: Colors.grey[600],
            ),
        );
    }
}