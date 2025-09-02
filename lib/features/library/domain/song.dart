import 'dart:typed_data';

import 'package:hive/hive.dart';

part 'song.g.dart';

@HiveType(typeId: 0)
class Song {

    @HiveField(0)
    final String id;

    @HiveField(1)
    final String title;

    @HiveField(2)
    final String artist;

    @HiveField(3)
    final String filePath;

    @HiveField(4)
    final int duration;

    @HiveField(5)
    final Uint8List? coverArt;

    @override
    String toString() {
        return "$id, $title, $artist, $filePath, $duration";
    }

    Song ({
        required this.id,
        required this.title,
        required this.artist,
        required this.filePath,
        required this.duration,
        this.coverArt
    });
}