import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

void main() {
  runApp(SpotifyApp());
}

class SpotifyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mini Spotify',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.green),
      home: SpotifyHomePage(),
    );
  }
}

class SpotifyHomePage extends StatefulWidget {
  @override
  _SpotifyHomePageState createState() => _SpotifyHomePageState();
}

class _SpotifyHomePageState extends State<SpotifyHomePage> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool isPlaying = false;
  int currentIndex = 0;
  Duration currentPosition = Duration.zero;
  Duration totalDuration = Duration.zero;

  final List<Map<String, String>> songs = [
    {"title": "Allantha", "file": "audio/allantha.mp3", "image": "assets/image/img1.jpg"},
    {"title": "Amma", "file": "audio/amma.mp3", "image": "assets/image/amma.png"},
    {"title": "Amma 2", "file": "audio/amma2.mp3", "image": "assets/image/Amma2.png"},
    {"title": "BGM", "file": "audio/bgm.mp3", "image": "assets/image/img3.jpg"},
    {"title": "Birthday", "file": "audio/birthday.mp3", "image": "assets/image/img4.jpg"},
    {"title": "Chinnari", "file": "audio/Chinnari.mp3", "image": "assets/image/chinnari.png"},
    {"title": "Guitar", "file": "audio/guitar.mp3", "image": "assets/image/img5.jpg"},
    {"title": "Hero Entry", "file": "audio/heroentry.mp3", "image": "assets/image/img6.jpg"},
    {"title": "Hopeful", "file": "audio/hopeful.mp3", "image": "assets/image/img7.jpg"},
    {"title": "Kanapadava", "file": "audio/Kanapadava.mp3", "image": "assets/image/kanapadava.png"},
    {"title": "Love", "file": "audio/love.mp3", "image": "assets/image/img8.jpg"},
    {"title": "Monna Kanipinchavu", "file": "audio/MonnaKanipinchavu.mp3", "image": "assets/image/img9.png"},
    {"title": "Naalone Pongenu", "file": "audio/naalonepongenu.mp3", "image": "assets/image/img1.jpg"},
    {"title": "Nanna 1", "file": "audio/nanna1.mp3", "image": "assets/image/nanna1.png"},
    {"title": "Nanna 2", "file": "audio/nanna2.mp3", "image": "assets/image/nanna2.png"},
    {"title": "Saradaga Kasepaina", "file": "audio/SaradagaKasepaina.mp3", "image": "assets/image/saradagakasepaina.png"},
    {"title": "Teriyadaa", "file": "audio/teriyadaa.mp3", "image": "assets/image/img7.jpg"},
    {"title": "Thriller", "file": "audio/thriller.mp3", "image": "assets/image/img3.jpg"},
    {"title": "Zarazara", "file": "audio/zarazara.mp3", "image": "assets/image/img4.jpg"},
  ];

  @override
  void initState() {
    super.initState();

    _audioPlayer.onPlayerComplete.listen((_) {
      _nextSong();
    });

    _audioPlayer.onDurationChanged.listen((duration) {
      setState(() {
        totalDuration = duration;
      });
    });

    _audioPlayer.onPositionChanged.listen((position) {
      setState(() {
        currentPosition = position;
      });
    });
  }

  void _playAudio() async {
    await _audioPlayer.play(AssetSource(songs[currentIndex]['file']!));
    setState(() => isPlaying = true);
  }

  void _stopAudio() async {
    await _audioPlayer.stop();
    setState(() => isPlaying = false);
  }

  void _nextSong() async {
    setState(() {
      currentIndex = (currentIndex + 1) % songs.length;
    });
    _playAudio();
  }

  void _previousSong() async {
    setState(() {
      currentIndex = (currentIndex - 1 + songs.length) % songs.length;
    });
    _playAudio();
  }

  void _seekAudio(double value) {
    final position = Duration(seconds: value.toInt());
    _audioPlayer.seek(position);
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    return "${twoDigits(duration.inMinutes)}:${twoDigits(duration.inSeconds.remainder(60))}";
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentSong = songs[currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: Image.asset("assets/image/spotify.png", height: 40),
        centerTitle: true,
        backgroundColor: Colors.black,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: songs.length,
              itemBuilder: (context, index) {
                return ListTile(
                  leading: Image.asset(songs[index]['image']!, width: 50, fit: BoxFit.cover),
                  title: Text(songs[index]['title']!),
                  onTap: () {
                    setState(() {
                      currentIndex = index;
                    });
                    _playAudio();
                  },
                );
              },
            ),
          ),

          Container(
            color: Colors.black87,
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    currentSong['image']!,
                    height: 150,
                    fit: BoxFit.cover,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  currentSong['title']!,
                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                ),

                Slider(
                  activeColor: Colors.green,
                  inactiveColor: Colors.grey,
                  min: 0,
                  max: totalDuration.inSeconds.toDouble(),
                  value: currentPosition.inSeconds.toDouble().clamp(0, totalDuration.inSeconds.toDouble()),
                  onChanged: (value) => _seekAudio(value),
                ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_formatDuration(currentPosition), style: TextStyle(color: Colors.white)),
                    Text(_formatDuration(totalDuration), style: TextStyle(color: Colors.white)),
                  ],
                ),

                SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton(
                      onPressed: _previousSong,
                      child: Text("Prev"),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    ),
                    ElevatedButton(
                      onPressed: _playAudio,
                      child: Text("Start"),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    ),
                    ElevatedButton(
                      onPressed: _stopAudio,
                      child: Text("Stop"),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    ),
                    ElevatedButton(
                      onPressed: _nextSong,
                      child: Text("Next"),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
