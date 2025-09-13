import 'package:flutter/material.dart';
import 'package:html_unescape/html_unescape.dart';
import '../../models/Radio/Episode.dart';
import '../../models/Emojis/emojis.dart';
import '../../services/RadioService.dart';

class EpisodesPage extends StatefulWidget {
  final RadioService radioService;
  final int seasonId;
  final int? currentAccountId;

  const EpisodesPage({
    Key? key,
    required this.radioService,
    required this.seasonId,
    required this.currentAccountId,
  }) : super(key: key);

  @override
  State<EpisodesPage> createState() => _EpisodesPageState();
}

class _EpisodesPageState extends State<EpisodesPage> {
  late Future<List<Episode>> _futureEpisodes;
  List<EmojiModel> emojis = [];
  final HtmlUnescape unescape = HtmlUnescape();
  Map<int, EmojiModel?> episodeEmojis = {};

  @override
  void initState() {
    super.initState();
    _loadEpisodes();
    _loadEmojisFromApi();
  }

  void _loadEpisodes() {
    _futureEpisodes = widget.radioService
        .getEpisodeList(seasonId: widget.seasonId)
        .then((response) {
      if (response is List<Episode>) return response;
      if (response is Map && response['items'] is List) {
        return (response['items'] as List)
            .map((json) => Episode.fromJson(json))
            .toList();
      }
      return [];
    });
  }

  Future<void> _loadEmojisFromApi() async {
    try {
      final data = await widget.radioService.getEmojisList();
      setState(() {
        emojis = data;
      });
    } catch (e) {
      debugPrint("Erreur chargement emojis: $e");
    }
  }

  void _playAudio(Episode episode) {
    debugPrint("Lecture audio de l'épisode ${episode.name}");
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Lecture audio : ${episode.name}")),
    );
  }

  void _showEmojiDialog(Episode episode) async {
    if (emojis.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Aucun emoji disponible")),
      );
      return;
    }

    final emoji = await showDialog<EmojiModel>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Choisir un emoji"),
        content: Wrap(
          spacing: 10,
          children: emojis.map((e) {
            return GestureDetector(
              onTap: () => Navigator.pop(context, e),
              child: Text(
                unescape.convert(e.icon),
                style: const TextStyle(fontSize: 28),
              ),
            );
          }).toList(),
        ),
      ),
    );

    if (emoji != null) {
      setState(() {
        episodeEmojis[episode.id] = emoji;
      });

      if (widget.currentAccountId != null) {
        try {
          await widget.radioService.setReportageEmotion(
            episode.id,
            emoji.id,
            widget.currentAccountId!,
          );
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Réaction enregistrée")),
          );
        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Erreur enregistrement: $e")),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Épisodes - Saison ${widget.seasonId}'),
      ),
      body: FutureBuilder<List<Episode>>(
        future: _futureEpisodes,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Erreur: ${snapshot.error}"));
          }

          final episodes = snapshot.data ?? [];
          if (episodes.isEmpty) {
            return const Center(child: Text("Aucun épisode disponible"));
          }

          return ListView.builder(
            itemCount: episodes.length,
            itemBuilder: (context, index) {
              final episode = episodes[index];
              final emoji = episodeEmojis[episode.id];

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.3),
                        blurRadius: 5,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Icône épisode
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.blue[100],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.library_music, color: Colors.blue),
                      ),
                      const SizedBox(width: 16),

                      // Infos
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              episode.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              episode.description.isNotEmpty
                                  ? episode.description
                                  : "Pas de description",
                              style: const TextStyle(color: Colors.black54),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),

                      // Actions (emoji + play)
                      const SizedBox(width: 12),
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () => _showEmojiDialog(episode),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.grey[200],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: emoji != null
                                  ? Text(
                                unescape.convert(emoji.icon),
                                style: const TextStyle(fontSize: 28),
                              )
                                  : const Icon(
                                Icons.emoji_emotions_outlined,
                                color: Colors.grey,
                                size: 28,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(
                              Icons.play_circle_fill,
                              color: Colors.green,
                              size: 32,
                            ),
                            onPressed: () => _playAudio(episode),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
