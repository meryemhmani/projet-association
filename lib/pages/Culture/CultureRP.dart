import 'package:flutter/material.dart';
import '../../services/CultureService.dart';
import '../../models/Culture/ProduitCulturel.dart';

class CulturalItemsPage extends StatefulWidget {
  final CultureService cultureService;
  final dynamic parent; // Projet ou Activité
  final bool isProject;

  const CulturalItemsPage({
    Key? key,
    required this.cultureService,
    required this.parent,
    required this.isProject,
  }) : super(key: key);

  @override
  State<CulturalItemsPage> createState() => _CulturalItemsPageState();
}

class _CulturalItemsPageState extends State<CulturalItemsPage> {
  List<dynamic> items = [];
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    try {
      if (widget.isProject) {
        // Charger les produits d’un projet
        final projectId = widget.parent['cultural_project_id'];
        final produits = await widget.cultureService
            .getProduitsByCulturalProject(projectId);
        setState(() {
          items = produits;
          isLoading = false;
        });
      } else {
        // Charger les enregistrements d’une activité
        final activityId = widget.parent['cultural_activity_id'];
        final records = await widget.cultureService.getCulturalRecordList(
          culturalActivityId: activityId,
        );
        setState(() {
          items = records;
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        error = "Erreur lors du chargement : $e";
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.isProject
        ? "Produits disponibles"
        : "Enregistrements disponibles";

    return Scaffold(
      backgroundColor: const Color(0xFF1C1C2E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E2E3E),
        title: Text(title),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : error != null
          ? Center(
              child: Text(error!, style: const TextStyle(color: Colors.red)),
            )
          : items.isEmpty
          ? Center(
              child: Text(
                "Aucun élément trouvé",
                style: const TextStyle(color: Colors.white70),
              ),
            )
          : ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return ListTile(
                  leading: Icon(
                    widget.isProject ? Icons.shopping_bag : Icons.mic,
                    color: Colors.orangeAccent,
                  ),
                  title: Text(
                    widget.isProject
                        ? (item as ProduitCulturel).name
                        : item['name'] ?? 'Sans nom',
                    style: const TextStyle(color: Colors.white),
                  ),
                  subtitle: Text(
                    widget.isProject
                        ? (item as ProduitCulturel).description
                        : item['description'] ?? '',
                    style: const TextStyle(color: Colors.white70),
                  ),
                );
              },
            ),
    );
  }
}
