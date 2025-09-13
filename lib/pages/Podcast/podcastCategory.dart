import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:carousel_slider/carousel_slider.dart';
import '../../models/Podcast/Podcast.dart';
import '../../models/Podcast/PodcastCategory.dart';
import '../../services/PodcastService.dart';
import '../../services/RadioService.dart';
import 'PodcastList.dart';

class PodcastCategoryPage extends StatefulWidget {
  const PodcastCategoryPage({super.key});

  @override
  State<PodcastCategoryPage> createState() => _PodcastCategoryPageState();
}

class _PodcastCategoryPageState extends State<PodcastCategoryPage> {
  final BroadcastService _broadcastService = BroadcastService(
    const FlutterSecureStorage(),
  );

  final RadioService _radioService = RadioService(const FlutterSecureStorage());
  int? _currentAccountId;
  bool _loadingCategories = true;
  bool _loadingPodcasts = false;
  List<Category> _categories = [];
  List<Broadcast> _podcasts = [];
  String? _errorMessage;
  int? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    _fetchCategories();
  }

  Future<void> _fetchCategories() async {
    try {
      final data = await _broadcastService.getBroadcastCategoryList();
      final categories = data
          .map<Category>((json) => Category.fromJson(json))
          .toList();

      setState(() {
        _categories = categories;
        _loadingCategories = false;
      });

      if (categories.isNotEmpty) {
        _fetchPodcasts(categories.first.id);
      }
    } catch (e) {
      setState(() {
        _loadingCategories = false;
        _errorMessage = "Erreur de chargement des catégories";
      });
    }
  }

  Future<void> _fetchPodcasts(int categoryId) async {
    setState(() {
      _loadingPodcasts = true;
      _selectedCategoryId = categoryId;
    });

    try {
      final allBroadcasts = await _broadcastService.getBroadcastList();
      final filtered = allBroadcasts
          .where((b) => b.broadcastCategoryId == categoryId)
          .toList();

      setState(() {
        _podcasts = filtered;
        _loadingPodcasts = false;
      });
    } catch (e) {
      setState(() {
        _loadingPodcasts = false;
        _errorMessage = "Erreur de chargement des podcasts";
      });
    }
  }

  Widget _buildCategoryCard(Category category) {
    return Semantics(
      label: "Catégorie ${category.name}. ${category.description}",
      button: true,
      onTapHint: "Afficher les podcasts de cette catégorie",
      child: GestureDetector(
        onTap: () => _fetchPodcasts(category.id),
        child: Container(
          width: 250,
          margin: const EdgeInsets.symmetric(horizontal: 8),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(
              colors: [Color(0xFF2196F3), Color(0xFF64B5F6)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.white.withOpacity(0.3),
                blurRadius: 6,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Semantics(
                label: "Icône de catégorie podcast",
                image: true,
                child: Icon(Icons.podcasts, size: 60, color: Colors.white),
              ),
              const SizedBox(height: 12),
              ExcludeSemantics(
                child: Text(
                  category.name,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              ExcludeSemantics(
                child: Text(
                  category.description,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white70),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPodcastList() {
    if (_loadingPodcasts) {
      return Center(
        child: Semantics(
          label: "Chargement des podcasts",
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_podcasts.isEmpty) {
      return Center(
        child: Semantics(
          label: "Aucun podcast disponible",
          child: Text(
            "Aucun podcast à afficher",
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
        ),
      );
    }

    return Semantics(
      label: "Liste des podcasts disponibles",
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _podcasts.length,
        itemBuilder: (context, index) {
          return PodcastItem(
            podcast: _podcasts[index],
            radioService: _radioService,
            currentAccountId: _currentAccountId,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _loadingCategories
          ? Center(
              child: Semantics(
                label: "Chargement des catégories",
                child: CircularProgressIndicator(),
              ),
            )
          : _errorMessage != null
          ? Center(
              child: Semantics(
                label: "Erreur : ${_errorMessage ?? ''}",
                liveRegion: true,
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            )
          : SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  Semantics(
                    label: "Carrousel des catégories de podcasts",
                    child: CarouselSlider(
                      options: CarouselOptions(
                        height: 240,
                        enlargeCenterPage: true,
                        viewportFraction: 0.6,
                        onPageChanged: (index, reason) {
                          final categoryId = _categories[index].id;
                          _fetchPodcasts(categoryId);
                        },
                      ),
                      items: _categories
                          .map((category) => _buildCategoryCard(category))
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildPodcastList(),
                ],
              ),
            ),
    );
  }
}
