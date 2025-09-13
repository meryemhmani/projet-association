  import 'package:flutter/material.dart';
  import 'package:intl/intl.dart';
  import 'package:html_unescape/html_unescape.dart';
  import '../../models/Podcast/Podcast.dart';
  import '../../models/Radio/Emission.dart';
  import '../../models/Emojis/emojis.dart';
  import '../../services/RadioService.dart';
  import 'package:flutter_secure_storage/flutter_secure_storage.dart';

  class PodcastItem extends StatefulWidget {
    final Broadcast podcast;
    final RadioService radioService;
    final int? currentAccountId;

    const PodcastItem({
      Key? key,
      required this.podcast,
      required this.radioService,
      required this.currentAccountId,
    }) : super(key: key);

    @override
    State<PodcastItem> createState() => _PodcastItemState();
  }

  class _PodcastItemState extends State<PodcastItem> {
    bool isLiked = false;
    EmojiModel? selectedEmoji;
    List<EmojiModel> emojis = [];
    final HtmlUnescape unescape = HtmlUnescape();

    @override
    void initState() {
      super.initState();
      _loadEmojisFromApi();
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

    void _showEmojiDialog() async {
      if (emojis.isEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Aucun emoji disponible")));
        return;
      }

      final emoji = await showDialog<EmojiModel>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text(
            'Choisir un emoji',
            style: TextStyle(color: Colors.black),
          ),
          content: Wrap(
            spacing: 10,
            children: emojis.map((e) {
              return GestureDetector(
                onTap: () => Navigator.pop(context, e),
                child: Semantics(
                  label: "Emoji ${e.name}",
                  button: true,
                  child: Text(
                    unescape.convert(e.icon),
                    style: const TextStyle(fontSize: 28),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      );

      if (emoji != null) {
        setState(() {
          selectedEmoji = emoji;
          isLiked = true;
        });
        await _saveEmojiToApi(emoji);
      }
    }

    Future<void> _saveEmojiToApi(EmojiModel emoji) async {
      if (!mounted || widget.currentAccountId == null) return;

      try {
        await widget.radioService.setReportageEmotion(
          widget.podcast.id,
          emoji.id,
          widget.currentAccountId!,
        );
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text("Réaction enregistrée")));
        }
      } catch (e) {
        debugPrint("Erreur enregistrement emoji: $e");
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Erreur enregistrement: ${e.toString()}")),
          );
        }
      }
    }

    void _playAudio() {
      debugPrint("Lecture audio du podcast ${widget.podcast.name}");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Lecture audio : ${widget.podcast.name}")),
      );
    }

    @override
    Widget build(BuildContext context) {
      return Semantics(
        container: true,
        label: "Podcast ${widget.podcast.name}",
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white, // ✅ fond blanc
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.3),
                  blurRadius: 5,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      label: "Icône du podcast",
                      image: true,
                      child: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.blue[100], // ✅ fond clair
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.podcasts, color: Colors.blue),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildInfoLine("",widget.podcast.name),
                          _buildInfoLine("",   widget.podcast.description,),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Semantics(
                          label: "Bouton pour réagir avec un emoji",
                          button: true,
                          child: GestureDetector(
                            onTap: _showEmojiDialog,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.grey[200], // ✅ clair
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: selectedEmoji != null
                                  ? Text(
                                      unescape.convert(selectedEmoji!.icon),
                                      style: const TextStyle(fontSize: 28),
                                    )
                                  : const Icon(
                                      Icons.emoji_emotions_outlined,
                                      color: Colors.grey,
                                      size: 28,
                                    ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const ExcludeSemantics(
                          child: Text(
                            "Réagir",
                            style: TextStyle(
                              color: Colors.black87,
                            ), // ✅ texte noir
                          ),
                        ),
                        const SizedBox(width: 16),
                        Semantics(
                          label: "Bouton écouter le podcast",
                          button: true,
                          child: IconButton(
                            icon: const Icon(
                              Icons.play_circle_fill,
                              color: Colors.green,
                              size: 32,
                            ),
                            onPressed: _playAudio,
                            tooltip: "Écouter ce podcast",
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }

    Widget _buildInfoLine(String label, String value, {bool isEmoji = false}) {
      return Semantics(
        label: "$label : $value",
        child: Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text(
            "$label : $value",
            style: TextStyle(
              color: isEmoji ? Colors.orange : Colors.black87,
              // ✅ noir/gris foncé
              fontSize: isEmoji ? 20 : 14,
            ),
            maxLines: isEmoji ? null : 2,
            overflow: isEmoji ? TextOverflow.visible : TextOverflow.ellipsis,
          ),
        ),
      );
    }
  }

  Widget buildPodcastList(
    List<Broadcast> items,
    RadioService radioService,
    int? currentAccountId,
  ) {
    if (items.isEmpty) {
      return Center(
        child: Semantics(
          label: "Aucun podcast à afficher",
          child: Text(
            "Aucun podcast à afficher",
            style: TextStyle(
              color: Colors.black54,
              fontSize: 16,
            ), // ✅ texte gris/noir
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      itemBuilder: (context, index) => PodcastItem(
        podcast: items[index],
        radioService: radioService,
        currentAccountId: currentAccountId,
      ),
    );
  }
