import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../constants/categories.dart';
import '../constants/images.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../services/audio_service.dart';

class Game {
  final String uid;
  final String id;
  final String image;
  final String provider;
  final int? mType;
  final int? gType;

  Game({
    required this.uid,
    required this.id,
    required this.image,
    required this.provider,
    this.mType,
    this.gType,
  });
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  String balance = '0.00';
  Category? activeCategory;
  List<Game> games = [];
  bool loading = false;
  bool menuOpen = false;
  final GlobalKey menuButtonKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _loadBalance();
    _startBalanceUpdater();
    final audioService = Provider.of<AudioService>(context, listen: false);
    audioService.playMusic();
  }

  Future<void> _loadBalance() async {
    try {
      final response = await ApiService.get('/wallet/balance/balance');
      final balanceValue = (response.data['balance'] as num) / 100;
      setState(() {
        balance = balanceValue.toStringAsFixed(2);
      });
    } catch (e) {
      debugPrint('Error loading balance: $e');
    }
  }

  void _startBalanceUpdater() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 5));
      if (mounted) {
        await _loadBalance();
        return true;
      }
      return false;
    });
  }

  List<Game> _mixGamesAlternately(List<Game> bgGames, List<Game> jdbGames) {
    final mixed = <Game>[];
    int i = 0;

    while (i < bgGames.length || i < jdbGames.length) {
      if (i < bgGames.length) mixed.add(bgGames[i]);
      if (i < jdbGames.length) mixed.add(jdbGames[i]);
      i++;
    }

    return mixed;
  }

  Future<void> _loadGames(Category category) async {
    final audioService = Provider.of<AudioService>(context, listen: false);
    audioService.playClickSound();

    setState(() {
      activeCategory = category;
      loading = true;
      games = [];
    });

    try {
      final bgGames = <Game>[];
      final jdbGames = <Game>[];

      // Fetch BGaming games
      if (category.bgCategory != null) {
        final bgResponse = await ApiService.get(
          '/bgaming/gamelist',
          queryParameters: {'categories': category.bgCategory},
        );

        for (var g in bgResponse.data['games']) {
          bgGames.add(Game(
            uid: 'bg_${g['identifier']}',
            id: g['identifier'],
            image: g['thumbnails']['380x380']['png'],
            provider: 'bg',
          ));
        }
      }

      // Fetch JDB games
      final jdbResponse = await ApiService.post('/jdb/games');
      for (var group in jdbResponse.data['data']) {
        if (category.id == 'all' || category.jdbCategory.contains(group['gType'])) {
          for (var g in group['list']) {
            jdbGames.add(Game(
              uid: 'jdb_${group['gType']}_${g['mType']}',
              id: '',
              image: g['image'],
              provider: 'jdb',
              mType: g['mType'],
              gType: group['gType'],
            ));
          }
        }
      }

      // FIX: Use List.of() before cascade ..shuffle() so it works correctly
      final List<Game> finalGames;
      if (category.id == 'all') {
        finalGames = List.of([...bgGames, ...jdbGames])..shuffle();
      } else {
        finalGames = _mixGamesAlternately(bgGames, jdbGames);
      }

      setState(() {
        games = finalGames.take(60).toList();
      });
    } catch (e) {
      debugPrint('Error loading games: $e');
    } finally {
      setState(() {
        loading = false;
      });
    }
  }

  void _toggleMenu() {
    final audioService = Provider.of<AudioService>(context, listen: false);
    audioService.playClickSound();
    setState(() {
      menuOpen = !menuOpen;
    });
  }

  void _closeMenu() {
    setState(() {
      menuOpen = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final audioService = Provider.of<AudioService>(context);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: GestureDetector(
        onTap: _closeMenu,
        child: Stack(
          children: [
            // Background
            Container(
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(AppImages.gameBg),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            // Header (only when no category is active)
            if (activeCategory == null)
              Positioned(
                top: 40,
                left: 14,
                right: 14,
                child: Row(
                  children: [
                    Container(
                      key: menuButtonKey,
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.menu, color: Colors.white, size: 24),
                        onPressed: _toggleMenu,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.85),
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(color: const Color(0xFFffd700)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      child: Row(
                        children: [
                          const Text('👤', style: TextStyle(fontSize: 14)),
                          const SizedBox(width: 6),
                          Text(
                            '\$$balance',
                            style: const TextStyle(
                              color: Color(0xFFffd700),
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            // Back button (only when category is active)
            if (activeCategory != null)
              Positioned(
                top: 40,
                left: 14,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () {
                      setState(() {
                        activeCategory = null;
                      });
                    },
                  ),
                ),
              ),
            // Menu dropdown
            if (menuOpen)
              Positioned(
                top: 90,
                left: 14,
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF111111),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 6,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(12),
                  width: 180,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      InkWell(
                        onTap: () {
                          audioService.setSoundEnabled(!audioService.soundEnabled);
                          _closeMenu();
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            '🔊 Sound: ${audioService.soundEnabled ? "ON" : "OFF"}',
                            style: const TextStyle(color: Colors.white, fontSize: 14),
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          audioService.setMusicEnabled(!audioService.musicEnabled);
                          _closeMenu();
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            '🎵 Music: ${audioService.musicEnabled ? "ON" : "OFF"}',
                            style: const TextStyle(color: Colors.white, fontSize: 14),
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          _closeMenu();
                          context.go('/history');
                        },
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            '📜 History',
                            style: TextStyle(color: Colors.white, fontSize: 14),
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          _closeMenu();
                          context.go('/change-password');
                        },
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            '🔐 Change Password',
                            style: TextStyle(color: Colors.white, fontSize: 14),
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          _closeMenu();
                          StorageService.removeToken();
                          StorageService.removePlayer();
                          context.go('/login');
                        },
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            '🚪 Logout',
                            style: TextStyle(color: Color(0xFFff4d4d), fontSize: 14),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            // Main content
            if (activeCategory == null)
              Positioned(
                top: 100,
                left: 0,
                right: 0,
                bottom: 0,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    return GestureDetector(
                      onTap: () => _loadGames(category),
                      child: Container(
                        width: 200,
                        height: 180,
                        margin: const EdgeInsets.only(right: 14, top: 20),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFFe8d60a), width: 2),
                        ),
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: Image.asset(
                                  category.image,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      color: Colors.grey[800],
                                      child: const Center(
                                        child: Icon(Icons.image_not_supported, color: Colors.grey),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 10,
                              left: 12,
                              child: Text(
                                category.label,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black.withOpacity(0.8),
                                      offset: const Offset(1, 1),
                                      blurRadius: 3,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            // Games grid
            if (activeCategory != null)
              Positioned(
                top: 100,
                left: 0,
                right: 0,
                bottom: 0,
                child: loading
                    ? const Center(
                        child: CircularProgressIndicator(color: Color(0xFF00ff99)),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.fromLTRB(14, 20, 14, 120),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          childAspectRatio: 0.9,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        itemCount: games.length,
                        itemBuilder: (context, index) {
                          final game = games[index];
                          return GestureDetector(
                            onTap: () {
                              audioService.playClickSound();
                              if (game.provider == 'jdb') {
                                context.push(
                                  '/jdbplay?gType=${game.gType}&mType=${game.mType}',
                                );
                              } else {
                                context.push('/bgplay/${game.id}');
                              }
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: const Color(0xFFe8d60a)),
                              ),
                              child: Stack(
                                children: [
                                  Positioned.fill(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(9),
                                      child: Image.network(
                                        game.image,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) {
                                          return Container(
                                            color: Colors.grey[800],
                                            child: const Center(
                                              child: Icon(Icons.image_not_supported, color: Colors.grey),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 4,
                                    right: 4,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: game.provider == 'bg'
                                            ? const Color(0xFF4CAF50)
                                            : const Color(0xFFFF9800),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        game.provider == 'bg' ? 'B' : 'J',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
          ],
        ),
      ),
    );
  }
}