import 'package:demo/data/repositories/song_datasource.dart';
import 'package:demo/data/repositories/song_repository.dart';
import 'package:demo/features/library/application/library_provider.dart';
import 'package:demo/features/library/domain/song.dart';
import 'package:demo/features/library/presentation/screens/library_screen.dart';
import 'package:demo/features/player/application/player_provider.dart';
import 'package:demo/features/player/presentation/widgets/mini_player.dart';
import 'package:demo/shared/services/song_service.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

void main() async {
    WidgetsFlutterBinding.ensureInitialized();
    await Hive.initFlutter();
    Hive.registerAdapter(SongAdapter());

    final songsBox = await Hive.openBox<Song>("songs");

    final datasource = SongDatasource(songsBox);
    final songRepository = SongRepositoryImpl(datasource);
    final songService = SongService(songRepository);

    runApp(
        MultiProvider(
            providers: [
                ChangeNotifierProvider(create: (_) { 
                    final provider = PlayerProvider(songService);
                    return provider;
                }
                ),
                ChangeNotifierProvider(create: (_) {
                    final provider = LibraryProvider(songService);
                    return provider;
                })
            ],
            child: MyMusicApp()
        )
    );
}

class MyMusicApp extends StatefulWidget {
    @override
    State<StatefulWidget> createState() => _MyMusicAppState();
}

class _MyMusicAppState extends State<MyMusicApp> {

    bool _isPlayerInitialized = false;

    @override
    void initState() {
        //////////////
        print("intitializing Player...");

        _initializePlayer();
        super.initState();

        //////////////
        print("Player initialized");
    }

    @override
    Widget build(BuildContext context) {
        if (!_isPlayerInitialized) {
            return MaterialApp(
                home: Scaffold(
                    body: Center(
                        child: CircularProgressIndicator(),
                    ),
                ),
            );
        }
        return MaterialApp(
            title: 'Flutter Demo',
            theme: ThemeData(
                colorScheme: ColorScheme.fromSeed(seedColor: Colors.red),
                useMaterial3: true,
            ),
            //   home: const MyHomePage(title: 'My Music App'),
            home: Scaffold(
                body: Stack(
                    children: [
                        LibraryScreen(),
                        const MiniPlayer()
                    ],
                ),
            ) 
        );
    }

    Future<void> _initializePlayer() async {
        final playerProvider = Provider.of<PlayerProvider>(context, listen: false);
        await playerProvider.initialize();
        setState(() {
            _isPlayerInitialized = true;
        });
    }
}