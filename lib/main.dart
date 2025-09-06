import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Added for Clipboard
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart'; // Added for AdMob
import 'firebase_options.dart';
import 'fire_analytics.dart';

// Your API Key
const String YOUTUBE_API_KEY = 'AIzaSyB8QYvpF6YnGHldRAiW3zOojoVaKYcqW6E';

// AdMob IDs
const String ADMOB_APP_ID = 'ca-app-pub-1781878050644049~5034819692';
const String BANNER_AD_UNIT_ID = 'ca-app-pub-1781878050644049/6586724451';
const String INTERSTITIAL_AD_UNIT_ID = 'ca-app-pub-1781878050644049/2332634733';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }
  // Initialize AdMob
  await MobileAds.instance.initialize();
  print("🔥 Firebase initialized: ${Firebase.apps.isNotEmpty}");
  runApp(const MoodPlaylistApp());
}

// Root widget of the application
class MoodPlaylistApp extends StatelessWidget {
  const MoodPlaylistApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vibe Sync',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFF00C4CC),
        scaffoldBackgroundColor: const Color(0xFF0A1F2E),
        textTheme: GoogleFonts.interTextTheme(
          Theme.of(context).textTheme,
        ).apply(bodyColor: Colors.white, displayColor: Colors.white),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
            side: BorderSide(color: Colors.white.withOpacity(0.2)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white.withOpacity(0.1),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          hintStyle: TextStyle(color: Colors.white54),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

// Splash Screen with Neon Effect
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();

    // Log when app is opened
    AnalyticsService.logAppOpen();

    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _opacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));

    _controller.forward();

    Timer(const Duration(seconds: 4), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const RoomSelectionScreen()),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0A1F2E), Color(0xFF1A4066), Color(0xFF2A5A88)],
          ),
        ),
        child: Center(
          child: FadeTransition(
            opacity: _opacityAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00C4CC).withOpacity(0.6),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.music_note,
                      size: 80,
                      color: const Color(0xFF00C4CC).withOpacity(0.9),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Vibe Sync',
                    style: GoogleFonts.inter(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          color: const Color(0xFF00C4CC).withOpacity(0.8),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Sync Your Vibe, Share Your Music',
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      color: Colors.white70,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Container(
                    width: 100,
                    height: 4,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF00C4CC), Colors.white],
                      ),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// New Screen to Create or Join a Room
class RoomSelectionScreen extends StatefulWidget {
  const RoomSelectionScreen({super.key});

  @override
  State<RoomSelectionScreen> createState() => _RoomSelectionScreenState();
}

class _RoomSelectionScreenState extends State<RoomSelectionScreen> {
  final TextEditingController _roomIdController = TextEditingController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool _isLoading = false;
  InterstitialAd? _interstitialAd;

  late Future<UserCredential?> _signInFuture;

  @override
  void initState() {
    super.initState();
    _signInFuture = _signInAnonymously();
    _loadInterstitialAd();
  }

  Future<UserCredential?> _signInAnonymously() async {
    try {
      if (FirebaseAuth.instance.currentUser == null) {
        return await FirebaseAuth.instance.signInAnonymously();
      }
      return null; // Already signed in
    } catch (e) {
      print("Error signing in anonymously: $e");
      return null;
    }
  }

  void _loadInterstitialAd() {
    InterstitialAd.load(
      adUnitId: INTERSTITIAL_AD_UNIT_ID,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
        },
        onAdFailedToLoad: (error) {
          print('InterstitialAd failed to load: $error');
          _interstitialAd = null;
        },
      ),
    );
  }

  void _showInterstitialAd(BuildContext context, Widget screen) {
    if (_interstitialAd != null) {
      _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          _interstitialAd = null;
          _loadInterstitialAd(); // Load next ad
          Navigator.of(
            context,
          ).pushReplacement(MaterialPageRoute(builder: (context) => screen));
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          ad.dispose();
          _interstitialAd = null;
          _loadInterstitialAd(); // Load next ad
          Navigator.of(
            context,
          ).pushReplacement(MaterialPageRoute(builder: (context) => screen));
        },
      );
      _interstitialAd!.show();
    } else {
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (context) => screen));
    }
  }

  Future<void> _createRoom() async {
    setState(() => _isLoading = true);
    try {
      final newRoomRef = _firestore.collection('rooms').doc();
      final shortId = newRoomRef.id.substring(0, 6).toUpperCase();

      await newRoomRef.set({
        'shortId': shortId,
        'createdAt': FieldValue.serverTimestamp(),
        'playlist': [],
        'playerState': {'videoId': '', 'isPlaying': false, 'timestamp': 0.0},
      });

      if (mounted) {
        _showInterstitialAd(
          context,
          PlaylistScreen(roomDocId: newRoomRef.id, shortRoomId: shortId),
        );
      }
    } catch (e) {
      print("Error creating room: $e");
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _joinRoom() async {
    final shortId = _roomIdController.text.trim().toUpperCase();
    if (shortId.isEmpty) return;

    setState(() => _isLoading = true);
    try {
      final roomQuery = await _firestore
          .collection('rooms')
          .where('shortId', isEqualTo: shortId)
          .limit(1)
          .get();

      if (roomQuery.docs.isNotEmpty) {
        final roomDoc = roomQuery.docs.first;
        if (mounted) {
          _showInterstitialAd(
            context,
            PlaylistScreen(roomDocId: roomDoc.id, shortRoomId: shortId),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Room not found!'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } catch (e) {
      print("Error joining room: $e");
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _roomIdController.dispose();
    _interstitialAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Container(
            width: constraints.maxWidth,
            height: constraints.maxHeight,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0A1F2E),
                  Color(0xFF1A4066),
                  Color(0xFF2A5A88),
                ],
              ),
            ),
            child: FutureBuilder(
              future: _signInFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting ||
                    _isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(color: Color(0xFF00C4CC)),
                  );
                }

                if (FirebaseAuth.instance.currentUser == null) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32.0),
                      child: Text(
                        'Could not connect to the service. Please check your internet connection and restart the app.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    ),
                  );
                }

                return Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(constraints.maxWidth * 0.05),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: constraints.maxWidth * 0.8,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'Watch Together',
                            style: TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF00C4CC),
                              shadows: [
                                Shadow(
                                  color: Colors.white10,
                                  offset: Offset(2, 2),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: constraints.maxHeight * 0.05),
                          Container(
                            decoration: BoxDecoration(
                              boxShadow: [
                                BoxShadow(
                                  color: Color(0xFF00C4CC).withOpacity(0.5),
                                  spreadRadius: 2,
                                  blurRadius: 10,
                                  offset: const Offset(0, 0),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: _createRoom,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white.withOpacity(0.1),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: BorderSide(
                                    color: Color(0xFF00C4CC).withOpacity(0.3),
                                  ),
                                ),
                                padding: EdgeInsets.symmetric(
                                  vertical: constraints.maxHeight * 0.02,
                                  horizontal: constraints.maxWidth * 0.05,
                                ),
                              ),
                              child: const Text(
                                'Create a New Room',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: constraints.maxHeight * 0.05),
                          const Text(
                            'OR',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.white70,
                            ),
                          ),
                          SizedBox(height: constraints.maxHeight * 0.05),
                          TextField(
                            controller: _roomIdController,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: constraints.maxWidth * 0.05,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 4,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: constraints.maxHeight * 0.02),
                          Container(
                            decoration: BoxDecoration(
                              boxShadow: [
                                BoxShadow(
                                  color: Color(0xFF00C4CC).withOpacity(0.5),
                                  spreadRadius: 2,
                                  blurRadius: 10,
                                  offset: const Offset(0, 0),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: _joinRoom,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white.withOpacity(0.1),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: BorderSide(
                                    color: Color(0xFF00C4CC).withOpacity(0.3),
                                  ),
                                ),
                                padding: EdgeInsets.symmetric(
                                  vertical: constraints.maxHeight * 0.02,
                                  horizontal: constraints.maxWidth * 0.05,
                                ),
                              ),
                              child: const Text(
                                'Join Room',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

// --------------------------
// PlaylistScreen code (updated with responsive design and banner ad)
// --------------------------

class PlaylistScreen extends StatefulWidget {
  final String roomDocId;
  final String shortRoomId;
  const PlaylistScreen({
    super.key,
    required this.roomDocId,
    required this.shortRoomId,
  });

  @override
  State<PlaylistScreen> createState() => _PlaylistScreenState();
}

class _PlaylistScreenState extends State<PlaylistScreen> {
  late final YoutubePlayerController _videoController;
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _chatController = TextEditingController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String? _userId = FirebaseAuth.instance.currentUser?.uid;

  late final DocumentReference _roomRef;
  StreamSubscription? _roomSubscription;
  bool _isLocalUpdate = false;
  Map<String, DateTime> _messageTimestamps = {};
  BannerAd? _bannerAd;
  bool _isBannerAdLoaded = false;

  @override
  void initState() {
    super.initState();
    _roomRef = _firestore.collection('rooms').doc(widget.roomDocId);

    _videoController = YoutubePlayerController.fromVideoId(
      videoId: '',
      autoPlay: false,
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: true,
        mute: false,
      ),
    );

    _videoController.listen((event) {
      if (event.playerState == PlayerState.ended) {
        _updatePlayerState(isPlaying: false);
      }
    });

    _loadBannerAd();
    _listenToRoomChanges();
  }

  void _loadBannerAd() {
    _bannerAd = BannerAd(
      adUnitId: BANNER_AD_UNIT_ID,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          setState(() {
            _isBannerAdLoaded = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          print('BannerAd failed to load: $error');
          ad.dispose();
          _bannerAd = null;
          setState(() {
            _isBannerAdLoaded = false;
          });
        },
      ),
    );
    _bannerAd!.load();
  }

  void _listenToRoomChanges() {
    _roomSubscription = _roomRef.snapshots().listen((snapshot) async {
      if (!snapshot.exists || !mounted) return;

      final data = snapshot.data() as Map<String, dynamic>;
      final playerState = data['playerState'] as Map<String, dynamic>;
      final videoId = playerState['videoId'] as String? ?? '';
      final isPlaying = playerState['isPlaying'] as bool? ?? false;
      final timestamp = (playerState['timestamp'] as num?)?.toDouble() ?? 0.0;

      if (_isLocalUpdate) {
        _isLocalUpdate = false;
        return;
      }

      if (videoId.isNotEmpty && videoId != _videoController.metadata.videoId) {
        await _videoController.loadVideoById(
          videoId: videoId,
          startSeconds: timestamp,
        );
      } else {
        final currentPosition = (await _videoController.currentTime).toInt();
        if ((currentPosition - timestamp).abs() > 2) {
          _videoController.seekTo(seconds: timestamp, allowSeekAhead: true);
        }
      }

      final currentPlayerState = await _videoController.playerState;
      final isCurrentlyPlaying = currentPlayerState == PlayerState.playing;
      if (isPlaying && !isCurrentlyPlaying) {
        _videoController.playVideo();
      } else if (!isPlaying && isCurrentlyPlaying) {
        _videoController.pauseVideo();
      }
    });
  }

  Future<void> _updatePlayerState({bool? isPlaying, String? videoId}) async {
    _isLocalUpdate = true;
    final timestamp = await _videoController.currentTime;
    final currentPlayerState = await _videoController.playerState;

    final updateData = {
      'isPlaying': isPlaying ?? (currentPlayerState == PlayerState.playing),
      'videoId': videoId ?? _videoController.metadata.videoId,
      'timestamp': timestamp,
    };

    await _roomRef.update({'playerState': updateData});

    if (videoId != null && videoId.isNotEmpty) {
      await _videoController.loadVideoById(videoId: videoId, startSeconds: 0);
      _videoController.playVideo();
    } else if (isPlaying != null) {
      isPlaying ? _videoController.playVideo() : _videoController.pauseVideo();
    }
  }

  Future<void> _searchAndSetPlaylist() async {
    if (_searchController.text.isEmpty) return;
    final query = '${_searchController.text} music playlist';
    final url =
        'https://www.googleapis.com/youtube/v3/search?part=snippet&q=$query&type=video&videoCategoryId=10&key=$YOUTUBE_API_KEY&maxResults=15';

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        final List<dynamic> items = decoded['items'];
        final playlist = items
            .map(
              (item) => {
                'id': item['id']['videoId'].toString(),
                'title': item['snippet']['title'].toString(),
                'thumbnail': item['snippet']['thumbnails']['high']['url']
                    .toString(),
              },
            )
            .toList();

        if (playlist.isNotEmpty) {
          await _roomRef.update({'playlist': playlist});
          await _updatePlayerState(
            videoId: playlist.first['id'],
            isPlaying: true,
          );
        }
      }
    } catch (e) {
      print("Error searching: $e");
    }
    _searchController.clear();
  }

  Future<void> _playVideoFromPlaylist(String videoId) async {
    await _updatePlayerState(videoId: videoId, isPlaying: true);
  }

  Future<void> _sendMessage() async {
    if (_userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cannot send message: Not signed in.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final text = _chatController.text.trim();
    if (text.isEmpty) return;

    final messageId = _roomRef.collection('messages').doc().id;
    _messageTimestamps[messageId] = DateTime.now();
    setState(() {});

    _roomRef.collection('messages').add({
      'text': text,
      'senderId': _userId,
      'timestamp': FieldValue.serverTimestamp(),
    });
    _chatController.clear();

    await Future.delayed(const Duration(seconds: 2));
    _messageTimestamps.remove(messageId);
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _roomSubscription?.cancel();
    _videoController.close();
    _searchController.dispose();
    _chatController.dispose();
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              'Room: ${widget.shortRoomId}',
              style: TextStyle(
                fontSize: constraints.maxWidth * 0.06,
                fontWeight: FontWeight.bold,
              ),
            ),
            backgroundColor: const Color(0xFF0A1F2E),
            elevation: 0,
            actions: [
              IconButton(
                icon: const Icon(Icons.copy, color: Color(0xFF00C4CC)),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: widget.shortRoomId));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Room ID copied to clipboard!'),
                    ),
                  );
                },
              ),
            ],
          ),
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0A1F2E),
                  Color(0xFF1A4066),
                  Color(0xFF2A5A88),
                ],
              ),
            ),
            child: Column(
              children: [
                Expanded(
                  flex: 2,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: 3,
                        child: Padding(
                          padding: EdgeInsets.all(constraints.maxWidth * 0.02),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.black26,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: YoutubePlayerControllerProvider(
                              controller: _videoController,
                              child: YoutubePlayer(
                                controller: _videoController,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Padding(
                          padding: EdgeInsets.all(constraints.maxWidth * 0.02),
                          child: StreamBuilder<DocumentSnapshot>(
                            stream: _roomRef.snapshots(),
                            builder: (context, snapshot) {
                              if (!snapshot.hasData)
                                return const Center(
                                  child: CircularProgressIndicator(),
                                );
                              final data =
                                  snapshot.data!.data()
                                      as Map<String, dynamic>? ??
                                  {};
                              final playlist =
                                  (data['playlist'] as List?)
                                      ?.cast<Map<String, dynamic>>() ??
                                  [];
                              final playerState =
                                  (data['playerState']
                                      as Map<String, dynamic>? ??
                                  {});
                              final currentVideoId = playerState['videoId'];

                              return Column(
                                children: [
                                  Padding(
                                    padding: EdgeInsets.symmetric(
                                      vertical: constraints.maxHeight * 0.01,
                                    ),
                                    child: TextField(
                                      controller: _searchController,
                                      decoration: InputDecoration(
                                        hintText: 'Search new playlist...',
                                        suffixIcon: IconButton(
                                          icon: const Icon(
                                            Icons.search,
                                            color: Color(0xFF00C4CC),
                                          ),
                                          onPressed: _searchAndSetPlaylist,
                                        ),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Colors.black26,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: ListView.builder(
                                        padding: EdgeInsets.all(
                                          constraints.maxWidth * 0.02,
                                        ),
                                        itemCount: playlist.length,
                                        itemBuilder: (context, index) {
                                          final video = playlist[index];
                                          final isSelected =
                                              video['id'] == currentVideoId;
                                          return Card(
                                            color: isSelected
                                                ? Color(
                                                    0xFF00C4CC,
                                                  ).withOpacity(0.2)
                                                : Colors.black26,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: ListTile(
                                              leading: Image.network(
                                                video['thumbnail'],
                                                width:
                                                    constraints.maxWidth * 0.15,
                                                fit: BoxFit.cover,
                                              ),
                                              title: Text(
                                                video['title'],
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  color: isSelected
                                                      ? Color(0xFF00C4CC)
                                                      : Colors.white,
                                                ),
                                              ),
                                              onTap: () =>
                                                  _playVideoFromPlaylist(
                                                    video['id'],
                                                  ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Padding(
                    padding: EdgeInsets.all(constraints.maxWidth * 0.02),
                    child: Column(
                      children: [
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.black26,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: StreamBuilder<QuerySnapshot>(
                              stream: _roomRef
                                  .collection('messages')
                                  .orderBy('timestamp', descending: true)
                                  .snapshots(),
                              builder: (context, snapshot) {
                                if (!snapshot.hasData)
                                  return const Center(
                                    child: CircularProgressIndicator(),
                                  );
                                final messages = snapshot.data!.docs;
                                return ListView.builder(
                                  reverse: true,
                                  padding: EdgeInsets.all(
                                    constraints.maxWidth * 0.02,
                                  ),
                                  itemCount: messages.length,
                                  itemBuilder: (context, index) {
                                    final message = messages[index];
                                    final isMe =
                                        _userId != null &&
                                        message['senderId'] == _userId;
                                    final messageId = message.id;
                                    final timestamp =
                                        _messageTimestamps[messageId];
                                    final isNew =
                                        timestamp != null &&
                                        DateTime.now()
                                                .difference(timestamp)
                                                .inSeconds <
                                            2;

                                    return Align(
                                      alignment: isMe
                                          ? Alignment.centerRight
                                          : Alignment.centerLeft,
                                      child: AnimatedContainer(
                                        duration: const Duration(
                                          milliseconds: 300,
                                        ),
                                        margin: EdgeInsets.symmetric(
                                          vertical:
                                              constraints.maxHeight * 0.01,
                                          horizontal:
                                              constraints.maxWidth * 0.02,
                                        ),
                                        padding: EdgeInsets.all(
                                          constraints.maxWidth * 0.03,
                                        ),
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              Colors.white.withOpacity(0.05),
                                              Colors.white.withOpacity(0.15),
                                            ],
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                          border: Border.all(
                                            color: Colors.white.withOpacity(
                                              0.1,
                                            ),
                                            width: 1,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black26.withOpacity(
                                                0.2,
                                              ),
                                              blurRadius: 15,
                                              offset: const Offset(0, 6),
                                            ),
                                          ],
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            if (isNew)
                                              Container(
                                                margin: EdgeInsets.only(
                                                  right:
                                                      constraints.maxWidth *
                                                      0.02,
                                                ),
                                                child: const Icon(
                                                  Icons.circle,
                                                  size: 8,
                                                  color: Color(0xFF00C4CC),
                                                ),
                                              ),
                                            Flexible(
                                              child: Text(
                                                message['text'],
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize:
                                                      constraints.maxWidth *
                                                      0.04,
                                                ),
                                                softWrap: true,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                        ),
                        SizedBox(height: constraints.maxHeight * 0.02),
                        Row(
                          children: [
                            Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(
                                  right: constraints.maxWidth * 0.02,
                                ),
                                child: TextField(
                                  controller: _chatController,
                                  decoration: InputDecoration(
                                    hintText: 'Send a message...',
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  onSubmitted: (_) => _sendMessage(),
                                ),
                              ),
                            ),
                            ElevatedButton(
                              onPressed: _sendMessage,
                              style: ElevatedButton.styleFrom(
                                shape: const CircleBorder(),
                                padding: EdgeInsets.all(
                                  constraints.maxWidth * 0.04,
                                ),
                              ),
                              child: const Icon(
                                Icons.send,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                if (_isBannerAdLoaded && _bannerAd != null)
                  Container(
                    alignment: Alignment.center,
                    width: _bannerAd!.size.width.toDouble(),
                    height: _bannerAd!.size.height.toDouble(),
                    child: AdWidget(ad: _bannerAd!),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
