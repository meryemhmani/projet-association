import 'dart:async';

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

class FloatingPlayer extends StatefulWidget {
  final dynamic item;
  final VoidCallback? onClose;
  final ValueChanged<bool>? onPlayStateChanged;
  final bool autoplay;

  const FloatingPlayer({
    Key? key,
    required this.item,
    this.onClose,
    this.onPlayStateChanged,
    this.autoplay = true,
  }) : super(key: key);

  @override
  State<FloatingPlayer> createState() => _FloatingPlayerState();
}

class _FloatingPlayerState extends State<FloatingPlayer> {
  bool isExpanded = false;
  late AudioPlayer _audioPlayer;
  bool isPlaying = false;
  Duration _currentPosition = Duration.zero;
  Duration _totalDuration = Duration.zero;

  StreamSubscription<Duration>? _posSub;
  StreamSubscription<Duration?>? _durSub;
  StreamSubscription<PlayerState>? _stateSub;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _wireStreams();
    _loadAudio();
  }

  void _wireStreams() {
    _posSub = _audioPlayer.positionStream.listen((position) {
      if (!mounted) return;
      setState(() => _currentPosition = position);
    });

    _durSub = _audioPlayer.durationStream.listen((duration) {
      if (!mounted) return;
      if (duration != null) setState(() => _totalDuration = duration);
    });

    _stateSub = _audioPlayer.playerStateStream.listen((state) {
      if (!mounted) return;
      final playing = state.playing;
      setState(() => isPlaying = playing);
      widget.onPlayStateChanged?.call(playing);
    });
  }

  String _readString(dynamic obj, String key, [String fallback = '']) {
    try {
      final v = obj?.toJson?.call()[key] ??
          obj?[key] ??
          obj?.get?.call(key) ??
          obj?.toMap?.call()[key];
      if (v is String && v.trim().isNotEmpty) return v.trim();
    } catch (_) {}
    try {
      final value = obj is Map<String, dynamic> ? obj[key] : null;
      if (value is String && value.trim().isNotEmpty) return value.trim();
    } catch (_) {}
    return fallback;
  }

  String get _title {
    try {
      return widget.item.name ?? _readString(widget.item, 'name', 'Sans nom');
    } catch (_) {
      return _readString(widget.item, 'name', 'Sans nom');
    }
  }

  String get _subtitle {
    try {
      return widget.item.description ??
          _readString(widget.item, 'description', '');
    } catch (_) {
      return _readString(widget.item, 'description', '');
    }
  }

  String? _resolveAudioField() {
    for (final k in const [
      'audioUrl',
      'audio',
      'url',
      'fileUrl',
      'mediaUrl',
      'path',
      'file',
      'audioPath',
    ]) {
      final v = _readString(widget.item, k, '');
      if (v.isNotEmpty) return v;
    }
    return null;
  }

  Future<void> _loadAudio() async {
    try {
      final src = _resolveAudioField();
      if (src != null &&
          (src.startsWith('http://') || src.startsWith('https://'))) {
        await _audioPlayer.setUrl(src);
      } else if (src != null && src.isNotEmpty) {
        await _audioPlayer.setAsset(src);
      } else {
        await _audioPlayer.setAsset('/audio/audio1.mp3');
      }
      if (widget.autoplay) {
        unawaited(_audioPlayer.play());
      }
    } catch (e) {
      debugPrint('Erreur chargement audio : $e');
    }
  }

  void _togglePlayPause() {
    if (_audioPlayer.playing) {
      _audioPlayer.pause();
    } else {
      _audioPlayer.play();
    }
  }

  @override
  void dispose() {
    _posSub?.cancel();
    _durSub?.cancel();
    _stateSub?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  String _format(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final double miniHeight = 70;
    final double maxHeight = MediaQuery.of(context).size.height * 0.7;

    final maxMs = _totalDuration.inMilliseconds > 0
        ? _totalDuration.inMilliseconds.toDouble()
        : 1.0;
    final currentMs = _currentPosition.inMilliseconds
        .clamp(0, maxMs.toInt())
        .toDouble();

    return Stack(
      children: [
        if (isExpanded)
          Positioned.fill(
            child: GestureDetector(
              onTap: () => setState(() => isExpanded = false),
              child: Container(color: Colors.black.withOpacity(0.3)),
            ),
          ),
        AnimatedPositioned(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          bottom: 0,
          left: 0,
          right: 0,
          height: isExpanded ? maxHeight : miniHeight,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              color: isExpanded ? Colors.deepPurple[700] : Colors.grey[900],
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.6),
                  blurRadius: 10,
                  spreadRadius: 2,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            padding: const EdgeInsets.all(15),
            child: isExpanded
                ? _buildExpandedContent(maxHeight, currentMs, maxMs)
                : _buildMinimizedContent(),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: isExpanded ? (maxHeight - 12) : (miniHeight - 12),
          child: GestureDetector(
            onTap: () => setState(() => isExpanded = !isExpanded),
            child: Center(
              child: Container(
                width: 48,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white54,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildExpandedContent(
      double maxHeight,
      double currentMs,
      double maxMs,
      ) {
    return Column(
      children: [
        Align(
          alignment: Alignment.topRight,
          child: Semantics(
            button: true,
            label: 'Fermer le lecteur audio',
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () => widget.onClose != null
                  ? widget.onClose!()
                  : setState(() => isExpanded = false),
            ),
          ),
        ),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Semantics(
                label: 'Titre de la piste',
                child: Text(
                  _title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 8),
              Semantics(
                label: 'Description',
                child: Text(
                  _subtitle,
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.grey[700],
                  borderRadius: BorderRadius.circular(100),
                ),
                child: const Center(
                  child: Icon(Icons.audiotrack, size: 56, color: Colors.white),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Semantics(
                    label: 'Position actuelle',
                    child: Text(
                      _format(_currentPosition),
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ),
                  Semantics(
                    label: 'Durée totale',
                    child: Text(
                      _format(_totalDuration),
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ),
                ],
              ),
              Slider(
                value: currentMs,
                max: maxMs,
                onChanged: (value) {
                  _audioPlayer.seek(Duration(milliseconds: value.toInt()));
                },
                activeColor: Colors.white,
                inactiveColor: Colors.white54,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Semantics(
                    button: true,
                    label: 'Reculer de 10 secondes',
                    child: IconButton(
                      icon: const Icon(
                        Icons.replay_10,
                        color: Colors.white,
                        size: 32,
                      ),
                      onPressed: () async {
                        final newPos =
                            _currentPosition - const Duration(seconds: 10);
                        await _audioPlayer.seek(
                          newPos < Duration.zero ? Duration.zero : newPos,
                        );
                      },
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: isPlaying ? 'Mettre en pause' : 'Lire',
                    child: IconButton(
                      icon: Icon(
                        isPlaying
                            ? Icons.pause_circle_filled
                            : Icons.play_circle_fill,
                        color: Colors.white,
                        size: 64,
                      ),
                      onPressed: _togglePlayPause,
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: 'Avancer de 10 secondes',
                    child: IconButton(
                      icon: const Icon(
                        Icons.forward_10,
                        color: Colors.white,
                        size: 32,
                      ),
                      onPressed: () async {
                        final newPos =
                            _currentPosition + const Duration(seconds: 10);
                        final cap = _totalDuration;
                        await _audioPlayer.seek(newPos > cap ? cap : newPos);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMinimizedContent() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                _subtitle,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        Semantics(
          button: true,
          label: isPlaying ? 'Mettre en pause' : 'Lire',
          child: IconButton(
            icon: Icon(
              isPlaying ? Icons.pause : Icons.play_arrow,
              color: Colors.white,
              size: 30,
            ),
            onPressed: _togglePlayPause,
          ),
        ),
        Semantics(
          button: true,
          label: 'Fermer le lecteur audio',
          child: IconButton(
            icon: const Icon(Icons.close, color: Colors.white, size: 20),
            onPressed: widget.onClose,
          ),
        ),
      ],
    );
  }
}