import 'package:demo/features/library/domain/song.dart';
import 'package:flutter/material.dart';
import 'package:demo/core/utils/metadata_utils.dart';

class SongItem extends StatelessWidget {

    final Song song;
    final VoidCallback onTap;
    final ValueChanged<String> onDelete;

    SongItem({
        super.key,
        required this.song,
        required this.onTap,
        required this.onDelete
    });

    @override
    Widget build(BuildContext context) {
        final duration = song.duration;
        return ListTile(
            tileColor: const Color.fromARGB(255, 243, 137, 130),
            leading: _buildCoverImage(),
            title: _buildMarqueeText(song.title),
            subtitle: Text(song.artist),
            onTap: onTap,
            trailing: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 120),
                child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                        _formatDuration(duration),
                        PopupMenuButton<int>(
                            icon: Icon(Icons.more_vert),
                            itemBuilder: (context) => [
                                const PopupMenuItem(
                                    value: 1,
                                    child: Text("Удалить из библиотеки")
                                )
                            ],
                            onSelected: (value) {
                                if(value == 1) onDelete(song.id);
                            }
                        ),
                    ],
                ),
            )
        );
    }

    Widget _buildCoverImage() {
        final hasCoverArt = song.coverArt?.isNotEmpty ?? false;

        return Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8)
            ),
            child: hasCoverArt ? 
                ClipRect(
                    child: Image.memory(
                        song.coverArt!, 
                        errorBuilder: (_, __, ___) => MetadataUtils.buildDefaultImage())
                ) : MetadataUtils.buildDefaultImage(),
        );
    }

    Widget _buildMarqueeText(String text) {
        return SizedBox(
            height: 24, // Фиксированная высота для одной строки
            child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(), // Для плавного скролла
            child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                Text(
                    text,
                    style: const TextStyle(
                    fontSize: 16, // Размер шрифта как в ListTile.title
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.visible,
                ),
                // Добавляем пробел между повторяющимся текстом
                if (text.length > 20) const SizedBox(width: 40),
                if (text.length > 20) Text(text), // Повторяем текст для эффекта бесконечности
                ],
            ),
            ),
        );
    }

    Widget _formatDuration(int milliseconds) {
        int seconds = (milliseconds / 1000).truncate();
        int minutes = (seconds / 60).truncate();
        seconds = seconds % 60;

        String minutesStr = (minutes).toString().padLeft(2, '0');
        String secondsStr = seconds.toString().padLeft(2, '0');

        return Text(
            "$minutesStr:$secondsStr",
            overflow: TextOverflow.ellipsis,
            maxLines: 1
        );
    }
}
