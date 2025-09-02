import 'dart:io';

class FileUtils {

    static Future<bool> isAudioFile(File file) async {
        final extension = file.path.split(".").last.toLowerCase();
        return ["mp3", "wav", "ogg", "m4a"].contains(extension);
    }
}