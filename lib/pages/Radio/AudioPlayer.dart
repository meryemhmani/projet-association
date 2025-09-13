import 'package:flutter/material.dart';

class MyAudioPlayerScreen extends StatefulWidget {
  final String title;
  final String artist;
  final String albumArt;

  const MyAudioPlayerScreen({
    Key? key,
    required this.title,
    required this.artist,
    required this.albumArt,
  }) : super(key: key);

  @override
  State<MyAudioPlayerScreen> createState() => _MyAudioPlayerScreenState();
}

class _MyAudioPlayerScreenState extends State<MyAudioPlayerScreen> {
  double _progress = 0.0;
  bool _isPlaying = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF06292),
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: const Color(0xFFF06292),
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Pochette
          ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Image.asset(
              widget.albumArt,
              width: MediaQuery.of(context).size.width * 0.7,
              height: MediaQuery.of(context).size.width * 0.7,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 30),

          // Titre & artiste
          Text(
            widget.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            widget.artist,
            style: const TextStyle(color: Colors.white70, fontSize: 18),
          ),
          const SizedBox(height: 20),

          // Slider
          Slider(
            value: _progress,
            min: 0,
            max: 100,
            onChanged: (v) => setState(() => _progress = v),
            activeColor: Colors.white,
            inactiveColor: Colors.white30,
          ),
          const SizedBox(height: 10),

          // Boutons
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(
                  Icons.replay_10,
                  color: Colors.white,
                  size: 36,
                ),
                onPressed: () {},
              ),
              IconButton(
                icon: Icon(
                  _isPlaying ? Icons.pause_circle : Icons.play_circle,
                  color: Colors.white,
                  size: 72,
                ),
                onPressed: () {
                  setState(() => _isPlaying = !_isPlaying);
                },
              ),
              IconButton(
                icon: const Icon(
                  Icons.forward_30,
                  color: Colors.white,
                  size: 36,
                ),
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }
}
