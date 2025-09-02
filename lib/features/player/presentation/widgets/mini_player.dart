import 'package:demo/core/utils/metadata_utils.dart';
import 'package:demo/features/player/application/player_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class MiniPlayer extends StatefulWidget {
    
    const MiniPlayer({super.key});

    @override
    State<StatefulWidget> createState() => _MiniPlayerState();
}

class _MiniPlayerState extends State<MiniPlayer> {

    @override
    Widget build(BuildContext context) {
        final playerProvider = context.watch<PlayerProvider>();

        if (!playerProvider.isMiniPlayerVisible || playerProvider.currentSong == null || playerProvider.songs == null) {
            return const SizedBox.shrink();
        }

        return Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _buildMiniPlayer(context, playerProvider)
        );
    }

    Widget _buildMiniPlayer(BuildContext context, PlayerProvider playerProvider) {
        
        final currentSong = playerProvider.currentSong;
        final hasCoverArt = currentSong!.coverArt?.isNotEmpty ?? false;

        return Column(
            mainAxisSize: MainAxisSize.min,
            children:[ 
                _buildProgressBar(playerProvider),
                Container(
                    height: 60,
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                        children: [
                            SizedBox (
                                width: 40,
                                height: 40,
                                child: hasCoverArt ? ClipRect(
                                    child: Image.memory(
                                        currentSong.coverArt!, 
                                        errorBuilder: (_, __, ___) => MetadataUtils.buildDefaultImage())
                                ) : MetadataUtils.buildDefaultImage(),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                                child: Column(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                        Text(
                                            currentSong.title,
                                            style: Theme.of(context).textTheme.bodyMedium,
                                            overflow: TextOverflow.ellipsis,
                                            maxLines: 1,
                                        ),
                                        Text(
                                            currentSong.artist,
                                            style: Theme.of(context).textTheme.bodySmall,
                                            overflow: TextOverflow.ellipsis,
                                            maxLines: 1,
                                        )
                                    ],
                                )
                            ),
                            Row(
                                children: [
                                    IconButton(
                                        onPressed: playerProvider.previousSong, 
                                        icon: Icon(Icons.skip_previous),
                                        iconSize: 20,
                                    ),
                                    IconButton(
                                        onPressed: () => playerProvider.togglePlayPause(),
                                        icon: Icon(playerProvider.isPlaying ? Icons.pause : Icons.play_arrow),
                                        iconSize: 20,
                                    ),
                                    IconButton(
                                        onPressed: playerProvider.nextSong,
                                        icon: Icon(Icons.skip_next)
                                    )
                                ],
                            )
                        ],
                    ),
                ),
            ]
        );
    }

    Widget _buildProgressBar(PlayerProvider playerProvider) {
        return StreamBuilder<Duration>(
            stream: playerProvider.player.positionStream,
            builder: (context, snapshot) {
                final position = snapshot.data ?? Duration.zero;
                final duration = playerProvider.player.duration ?? Duration.zero;

                double progress = 0.0;
                if (duration.inMilliseconds > 0) {
                    progress = position.inMilliseconds / duration.inMilliseconds;
                }
                return LinearProgressIndicator(
                    value: progress,
                    backgroundColor: Colors.grey[300],
                    valueColor: AlwaysStoppedAnimation<Color>(
                        Theme.of(context).primaryColor
                    ),
                    minHeight: 2,
                );
            },
        );
    }
}