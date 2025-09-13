import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:html_unescape/html_unescape.dart';

import '../../models/Culture/ProduitCulturel.dart';
import '../../models/Culture/EnregistrementCulturel.dart';
import '../../models/Emojis/emojis.dart';
import '../../services/RadioService.dart';
import '../../services/CultureService.dart';
import 'CulturalActivity.dart';
import 'CulturalProjet.dart';
import 'PlayerPage.dart';

class CulturePage extends StatefulWidget {
  const CulturePage({super.key});

  @override
  State<CulturePage> createState() => _CulturePageState();
}

class _CulturePageState extends State<CulturePage> {
  int _currentIndex = 0;
  bool showCarousel = true;
  dynamic _currentPlayerItem; // item joué par le player overlay
  bool _isPlayerPlaying = false; // état remonté depuis le player

  final CultureService cultureService = CultureService(
    const FlutterSecureStorage(),
  );
  final RadioService radioService = RadioService(const FlutterSecureStorage());

  bool loading = false;
  List<EnregistrementCulturel> activityRecords = [];
  List<ProduitCulturel> projectProducts = [];
  List<EmojiModel> emojis = [];
  final HtmlUnescape unescape = HtmlUnescape();

  // Conserver le choix d'emoji par ligne (index)
  final Map<int, EmojiModel?> _selectedEmojisByIndex = {};

  @override
  void initState() {
    super.initState();
    _loadItems();
    _loadEmojisFromApi();
  }

  Future<void> _loadItems() async {
    setState(() => loading = true);
    try {
      final recordsJson = await cultureService.getCulturalRecordList();
      final products = await cultureService.getCulturalProductList();
      setState(() {
        activityRecords = (recordsJson as List)
            .map((e) => EnregistrementCulturel.fromJson(e))
            .toList();
        projectProducts = products;
      });
    } catch (e) {
      debugPrint("Erreur chargement : $e");
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _loadEmojisFromApi() async {
    try {
      final data = await radioService.getEmojisList();
      if (!mounted) return;
      setState(() {
        emojis = data;
      });
    } catch (e) {
      debugPrint("Erreur chargement emojis: $e");
    }
  }

  Future<void> _showEmojiDialog(Function(EmojiModel) onEmojiSelected) async {
    if (emojis.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Aucun emoji disponible")));
      return;
    }
    final emoji = await showDialog<EmojiModel>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Choisir un emoji"),
        content: SizedBox(
          width: double.maxFinite,
          child: GridView.builder(
            shrinkWrap: true,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 6,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: emojis.length,
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () => Navigator.pop(context, emojis[index]),
                child: Semantics(
                  button: true,
                  label:
                      "Sélectionner emoji ${unescape.convert(emojis[index].icon)}",
                  child: Text(
                    unescape.convert(emojis[index].icon),
                    style: const TextStyle(fontSize: 28),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
    if (emoji != null) onEmojiSelected(emoji);
  }

  Widget _buildItemList(String title, List<dynamic> items, bool isProject) {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Semantics(
          label: "Aucun $title trouvé",
          child: Text(
            "Aucun $title trouvé.",
            style: const TextStyle(fontSize: 16),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Semantics(
            header: true,
            label: "$title disponibles",
            child: Text(
              "$title disponibles",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final selectedEmoji = _selectedEmojisByIndex[index];
              final name = (item.name ?? item.title ?? '').toString();
              final description = (item.description ?? item.subtitle ?? '')
                  .toString();

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Semantics(
                  container: true,
                  label:
                      "$name, $description, ${isProject ? 'Produit culturel' : 'Activité culturelle'}",
                  child: ListTile(
                    leading: Icon(
                      isProject ? Icons.shopping_bag : Icons.mic,
                      color: isProject ? Colors.orange : Colors.blue,
                    ),
                    title: Text(name.isEmpty ? 'Sans nom' : name),
                    subtitle: Text(description),
                    trailing: Wrap(
                      spacing: 10,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Semantics(
                          button: true,
                          label: 'Lire $name',
                          child: IconButton(
                            icon: Icon(
                              _currentPlayerItem == item && _isPlayerPlaying
                                  ? Icons.pause_circle
                                  : Icons.play_circle_fill,
                              color: Colors.green,
                            ),
                            onPressed: () {
                              setState(() {
                                _currentPlayerItem = item;
                                // Player s'affichera et auto-play (voir FloatingPlayer.autoplay)
                              });
                            },
                          ),
                        ),
                        Semantics(
                          button: true,
                          label: 'Réagir avec un emoji',
                          child: GestureDetector(
                            onTap: () => _showEmojiDialog((emoji) {
                              setState(() {
                                _selectedEmojisByIndex[index] = emoji;
                              });
                            }),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: selectedEmoji != null
                                  ? Text(
                                      unescape.convert(selectedEmoji.icon),
                                      style: const TextStyle(fontSize: 22),
                                    )
                                  : const Icon(
                                      Icons.emoji_emotions_outlined,
                                      color: Colors.grey,
                                    ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildGradientCard({
    required String title,
    required String description,
    required String buttonLabel,
    required IconData icon,
    required VoidCallback onTap,
    required List<Color> gradientColors,
  }) {
    return Semantics(
      container: true,
      label: '$title. $description',
      hint: 'Appuyer pour $buttonLabel',
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: gradientColors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: gradientColors.last.withOpacity(0.4),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.2),
                  ),
                  padding: const EdgeInsets.all(24),
                  child: Icon(icon, size: 80, color: Colors.white),
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  description,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, color: Colors.white70),
                ),
                const SizedBox(height: 12),
                Semantics(
                  button: true,
                  label: buttonLabel,
                  child: ElevatedButton.icon(
                    onPressed: onTap,
                    icon: const Icon(Icons.arrow_forward, color: Colors.blue),
                    label: Text(buttonLabel),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.blue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: showCarousel
          ? null
          : AppBar(
              leading: Semantics(
                button: true,
                label: 'Retour',
                hint: 'Revenir à la vue principale',
                child: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () {
                    setState(() {
                      showCarousel = true;
                    });
                  },
                ),
              ),
              title: Text(
                _currentIndex == 0
                    ? 'Activités culturelles'
                    : 'Projets culturels',
              ),
            ),
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                if (showCarousel)
                  CarouselSlider(
                    items: [
                      _buildGradientCard(
                        title: 'Activité culturelle',
                        description:
                            'Découvrez et gérez les activités culturelles organisées.',
                        buttonLabel: 'Voir activités',
                        icon: Icons.event,
                        gradientColors: [
                          Colors.blue.shade400,
                          Colors.blue.shade200,
                        ],
                        onTap: () {
                          setState(() {
                            _currentIndex = 0;
                            showCarousel = false;
                          });
                        },
                      ),
                      _buildGradientCard(
                        title: 'Projet culturel',
                        description:
                            'Explorez et administrez les projets culturels.',
                        buttonLabel: 'Voir projets',
                        icon: Icons.work,
                        gradientColors: [
                          Colors.orange.shade400,
                          Colors.orange.shade200,
                        ],
                        onTap: () {
                          setState(() {
                            _currentIndex = 1;
                            showCarousel = false;
                          });
                        },
                      ),
                    ],
                    options: CarouselOptions(
                      height: 350,
                      enlargeCenterPage: true,
                       onPageChanged: (index, reason) =>
                          setState(() => _currentIndex = index),
                    ),
                  ),
                if (showCarousel) const SizedBox(height: 20),
                Expanded(
                  child: showCarousel
                      ? _buildItemList(
                          _currentIndex == 0 ? "Enregistrements" : "Produits",
                          _currentIndex == 0
                              ? activityRecords
                              : projectProducts,
                          _currentIndex == 1,
                        )
                      : (_currentIndex == 0
                            ? ActiviteCulturellePage()
                            : ProjetCulturelPage()),
                ),
              ],
            ),

            // Overlay FloatingPlayer
            if (_currentPlayerItem != null)
              FloatingPlayer(
                item: _currentPlayerItem,
                autoplay: true,
                onPlayStateChanged: (playing) {
                  if (!mounted) return;
                  setState(() => _isPlayerPlaying = playing);
                },
                onClose: () {
                  if (!mounted) return;
                  setState(() {
                    _currentPlayerItem = null;
                    _isPlayerPlaying = false;
                  });
                },
              ),
          ],
        ),
      ),
    );
  }
}
