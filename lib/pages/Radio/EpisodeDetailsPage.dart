import 'package:flutter/material.dart';
import '../../models/Radio/Episode.dart';
import '../../services/RadioService.dart';

class EpisodeDetailPage extends StatefulWidget {
  final RadioService radioService;
  final String episodeId; // ici on passe le slug ou id

  const EpisodeDetailPage({
    Key? key,
    required this.radioService,
    required this.episodeId,
    required Function(Widget p1) openPage,
  }) : super(key: key);

  @override
  State<EpisodeDetailPage> createState() => _EpisodeDetailPageState();
}

class _EpisodeDetailPageState extends State<EpisodeDetailPage> {
  late Future<Episode> _futureEpisode;

  @override
  void initState() {
    super.initState();
    _futureEpisode = _loadEpisodeDetail();
  }

  Future<Episode> _loadEpisodeDetail() async {
    final response = await widget.radioService.getEpisodeDetail(
      widget.episodeId,
    );

    if (response is Map && response.containsKey("episode")) {
      return Episode.fromJson(response["episode"]);
    } else {
      throw Exception("Format inattendu pour le détail de l'épisode");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Détail de l'épisode")),
      body: FutureBuilder<Episode>(
        future: _futureEpisode,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Erreur: ${snapshot.error}"));
          } else if (!snapshot.hasData) {
            return const Center(child: Text("Aucun détail disponible"));
          }

          final ep = snapshot.data!;
          return Padding(
            padding: const EdgeInsets.all(16),
            child: ListView(
              children: [
                Text(
                  ep.name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(ep.description),
                const SizedBox(height: 20),
                if (ep.tags.isNotEmpty)
                  Wrap(
                    spacing: 6,
                    children: ep.tags
                        .map((tag) => Chip(label: Text(tag.toString())))
                        .toList(),
                  ),
                const SizedBox(height: 20),
                const Text(
                  "Transcription :",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  ep.transcription.isNotEmpty
                      ? ep.transcription
                      : "Aucune transcription",
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
