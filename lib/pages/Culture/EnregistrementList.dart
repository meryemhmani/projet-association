import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:html_unescape/html_unescape.dart';
import '../../models/Culture/EnregistrementCulturel.dart';
import '../../models/Emojis/emojis.dart';
import '../../services/CultureService.dart';
import '../../services/RadioService.dart';

class EnregistrementListPage extends StatefulWidget {
  final int culturalActivityId;

  const EnregistrementListPage({Key? key, required this.culturalActivityId})
      : super(key: key);

  @override
  _EnregistrementListPageState createState() => _EnregistrementListPageState();
}

class _EnregistrementListPageState extends State<EnregistrementListPage> {
  late Future<List<EnregistrementCulturel>> _futureEnregistrements;
  late CultureService _cultureService;
  late RadioService _radioService; // ✅ Déclaré ici
  final ScrollController _scrollController = ScrollController();

  final Set<int> _likedIndexes = {};
  final HtmlUnescape _unescape = HtmlUnescape();
  List<EmojiModel> _emojis = [];

  @override
  void initState() {
    super.initState();
    _cultureService = CultureService(const FlutterSecureStorage());
    _radioService = RadioService(const FlutterSecureStorage());

    _loadData();
    _loadEmojis();
  }

  void _loadData() {
    setState(() {
      _futureEnregistrements = _fetchEnregistrements();
    });
  }

  Future<void> _loadEmojis() async {
    try {
      final data = await _radioService.getEmojisList();
      setState(() {
        _emojis = data;
      });
    } catch (e) {
      debugPrint("Erreur chargement emojis: $e");
    }
  }

  Future<List<EnregistrementCulturel>> _fetchEnregistrements() async {
    try {
      final listJson = await _cultureService.getCulturalRecordList(
        culturalActivityId: widget.culturalActivityId,
      );
      return listJson
          .map((json) => EnregistrementCulturel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Erreur de chargement: ${e.toString()}');
    }
  }

  void _playAudio(EnregistrementCulturel record) {
    debugPrint("Lecture audio: ${record.name}");
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Lecture audio : ${record.name}")),
    );
  }

  void _showEmojiDialog(int index) async {
    if (_emojis.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Aucun emoji disponible")));
      return;
    }

    final selectedEmoji = await showDialog<EmojiModel>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choisir un emoji'),
        content: Wrap(
          spacing: 10,
          children: _emojis.map((e) {
            return GestureDetector(
              onTap: () => Navigator.pop(context, e),
              child: Semantics(
                label: "Emoji ${e.name}",
                button: true,
                child: Text(
                  _unescape.convert(e.icon),
                  style: const TextStyle(fontSize: 28),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );

    if (selectedEmoji != null) {
      setState(() {
        _likedIndexes.add(index);
      });
      debugPrint("Emoji choisi: ${selectedEmoji.name}");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Enregistrements Culturels'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: FutureBuilder<List<EnregistrementCulturel>>(
        future: _futureEnregistrements,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _buildErrorState(snapshot.error.toString());
          }
          final enregistrements = snapshot.data ?? [];
          if (enregistrements.isEmpty) return _buildEmptyState();
          return _buildRecordList(enregistrements);
        },
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 60, color: Colors.red),
          const SizedBox(height: 16),
          Text('Erreur: $error'),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            icon: const Icon(Icons.refresh),
            label: const Text('Réessayer'),
            onPressed: _loadData,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.library_music, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          const Text('Aucun enregistrement disponible'),
          const SizedBox(height: 8),
          TextButton(onPressed: _loadData, child: const Text('Actualiser')),
        ],
      ),
    );
  }

  Widget _buildRecordList(List<EnregistrementCulturel> enregistrements) {
    return RefreshIndicator(
      onRefresh: () async => _loadData(),
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(16),
        itemCount: enregistrements.length,
        itemBuilder: (context, index) =>
            _buildRecordItem(enregistrements[index], index),
      ),
    );
  }

  Widget _buildRecordItem(EnregistrementCulturel record, int index) {
    final isLiked = _likedIndexes.contains(index);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      record.name.isNotEmpty ? record.name[0] : '?',
                      style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(record.name,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      if (record.description.isNotEmpty)
                        Text(
                          record.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: Colors.grey[700]),
                        ),
                      if (record.transcription.isNotEmpty)
                        Text(
                          record.transcription,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontStyle: FontStyle.italic,
                              color: Colors.grey[600]),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  children: [
                    IconButton(
                      icon: Icon(
                        isLiked ? Icons.emoji_emotions : Icons.emoji_emotions_outlined,
                        color: isLiked ? Colors.orange : Colors.grey,
                        size: 28,
                      ),
                      onPressed: () => _showEmojiDialog(index),
                    ),
                    IconButton(
                      icon: const Icon(Icons.play_circle_fill,
                          color: Colors.green, size: 32),
                      onPressed: () => _playAudio(record),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
