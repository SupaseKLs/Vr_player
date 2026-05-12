import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vr_player/vr_player.dart';
import 'package:path_provider/path_provider.dart';

void main() => runApp(const MyApp());

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(
        body: Center(
          child: HomePage(),
        ),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: buttonOnPressed,
      child: const Text('Start Video'),
    );
  }

  void buttonOnPressed() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const VideoPlayerPage(),
      ),
    );
  }
}

class VideoPlayerPage extends StatefulWidget {
  const VideoPlayerPage({super.key});

  @override
  _VideoPlayerPageState createState() => _VideoPlayerPageState();
}

class _VideoPlayerPageState extends State<VideoPlayerPage>
    with TickerProviderStateMixin {
  late VrPlayerController _viewPlayerController;
  late AnimationController _animationController;
  late Animation<double> _animation;
  bool _isShowingBar = false;
  bool _isPlaying = false;
  bool _isFullScreen = true;
  bool _isVideoFinished = false;
  bool _isLandscapeOrientation = false;
  bool _isVolumeSliderShown = false;
  bool _isVolumeEnabled = true;
  late double _playerWidth;
  late double _playerHeight;
  String? _duration;
  int? _intDuration;
  bool isVideoLoading = false;
  bool isVideoReady = false;
  String? _currentPosition;
  double _currentSliderValue = 0.1;
  double _seekPosition = 0;
  int _rotationQuarterTurns = 0; 
  bool _isOrientationLocked = false;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeRight,
      DeviceOrientation.landscapeLeft,
    ]);
    _animationController =
        AnimationController(vsync: this, duration: const Duration(seconds: 1));
    _animation = Tween<double>(begin: 0, end: 1).animate(_animationController);
    _toggleShowingBar();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggleShowingBar() {
    switchVolumeSliderDisplay(show: false);

    _isShowingBar = !_isShowingBar;
    if (_isShowingBar) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    _playerWidth = MediaQuery.of(context).size.width;
    _playerHeight =
        _isFullScreen ? MediaQuery.of(context).size.height : _playerWidth / 2;
    _isLandscapeOrientation =
        MediaQuery.of(context).orientation == Orientation.landscape;

    // We remove the auto-orientation sync here to let the manual rotation stay permanent
    
    return Scaffold(
      // Task 2: Hide AppBar in fullscreen mode
      appBar: _isFullScreen
          ? null
          : AppBar(
              title: const Text('VR Player'),
            ),
      body: GestureDetector(
        onTap: _toggleShowingBar,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: <Widget>[
            RotatedBox(
              quarterTurns: _rotationQuarterTurns,
              child: VrPlayer(
                x: 0,
                y: 0,
                onCreated: onViewPlayerCreated,
                width: _rotationQuarterTurns % 2 == 0 ? _playerWidth : _playerHeight,
                height: _rotationQuarterTurns % 2 == 0 ? _playerHeight : _playerWidth,
              ),
            ),
            // Show controls if bar is toggled or NOT in fullscreen
            if (_isShowingBar || !_isFullScreen)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: FadeTransition(
                  opacity: _animation,
                  child: ColoredBox(
                    color: Colors.black54, // Semi-transparent black
                    child: Row(
                      children: <Widget>[
                        IconButton(
                          icon: Icon(
                            _isVideoFinished
                                ? Icons.replay
                                : _isPlaying
                                    ? Icons.pause
                                    : Icons.play_arrow,
                            color: Colors.white,
                          ),
                          onPressed: playAndPause,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _currentPosition?.toString() ?? '00:00',
                          style: const TextStyle(color: Colors.white),
                        ),
                        const Spacer(),
                        Text(
                          _duration?.toString() ?? '99:99',
                          style: const TextStyle(color: Colors.white),
                        ),
                        const SizedBox(width: 8),
                        if (_isFullScreen || _isLandscapeOrientation)
                          IconButton(
                            icon: Icon(
                              _isVolumeEnabled
                                  ? Icons.volume_up_rounded
                                  : Icons.volume_off_rounded,
                              color: Colors.white,
                            ),
                            onPressed: () =>
                                switchVolumeSliderDisplay(show: true),
                          ),
                        IconButton(
                          icon: Icon(
                            _isFullScreen
                                ? Icons.fullscreen_exit
                                : Icons.fullscreen,
                            color: Colors.white,
                          ),
                          onPressed: fullScreenPressed,
                        ),
                        // Cardboard button
                        IconButton(
                          icon: Image.asset(
                            'assets/icons/cardboard.png',
                            color: Colors.white,
                            width: 30,
                          ),
                          onPressed: cardBoardPressed,
                        ),
                        // Orientation Lock button
                        IconButton(
                          icon: Icon(
                            _isOrientationLocked ? Icons.screen_lock_rotation : Icons.screen_rotation,
                            color: Colors.white,
                          ),
                          onPressed: () {
                            setState(() {
                              _isOrientationLocked = !_isOrientationLocked;
                              if (_isOrientationLocked) {
                                // Lock to current orientation
                                if (MediaQuery.of(context).orientation == Orientation.landscape) {
                                  SystemChrome.setPreferredOrientations([
                                    DeviceOrientation.landscapeLeft,
                                    DeviceOrientation.landscapeRight,
                                  ]);
                                } else {
                                  SystemChrome.setPreferredOrientations([
                                    DeviceOrientation.portraitUp,
                                  ]);
                                }
                              } else {
                                // Unlock - allow all
                                SystemChrome.setPreferredOrientations([
                                  DeviceOrientation.portraitUp,
                                  DeviceOrientation.portraitDown,
                                  DeviceOrientation.landscapeLeft,
                                  DeviceOrientation.landscapeRight,
                                ]);
                              }
                            });
                          },
                        ),
                        // Rotate video content button
                        IconButton(
                          icon: const Icon(Icons.rotate_right, color: Colors.white),
                          onPressed: () {
                            setState(() {
                              _rotationQuarterTurns = (_rotationQuarterTurns + 1) % 4;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            // Task 2: Hide volume slider in fullscreen mode
            if (!_isFullScreen && _isVolumeSliderShown)
              Positioned(
                height: 180,
                right: 4,
                top: MediaQuery.of(context).size.height / 4,
                child: RotatedBox(
                  quarterTurns: 3,
                  child: Slider(
                    value: _currentSliderValue,
                    divisions: 10,
                    onChanged: onChangeVolumeSlider,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void cardBoardPressed() {
    _viewPlayerController.toggleVRMode();
  }

  Future<void> fullScreenPressed() async {
    await _viewPlayerController.fullScreen();
    setState(() {
      _isFullScreen = !_isFullScreen;
      // Task 2: Ensure bars are hidden when entering fullscreen
      if (_isFullScreen) {
        _isShowingBar = false;
        _animationController.reverse();
      }
    });

    if (_isFullScreen) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeRight,
        DeviceOrientation.landscapeLeft,
      ]);
      SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.manual,
        overlays: [],
      );
    } else {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeRight,
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
      SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.manual,
        overlays: SystemUiOverlay.values,
      );
    }
  }

  Future<void> playAndPause() async {
    if (_isVideoFinished) {
      await _viewPlayerController.seekTo(0);
    }

    if (_isPlaying) {
      await _viewPlayerController.pause();
    } else {
      await _viewPlayerController.play();
    }

    setState(() {
      _isPlaying = !_isPlaying;
      _isVideoFinished = false;
    });
  }

  Future<void> onViewPlayerCreated(
    VrPlayerController controller,
    VrPlayerObserver observer,
  ) async {
    _viewPlayerController = controller;
    observer
      ..onStateChange = onReceiveState
      ..onDurationChange = onReceiveDuration
      ..onPositionChange = onChangePosition
      ..onFinishedChange = onReceiveEnded;

    try {
      final videoPath = await _prepareVideoFile('assets/video/car.mp4');
      _viewPlayerController.loadVideo(videoPath: videoPath);
    } catch (e) {
      debugPrint('Error loading video: $e');
    }
  }

  Future<String> _prepareVideoFile(String assetPath) async {
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/${assetPath.split('/').last}');
    
    // Always overwrite to ensure the latest asset is used
    final byteData = await rootBundle.load(assetPath);
    await file.writeAsBytes(byteData.buffer.asUint8List(
      byteData.offsetInBytes,
      byteData.lengthInBytes,
    ));
    
    return file.path;
  }

  void onReceiveState(VrState state) {
    switch (state) {
      case VrState.loading:
        setState(() {
          isVideoLoading = true;
        });
        break;
      case VrState.ready:
        setState(() {
          isVideoLoading = false;
          isVideoReady = true;
        });
        // Auto-toggle VR Mode (Split Screen) for Side-by-Side view
        _viewPlayerController.toggleVRMode();
        break;
      case VrState.buffering:
      case VrState.idle:
        break;
    }
  }

  void onReceiveDuration(int millis) {
    setState(() {
      _intDuration = millis;
      _duration = millisecondsToDateTime(millis);
    });
  }

  void onChangePosition(int millis) {
    setState(() {
      _currentPosition = millisecondsToDateTime(millis);
      _seekPosition = millis.toDouble();
    });
  }

  void onReceiveEnded(bool isFinished) {
    setState(() {
      _isVideoFinished = isFinished;
    });
  }

  void onChangeVolumeSlider(double value) {
    _viewPlayerController.setVolume(value);
    setState(() {
      _isVolumeEnabled = value != 0;
      _currentSliderValue = value;
    });
  }

  void switchVolumeSliderDisplay({required bool show}) {
    setState(() {
      _isVolumeSliderShown = show;
    });
  }

  String millisecondsToDateTime(int milliseconds) =>
      setDurationText(Duration(milliseconds: milliseconds));

  String setDurationText(Duration duration) {
    String twoDigits(int n) {
      if (n >= 10) return '$n';
      return '0$n';
    }

    final twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    final twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return '${twoDigits(duration.inHours)}:$twoDigitMinutes:$twoDigitSeconds';
  }
}
