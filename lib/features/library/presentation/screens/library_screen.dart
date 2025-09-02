import 'package:demo/features/library/application/library_provider.dart';
import 'package:demo/features/library/presentation/widgets/song_item.dart';
import 'package:demo/features/player/application/player_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class LibraryScreen extends StatefulWidget {

    const LibraryScreen({super.key});
    
      @override
      State<StatefulWidget> createState() => LibraryScreenState();
}

class LibraryScreenState extends State<LibraryScreen>{

    @override
    Widget build(BuildContext context) {
        
        final libraryProvider = context.watch<LibraryProvider>();
        final playerProvider = context.watch<PlayerProvider>();
        
        return Scaffold(
            appBar: AppBar(
                title: Text("Библиотека"),
                centerTitle: true,
                scrolledUnderElevation: 0,
                backgroundColor: Colors.white,
            ),
            body: Center(
                child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: 600),
                    child: _buildContent(libraryProvider, playerProvider),
                ),
            ),
        );
    }

    Widget _buildContent(LibraryProvider libraryProvider, PlayerProvider playerProvider) {
        if (libraryProvider.isLoading) {
            return const CircularProgressIndicator();
        }

        if (libraryProvider.songs.isEmpty) {
            return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                    const Text("Нет добавленных треков"),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                        onPressed: () => libraryProvider.pickAndAddSongs(),
                        icon: Icon(Icons.add),
                        label: Text("Добавить трек"),
                    )
                ],
            );
        }

        return Column(
            children: [
                Expanded(
                    child: ListView.builder(
                        itemCount: libraryProvider.songs.length + 1,
                        itemBuilder: (context, index) {
                            if (index == libraryProvider.songs.length) {
                                return Padding(
                                    padding: const EdgeInsets.all(16.0),
                                    child: ElevatedButton.icon(
                                        onPressed: () => libraryProvider.pickAndAddSongs(),
                                        icon: const Icon(Icons.add),
                                        label: const Text("Добавить трек"),
                                    )
                                );
                            }
                            final song = libraryProvider.songs[index];
                            print("============= Song Item ===============");
                            print("Song from songItem: $song");
                            print("Index of songItem: $index");
                            print("Is playing: ${playerProvider.isPlaying}");
                            print("Current index: ${playerProvider.player.currentIndex}");
                            print("========== End of Song Item ===========");
                            return SongItem(
                                song: song, 
                                onTap: () async {
                                    print("Tapped on songItem");
                                    await playerProvider.playSong(song);
                                    print("started song");
                                }, 
                                onDelete: (id) => libraryProvider.deleteSong(id)
                            );
                        },
                    ),
                ),
            ],
        );
    }
}