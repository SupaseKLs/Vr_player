vr_player 

 

A cartoon of a bird

AI-generated content may be incorrect. 

GitHub 

แอนดรอยด์ 

ไอโอเอส 

VrPlayer เป็น API ปลั้กอินช่วยให้เล่นวิดีโอ 360° และ VR ได้อย่างราบรื่นบนแพลตฟอร์ม Android และ iOS โดยให้การรับชมแบบดื่มด่ำ (immersive) ด้วยระบบควบคุมการสัมผัสและการเคลื่อนไหวของอุปกรณ์ วิดีโอประเภทนี้ หรือที่เรียกกันทั่วไปว่าวิดีโอแบบ 360 องศาหรือแบบ 360 องศาแบบสมจริง จะถูกบันทึกโดยใช้กล้องรอบทิศทางหรือกล้องหลายตัวเพื่อบันทึกมุมมองพาโนรามาทั้งหมดพร้อมกัน 

การเรียกใช้งาน 

VrPlayer( 

x: 0, 

y: 0, 

onCreated: onViewPlayerCreated, 

width: playerWidth, 

height: playerHeight, 

), 

onViewPlayerCreated() : เมธอดเรียกกลับสำหรับรับเหตุการณ์การสร้างมุมมองผู้ใช้งานโดยมีอาร์กิวเมนต์ได้แก่ 

VrPlayerController และ VrPlayerObserver 

void onViewPlayerCreated( 

VrPlayerController controller, 

VrPlayerObserver observer, 

) { 

_viewPlayerController = controller; 

observer 

..onStateChange = onReceiveState 

..onDurationChange = onReceiveDuration 

..onPositionChange = onChangePosition 

..onFinishedChange = onReceiveEnded; 

_viewPlayerController.loadVideo( 

videoUrl: 

'https://cdn.bitmovin.com/content/assets/playhouse-vr/m3u8s/105560.m3u8', 

); 

} 

VRPlayerController  

VrPlayerController ใช้เพื่อเปลี่ยนสถานะ VrPlayer. โปรดทราบว่าวิธีการต่างๆ ใช้ได้หลังจากสร้าง VrPlayer  แล้วเท่านั้น 

Method 

Description 

Android 

iOS 

loadVideo({String? videoUrl, String? videoPath}) 

โหลดวิดิโอด้วย videoPath   

 

 

 

ไฟล์จากเครื่อง 

ü  

 

 

ไฟล์จากเน็ตด้วย videoUrl 

ü  

ü 

isPlaying() 

ตรวจสอบสถานะผู้เล่นปัจจุบัน 

ü 

ü 

play() 

เล่นวีดีโอ 

ü  

ü  

pause() 

หยุดวิดีโอชั่วคราว 

ü  

ü 

seekTo() 

ไปยังตำแหน่ง 

ü  

ü 

setVolume() 

ตั้งระดับเสียงวิดีโอจาก 0 ถึง 1 

ü  

ü 

fullScreen() 

เปิด/ปิดโหมดเต็มหน้าจอ  

IOS ต้องส่งค่า width และ height ใหม่ไปยัง VrPlayer 

ü 

ü 

toggleVRMode() 

สลับระหว่างโหมด 360° และ VR 

ü  

ü 

onSizeChanged() 

เปลี่ยนขนาด NativeView 

ü  

 

onPause() 

กำจัดผู้เล่นเมื่อหยุดชั่วคราว 

ü  

 

onResume() 

โหลดเครื่องเล่นซ้ำ 

ü  

 

onOrientationChanged() 

เมื่อการวางแนวเปลี่ยนไป 

ü  

 

Local Files Guide (Android เท่านั้น)  

การทำงานกับวิดีโอจากที่เก็บข้อมูลนั้นยากกว่าอินเทอร์เน็ตเล็กน้อย ทำตามคำแนะนำด้านล่างเพื่อเปิดไฟล์ในเครื่องอย่างถูกต้อง 

เพิ่ม <uses-permission"/> ในไฟล์ AndroidmManifest.xml. 

<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/> 

ขออนุญาตเพื่ออ่านที่จัดเก็บข้อมูลภายนอกจากผู้ใช้ 

เรียก loadVideo()  เพื่อกำหนด videoPath ให้ถูกต้อง  

ตัวอย่าง 

example/lib/main.dart 

import 'package:flutter/material.dart'; 

import 'package:flutter/services.dart'; 

import 'package:vr_player/vr_player.dart'; 

 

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

bool _isFullScreen = false; 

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

 

@override 

void initState() { 

_animationController = 

AnimationController(vsync: this, duration: const Duration(seconds: 1)); 

_animation = Tween<double>(begin: 0, end: 1).animate(_animationController); 

_toggleShowingBar(); 

super.initState(); 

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

 

return Scaffold( 

appBar: AppBar( 

title: const Text('VR Player'), 

), 

body: GestureDetector( 

onTap: _toggleShowingBar, 

child: Stack( 

alignment: Alignment.bottomCenter, 

children: <Widget>[ 

VrPlayer( 

x: 0, 

y: 0, 

onCreated: onViewPlayerCreated, 

width: _playerWidth, 

height: _playerHeight, 

), 

Positioned( 

bottom: 0, 

left: 0, 

right: 0, 

child: FadeTransition( 

opacity: _animation, 

child: ColoredBox( 

color: Colors.black, 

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

Text( 

_currentPosition?.toString() ?? '00:00', 

style: const TextStyle(color: Colors.white), 

), 

Expanded( 

child: SliderTheme( 

data: SliderTheme.of(context).copyWith( 

activeTrackColor: Colors.amberAccent, 

inactiveTrackColor: Colors.grey, 

trackHeight: 5, 

thumbColor: Colors.white, 

thumbShape: const RoundSliderThumbShape( 

enabledThumbRadius: 8, 

), 

overlayColor: Colors.purple.withAlpha(32), 

overlayShape: const RoundSliderOverlayShape( 

overlayRadius: 14, 

), 

), 

child: Slider( 

value: _seekPosition, 

max: _intDuration?.toDouble() ?? 0, 

onChangeEnd: (value) { 

_viewPlayerController.seekTo(value.toInt()); 

}, 

onChanged: (value) { 

onChangePosition(value.toInt()); 

}, 

), 

), 

), 

Text( 

_duration?.toString() ?? '99:99', 

style: const TextStyle(color: Colors.white), 

), 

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

if (_isFullScreen) 

IconButton( 

icon: Image.asset( 

'assets/icons/cardboard.png', 

color: Colors.white, 

), 

onPressed: cardBoardPressed, 

) 

else 

Container(), 

], 

), 

), 

), 

), 

Positioned( 

height: 180, 

right: 4, 

top: MediaQuery.of(context).size.height / 4, 

child: _isVolumeSliderShown 

? RotatedBox( 

quarterTurns: 3, 

child: Slider( 

value: _currentSliderValue, 

divisions: 10, 

onChanged: onChangeVolumeSlider, 

), 

) 

: const SizedBox(), 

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

 

void onViewPlayerCreated( 

VrPlayerController controller, 

VrPlayerObserver observer, 

) { 

_viewPlayerController = controller; 

observer 

..onStateChange = onReceiveState 

..onDurationChange = onReceiveDuration 

..onPositionChange = onChangePosition 

..onFinishedChange = onReceiveEnded; 

_viewPlayerController.loadVideo( 

videoUrl: 

'https://cdn.bitmovin.com/content/assets/playhouse-vr/m3u8s/105560.m3u8', 

); 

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

 

// ignore: avoid_positional_boolean_parameters 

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

ข้อกำหนดใน pubspec.yaml 

dependencies: 

flutter: 

sdk: flutter 

cupertino_icons: ^1.0.8 

vr_player: ^0.3.0 

 

dev_dependencies: 

flutter_test: 

sdk: flutter 

 

flutter_lints: ^5.0.0 

 

flutter: 

... 

 

asset: 

assets/icons/ 

Resources 

สร้างโฟลเดอร์สำหรับเก็บภาพใช้งานภายใต้โครงงาน (ระดับเดียวกับโฟลเดอร์ lib) กำหนดเป็น 

assets/icons 

ภายในเก็บภาพไอคอน cardboard.png 

A black and white logo

AI-generated content may be incorrect., Picture 

เพิ่มเติมสำหรับแอนดรอยด์ 

เพิ่มการขออนุญาตใช้สำรองข้อมูลภายในที่ไฟล์ AndroidManifest.xml  

<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/> 

<manifest xmlns:android="http://schemas.android.com/apk/res/android"> 

  <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/> 

 

  <application 

        android:label="vr_flutter_demo" 

        android:name="${applicationName}" 

        android:icon="@mipmap/ic_launcher"> 

        <activity 

            android:name=".MainActivity" 

... 

</mainfest> 

ยินยอมการอนุญาตใช้งาน เมื่อมีการถามขนะใช้งาน 

เรียกใช้ด้วย loadVideo() ตามด้วยเส้นทางที่กำหนดด้วยพารามิเตอร์ videoPath  

VrPlayerObserver 

ใช้สำหรับดักจับการแจ้งเตือน (notification จากผู้ใช้งาน) 

ตัวสร้าง 

VrPlayerObserver.init ( int id ) 

เริ่มต้นการสมัครรับข้อมูลสตรีมเพื่อรับกิจกรรมของผู้เล่น 

คุณสมบัติ 

onDurationChange ↔ ValueChanged < int > ? 

ใช้สำหรับรับค่าระยะเวลาของวิดีโอเป็นมิลลิวินาที 

onFinishedChange(↔ ValueChanged < bool > ? 

เรียกใช้งานเมื่อวิดีโอจบลง 

onPositionChange ↔ ValueChanged < int > ? 

ใช้สำหรับรับตำแหน่งวิดีโอปัจจุบันในหน่วยมิลลิวินาที 

onStateChange ↔ ValueChanged < VrState > ? 

ใช้สำหรับรับเหตุการณ์ของผู้เล่น 

การแสดงผลประเภทการทำงานของวัตถุในขณะรันไทม์ 

วิธีการ 

cancelListeners ( ) → void 

หยุดการดักจับการอัปเดต 

noSuchMethod ( Invocation invocation ) → dynamic 

เรียกใช้เมื่อมีการเข้าถึงเมธอดหรือคุณสมบัติที่ไม่มีอยู่จริง 

toString ( ) → String 

รูปแบบสตริงที่แสดงถึงวัตถุนี้ 

ตัวดำเนินการ 

operator == ( Object other) → บูลีน 

ตัวดำเนินการความเท่ากับ 

ปฎิบัติการทดลองเพิ่มเติม 

เพิ่มการใช้งานไฟล์เป็นไฟล์ที่โหลดจากเครื่อง (loadVideo(videopath: ...) ) 

เมื่อเข้าสู่ fullscreen mode ให้ปิดองค์ประกอบอื่นทั้งหมด title bar, volume bar etc. ให้เหลือเพียงแต่หนังเพียงอย่างเดียว 