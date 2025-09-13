import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../models/youtube/playlist_model.dart';
import '../../services/api_service.dart';

class PlaylistsScreen extends StatelessWidget {
  final String channelId;

  const PlaylistsScreen({super.key, required this.channelId});

  @override
  Widget build(BuildContext context) {
    // Crée l'instance d'APIService
    final APIService apiService = APIService();

    return Scaffold(
      appBar: AppBar(title: const Text("Playlists de la chaîne")),
      body: FutureBuilder<List<PlaylistModel>>(
        future: apiService.fetchPlaylists(channelId: channelId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Erreur : ${snapshot.error}"));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Aucune playlist trouvée"));
          }

          final playlists = snapshot.data!;
          return ListView.builder(
            itemCount: playlists.length,
            itemBuilder: (context, index) {
              final playlist = playlists[index];
              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  leading: Image.network(
                    playlist.thumbnailUrl,
                    width: 100,
                    fit: BoxFit.cover,
                  ),
                  title: Text(playlist.title),
                  subtitle: Text("${playlist.itemCount} vidéos"),
                  onTap: () {
                    // 👉 Ici tu peux naviguer vers une page qui affiche
                    // fetchVideosFromPlaylist(playlist.id)
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
