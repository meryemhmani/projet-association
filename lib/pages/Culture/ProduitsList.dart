import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:html_unescape/html_unescape.dart';
import '../../models/Culture/ProduitCulturel.dart';
import '../../models/Emojis/emojis.dart';
import '../../services/CultureService.dart';
import '../../services/RadioService.dart';

class ProduitCulturelListPage extends StatefulWidget {
  final int culturalProjectId;

  const ProduitCulturelListPage({
    Key? key,
    required this.culturalProjectId,
  }) : super(key: key);

  @override
  _ProduitCulturelListPageState createState() => _ProduitCulturelListPageState();
}

class _ProduitCulturelListPageState extends State<ProduitCulturelListPage> {
  final CultureService _cultureService = CultureService(const FlutterSecureStorage());
  late RadioService _radioService;

  late Future<List<ProduitCulturel>> _produitsFuture;
  final HtmlUnescape _unescape = HtmlUnescape();
  List<EmojiModel> _emojis = [];
  final Set<int> _likedIndexes = {};

  @override
  void initState() {
    super.initState();
    _radioService = RadioService(const FlutterSecureStorage());
    _loadProduits();
    _loadEmojis();
  }

  void _loadProduits() {
    setState(() {
      _produitsFuture = _cultureService.getProduitsByCulturalProject(widget.culturalProjectId);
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

  void _playAudio(ProduitCulturel produit) {
    debugPrint("Lecture audio: ${produit.name}");
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Lecture audio : ${produit.name}")),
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
      // Ici tu peux appeler ton API pour enregistrer la réaction
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Produits Culturels du Projet"),
        backgroundColor: Colors.white,
      ),
      body: FutureBuilder<List<ProduitCulturel>>(
        future: _produitsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Erreur de chargement des données"),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: _loadProduits,
                    child: const Text("Réessayer"),
                  ),
                ],
              ),
            );
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text("Aucun produit culturel trouvé pour ce projet"),
            );
          }

          final produits = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: produits.length,
            itemBuilder: (context, index) {
              final produit = produits[index];
              final isLiked = _likedIndexes.contains(index);
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 6),
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: Colors.deepPurple.shade50,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            produit.name.isNotEmpty ? produit.name[0] : '?',
                            style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.deepPurple),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(produit.name,
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold)),
                            if (produit.description.isNotEmpty)
                              Text(
                                produit.description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: Colors.grey[700]),
                              ),
                            if (produit.transcription.isNotEmpty)
                              Text(
                                produit.transcription,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontStyle: FontStyle.italic, color: Colors.grey),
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
                            onPressed: () => _playAudio(produit),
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
