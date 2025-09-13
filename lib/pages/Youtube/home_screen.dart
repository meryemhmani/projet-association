import 'package:flutter/material.dart';
import 'package:radioweb/pages/Youtube/video_screen.dart';
import '../../models/youtube/video_model.dart';
import '../../models/youtube/channel_model.dart';
import '../../services/api_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isLoading = false;
  final APIService _apiService = APIService();

  // ✅ Liste des chaînes
  final List<String> popularMusicChannels = [
    'UC2pmfLm7iq6Ov1UwYrWYkZA', // VEVO
    'UCqkDIddc5HD9gTQ9fzHsSMg', // Warner Music France
    'UC6Dy0rQ6zDnQuHQ1EeErGUA', // Sony Music France
    'UC9CoOnJkIBMdeijd9qYoT_g', // Universal Music France
    'UCsV4Dn6aBISN22ckrL2W_Hw', // NRJ Hits
    'UC9b1Wm2G0bVbNkE0xfcC_9g', // Skyrock
    'UC9CoOnJkIBMdeijd9qYoT_g', // Fun Radio
    'UCYJdpn59Sd7sF2yhgQ4lwVw', // Virgin Radio
  ];

  // ✅ Liste fusionnée de vidéos
  List<VideoModel> _allVideos = [];

  @override
  void initState() {
    super.initState();
    _initChannels();
  }

  Future<void> _initChannels() async {
    setState(() => _isLoading = true);

    try {
      List<VideoModel> videos = [];

      for (String channelId in popularMusicChannels) {
        try {
          Channel? channel = await _apiService.fetchChannel(
            channelId: channelId,
          );

          // Vérifier si le channel et ses vidéos ne sont pas null
          if (channel != null &&
              channel.videos != null &&
              channel.videos!.isNotEmpty) {
            videos.addAll(channel.videos!);
          } else {
            debugPrint("Aucune vidéo trouvée pour la chaîne: $channelId");
          }
        } catch (e) {
          debugPrint("Erreur pour la chaîne $channelId: $e");
          // Continuer avec les autres chaînes même si une échoue
        }
      }

      setState(() {
        _allVideos = videos;
      });
    } catch (e) {
      debugPrint("Erreur générale récupération chaines : $e");
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Erreur: ${e.toString()}")));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Widget _buildVideo(VideoModel video) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => VideoScreen(id: video.id)),
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
        height: 120.0,
        child: Row(
          children: [
            Image.network(
              video.thumbnailUrl,
              width: 150,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 150,
                  color: Colors.grey[300],
                  child: const Icon(Icons.error_outline, color: Colors.red),
                );
              },
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                video.title,
                style: const TextStyle(fontSize: 16, color: Colors.black),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Popular Music Channels')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Popular Music Channels')),
      body: _allVideos.isEmpty
          ? const Center(child: Text("Aucune vidéo trouvée"))
          : ListView.builder(
              itemCount: _allVideos.length,
              itemBuilder: (context, index) {
                return _buildVideo(_allVideos[index]);
              },
            ),
    );
  }
}
