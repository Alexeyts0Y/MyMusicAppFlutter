import 'package:demo/core/utils/metadata_utils.dart';
import 'package:demo/features/player/application/player_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sliding_up_panel/sliding_up_panel.dart';

class FullPlayerScreen extends StatefulWidget {

    FullPlayerScreen({super.key});

    @override
    State<StatefulWidget> createState() => _FullPlayerScreenState();

}

class _FullPlayerScreenState extends State<FullPlayerScreen> {

    @override
    Widget build(BuildContext context) {
        final playerProvider = context.watch<PlayerProvider>();

        return Scaffold(
            body: SlidingUpPanel(
                panel: _buildMainContent(context, playerProvider),
            )
        );
    }

    Widget _buildMainContent(BuildContext context, PlayerProvider provider) {

        final currentSong = provider.currentSong;
        final hasCoverArt = currentSong!.coverArt?.isNotEmpty ?? false;

        return Scaffold(
            body: Center(
                child: Column(
                    children: [
                        SizedBox(
                            height: 240,
                            width: 240,
                            child: hasCoverArt ? ClipRect(
                                child: Image.memory(
                                    provider.currentCoverArt!, 
                                    errorBuilder: (_, __, ___) => MetadataUtils.buildDefaultImage()),
                            ) : MetadataUtils.buildDefaultImage()
                        ),
                        SizedBox(height: 15),
                        _buildMarqueeText(currentSong.title),
                        Text(
                            currentSong.artist,
                            style: Theme.of(context).textTheme.bodyMedium,
                            maxLines: 1,
                        ),
                        
                    ],
                ),
            ),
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
                    style: Theme.of(context).textTheme.bodyLarge,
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

}