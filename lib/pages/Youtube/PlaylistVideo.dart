import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../models/youtube/video_model.dart';
import '../../services/api_service.dart';

class PlaylistVideosPage extends StatefulWidget {
  final String playlistId;
  final String playlistTitle;

  const PlaylistVideosPage({
    super.key,
    required this.playlistId,
    required this.playlistTitle,
  });

  @override
  State<PlaylistVideosPage> createState() => _PlaylistVideosPageState();
}

class _PlaylistVideosPageState extends State<PlaylistVideosPage> {
  List<VideoModel> _videos = [];
  bool _isLoading = true;
  String? _error;

  // Crée l'instance d'APIService
  final APIService _apiService = APIService();

  @override
  void initState() {
    super.initState();
    _fetchVideos();
  }

  Future<void> _fetchVideos() async {
    try {
      final videos = await _apiService.fetchVideosFromPlaylist(
        playlistId: widget.playlistId,
      );
      setState(() {
        _videos = videos;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.playlistTitle)),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Text("Erreur : $_error"))
          : ListView.builder(
              itemCount: _videos.length,
              itemBuilder: (context, index) {
                final video = _videos[index];
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    leading: Image.network(
                      video.thumbnailUrl,
                      width: 100,
                      fit: BoxFit.cover,
                    ),
                    title: Text(video.title),
                    subtitle: Text(video.channelTitle),
                    onTap: () {
                      // 👉 Ici tu peux ouvrir un player YouTube si tu veux
                    },
                  ),
                );
              },
            ),
    );
  }
}
