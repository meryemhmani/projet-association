import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../services/CultureService.dart';
import 'ProduitsList.dart';

class ProjetCulturelPage extends StatefulWidget {
  @override
  _ProjetCulturelPageState createState() => _ProjetCulturelPageState();
}

class _ProjetCulturelPageState extends State<ProjetCulturelPage> {
  final CultureService cultureService = CultureService(FlutterSecureStorage());

  List<dynamic> projectTypes = [];
  String? selectedTypeId;
  late Future<List<dynamic>> _futureProjects;

  @override
  void initState() {
    super.initState();
    _futureProjects = _loadData();
  }

  Future<List<dynamic>> _loadData() async {
    await _loadProjectTypes();
    return loadProjects();
  }

  Future<void> _loadProjectTypes() async {
    try {
      projectTypes = await cultureService.getCulturalProjectTypeList();
      print('Types de projets chargés: $projectTypes');
      setState(() {});
    } catch (e) {
      print('Erreur chargement types: $e');
    }
  }

  Future<List<dynamic>> loadProjects() async {
    final allProjects = await cultureService.getCulturalProjectList();
    print('Projets récupérés: $allProjects');

    if (selectedTypeId == null) return allProjects;

    return allProjects.where((p) {
      final typeId = p['cultural_project_type'] != null
          ? p['cultural_project_type']['id'].toString()
          : null;
      return typeId == selectedTypeId;
    }).toList();
  }

  void _onFilterSelected(String? typeId) {
    setState(() {
      selectedTypeId = typeId;
      _futureProjects = loadProjects();
    });
  }

  String formatDate(String? rawDate) {
    if (rawDate == null || rawDate.isEmpty) return 'Date inconnue';
    try {
      final date = DateTime.parse(rawDate);
      return "${date.day.toString().padLeft(2, '0')}/"
          "${date.month.toString().padLeft(2, '0')}/"
          "${date.year}";
    } catch (_) {
      return rawDate;
    }
  }

  String buildImageUrl(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) return "";
    if (imagePath.startsWith("http://") || imagePath.startsWith("https://")) {
      return imagePath;
    }
    // Si le backend est en local et que tu testes sur un émulateur Android
    return "http://10.0.2.2:8000$imagePath";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Semantics(header: true, child: Text('Projets culturels')),
        actions: [
          if (projectTypes.isNotEmpty)
            Semantics(
              button: true,
              label: 'Filtrer les projets culturels',
              child: PopupMenuButton<String?>(
                icon: Icon(Icons.filter_list),
                onSelected: _onFilterSelected,
                itemBuilder: (context) => [
                  PopupMenuItem<String?>(value: null, child: Text('Tous')),
                  ...projectTypes.map(
                    (type) => PopupMenuItem<String?>(
                      value: type['id'].toString(),
                      child: Text(type['name']),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _futureProjects,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: Semantics(
                label: 'Chargement des projets culturels',
                child: CircularProgressIndicator(),
              ),
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Semantics(
                label: 'Erreur de chargement: ${snapshot.error}',
                child: Text('Erreur: ${snapshot.error}'),
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Semantics(
                label: 'Aucun projet culturel trouvé',
                child: Text('Aucun projet trouvé.'),
              ),
            );
          }

          final projects = snapshot.data!;

          return ListView.builder(
            itemCount: projects.length,
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemBuilder: (context, index) {
              final project = projects[index];

              final name = project['name'] ?? 'Sans titre';
              final description = project['description'] ?? '';
              final startDate = project['start_date'] ?? '';
              final endDate = project['end_date'] ?? '';
              final imageUrl = buildImageUrl(project['poster']);
              final typeName = project['cultural_project_type'] != null
                  ? project['cultural_project_type']['name']
                  : 'Type inconnu';

              return Semantics(
                container: true,
                label:
                    '$name, type: $typeName, description: $description, dates: ${formatDate(startDate)} - ${formatDate(endDate)}',
                child: Container(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFE0E0E0)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                typeName,
                                style: TextStyle(
                                  color: Colors.deepPurple,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: Colors.grey[700]),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${formatDate(startDate)} - ${formatDate(endDate)}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 12,
                                runSpacing: 4,
                                children: [
                                  InkWell(
                                    onTap: () {},
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: const [
                                        Icon(
                                          Icons.thumb_up_outlined,
                                          size: 18,
                                          color: Colors.blue,
                                        ),
                                        SizedBox(width: 4),
                                        Text(
                                          'like',
                                          style: TextStyle(color: Colors.blue),
                                        ),
                                      ],
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () {},
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: const [
                                        Icon(
                                          Icons.info_outline,
                                          size: 18,
                                          color: Colors.green,
                                        ),
                                        SizedBox(width: 6),
                                        Text(
                                          'Détails',
                                          style: TextStyle(
                                            color: Colors.green,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              ProduitCulturelListPage(
                                                culturalProjectId:
                                                    project['id'],
                                              ),
                                        ),
                                      );
                                    },
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: const [
                                        Icon(
                                          Icons.event_note,
                                          size: 18,
                                          color: Colors.orange,
                                        ),
                                        SizedBox(width: 6),
                                        Text(
                                          'Produits',
                                          style: TextStyle(
                                            color: Colors.orange,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: imageUrl.isNotEmpty
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  imageUrl,
                                  fit: BoxFit.cover,
                                  loadingBuilder: (context, child, progress) {
                                    if (progress == null) return child;
                                    return Center(
                                      child: CircularProgressIndicator(
                                        value:
                                            progress.expectedTotalBytes != null
                                            ? progress.cumulativeBytesLoaded /
                                                  progress.expectedTotalBytes!
                                            : null,
                                      ),
                                    );
                                  },
                                  errorBuilder: (context, error, stackTrace) {
                                    return const Center(
                                      child: Icon(
                                        Icons.broken_image,
                                        size: 40,
                                        color: Colors.grey,
                                      ),
                                    );
                                  },
                                ),
                              )
                            : const Icon(
                                Icons.image_not_supported,
                                size: 40,
                                color: Colors.grey,
                              ),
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
