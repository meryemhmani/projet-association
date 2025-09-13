import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:html_unescape/html_unescape.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../models/Radio/Reportage.dart';
import '../../models/Emojis/emojis.dart';
import '../../services/RadioService.dart';

class ReportageItem extends StatefulWidget {
  final Reportage reportage;
  final RadioService radioService;
  final int currentAccountId;

  const ReportageItem({
    Key? key,
    required this.reportage,
    required this.radioService,
    required this.currentAccountId,
  }) : super(key: key);

  @override
  State<ReportageItem> createState() => _ReportageItemState();
}

class _ReportageItemState extends State<ReportageItem> {
  EmojiModel? selectedEmoji;
  List<EmojiModel> emojis = [];
  final HtmlUnescape unescape = HtmlUnescape();
  final FlutterSecureStorage storage = const FlutterSecureStorage();
  bool emojisLoading = true;

  @override
  void initState() {
    super.initState();
    _loadEmojisAndReaction();
  }

  Future<void> _loadEmojisAndReaction() async {
    try {
      final data = await widget.radioService.getEmojisList();
      setState(() => emojis = data);

      final storageKey =
          'reportage_${widget.reportage.id}_${widget.currentAccountId}_emoji';
      final storedEmojiJson = await storage.read(key: storageKey);

      if (storedEmojiJson != null) {
        final emoji = EmojiModel.fromJson(jsonDecode(storedEmojiJson));
        if (mounted) setState(() => selectedEmoji = emoji);
      }
    } catch (e) {
      debugPrint("Erreur chargement emojis: ${e.toString()}");
    } finally {
      if (mounted) setState(() => emojisLoading = false);
    }
  }

  void _showEmojiDialog() async {
    if (emojis.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Aucun emoji disponible")),
      );
      return;
    }

    final emoji = await showDialog<EmojiModel>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          "Choisir un emoji",
          style: TextStyle(color: Colors.black),
        ),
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
      setState(() => selectedEmoji = emoji);
      await storage.write(
        key: 'reportage_${widget.reportage.id}_${widget.currentAccountId}_emoji',
        value: jsonEncode(emoji.toJson()),
      );
    }
  }

  void _playAudio() {
    debugPrint("Lecture audio du reportage ${widget.reportage.name}");
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Lecture audio : ${widget.reportage.name}")),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy');

    return Semantics(
      container: true,
      label: "Reportage ${widget.reportage.name}",
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white, // ✅ fond blanc comme Podcast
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
                  // Icône Reportage
                  Semantics(
                    label: "Icône du reportage",
                    image: true,
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.red[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.podcasts, color: Colors.red),
                    ),
                  ),
                  const SizedBox(width: 16),

                  // Infos
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildInfoLine("Titre", widget.reportage.name),
                        _buildInfoLine("Langue", widget.reportage.languageName),
                        _buildInfoLine(
                          "Date",
                          dateFormat.format(widget.reportage.publishingDate),
                        ),
                      ],
                    ),
                  ),

                  // Actions (emoji + play)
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
                              color: Colors.grey[200],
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
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Semantics(
                        label: "Bouton écouter le reportage",
                        button: true,
                        child: IconButton(
                          icon: const Icon(
                            Icons.play_circle_fill,
                            color: Colors.green,
                            size: 32,
                          ),
                          onPressed: _playAudio,
                          tooltip: "Écouter ce reportage",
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
            fontSize: isEmoji ? 20 : 14,
          ),
          maxLines: isEmoji ? null : 2,
          overflow: isEmoji ? TextOverflow.visible : TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
