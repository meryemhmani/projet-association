import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../services/CultureService.dart';
import 'EnregistrementList.dart';

class ActiviteCulturellePage extends StatefulWidget {
  @override
  _ActiviteCulturellePageState createState() => _ActiviteCulturellePageState();
}

class _ActiviteCulturellePageState extends State<ActiviteCulturellePage> {
  final CultureService cultureService = CultureService(FlutterSecureStorage());
  List<dynamic> activityTypes = [];
  String? selectedTypeId;
  Future<List<dynamic>>? _futureActivities;

  @override
  void initState() {
    super.initState();
    loadActivityTypes();
    _futureActivities = loadActivities();
  }

  Future<void> loadActivityTypes() async {
    try {
      final types = await cultureService.getCulturalActivityTypeList();
      setState(() {
        activityTypes = types;
      });
    } catch (e) {
      print('Erreur chargement types: $e');
    }
  }

  Future<List<dynamic>> loadActivities() async {
    final allActivities = await cultureService.getCulturalActivityList();

    if (selectedTypeId == null) {
      return allActivities;
    } else {
      return allActivities.where((a) {
        final type = a['cultural_activity_type'] as Map<String, dynamic>?;
        return type != null && type['id'].toString() == selectedTypeId;
      }).toList();
    }
  }

  void _onFilterSelected(String? typeId) {
    setState(() {
      selectedTypeId = typeId;
      _futureActivities = loadActivities();
    });
  }

  String formatDate(String rawDate) {
    try {
      final date = DateTime.parse(rawDate);
      return "${date.day.toString().padLeft(2, '0')}/"
          "${date.month.toString().padLeft(2, '0')}/"
          "${date.year}";
    } catch (_) {
      return rawDate;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Semantics(
          header: true,
          child: Text('Activités culturelles'),
        ),
        actions: [
          if (activityTypes.isNotEmpty)
            Semantics(
              button: true,
              label: 'Filtrer les activités culturelles',
              child: PopupMenuButton<String?>(
                icon: Icon(Icons.filter_list),
                onSelected: (typeId) => _onFilterSelected(typeId),
                itemBuilder: (context) {
                  return [
                    PopupMenuItem<String?>(
                      value: null,
                      child: Text('Tous'),
                    ),
                    ...activityTypes.map((type) => PopupMenuItem<String?>(
                      value: type['id'].toString(),
                      child: Text(type['name']),
                    )),
                  ];
                },
              ),
            ),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _futureActivities,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: Semantics(
                label: 'Chargement des activités culturelles',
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
                label: 'Aucune activité culturelle trouvée',
                child: Text('Aucune activité trouvée.'),
              ),
            );
          }

          final activities = snapshot.data!;

          return ListView.builder(
            itemCount: activities.length,
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemBuilder: (context, index) {
              final activity = activities[index];

              final name = activity['name'] ?? 'Sans titre';
              final description = activity['description'] ?? '';
              final dateStr = activity['date'] ?? '';
              final imageUrl = activity['posterDescription'] ?? '';
              final activityTypeName =
                  activity['cultural_activity_type']?['name'] ?? 'Type inconnu';

              return Semantics(
                container: true,
                label:
                '$name, type: $activityTypeName, description: $description, date: ${formatDate(dateStr)}',
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFE0E0E0)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.all(8),
                  // Plus de hauteur fixe pour éviter overflow
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Semantics(
                                header: true,
                                child: Text(
                                  name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold, fontSize: 16),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                activityTypeName,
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
                                formatDate(dateStr),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 12,
                                runSpacing: 4,
                                children: [
                                  Semantics(
                                    button: true,
                                    child: InkWell(
                                      onTap: () {
                                        // TODO: action like
                                      },
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: const [
                                          Icon(Icons.thumb_up_outlined,
                                              size: 18, color: Colors.blue),
                                          SizedBox(width: 4),
                                          Text('like',
                                              style: TextStyle(color: Colors.blue)),
                                        ],
                                      ),
                                    ),
                                  ),
                                  Semantics(
                                    button: true,
                                    label: 'Voir les détails de l\'activité',
                                    child: InkWell(
                                      onTap: () {
                                        // TODO: action voir détails
                                      },
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: const [
                                          Icon(Icons.info_outline,
                                              size: 18, color: Colors.green),
                                          SizedBox(width: 6),
                                          Text('Détails',
                                              style: TextStyle(
                                                  color: Colors.green,
                                                  fontWeight: FontWeight.w600)),
                                        ],
                                      ),
                                    ),
                                  ),
                                  Semantics(
                                    button: true,
                                    label: 'Voir les enregistrements associés',
                                    child: InkWell(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => EnregistrementListPage(
                                              culturalActivityId: activity['id'],                                             ),
                                          ),
                                        );
                                      },
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: const [
                                          Icon(Icons.list_alt,
                                              size: 18, color: Colors.orange),
                                          SizedBox(width: 6),
                                          Text('Enregistrements',
                                              style: TextStyle(
                                                  color: Colors.orange,
                                                  fontWeight: FontWeight.w600)),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      Semantics(
                        image: true,
                        label: imageUrl.isNotEmpty
                            ? 'Image de $name'
                            : 'Image non disponible',
                        child: Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(8),
                            image: imageUrl.isNotEmpty
                                ? DecorationImage(
                              fit: BoxFit.cover,
                              image: NetworkImage(imageUrl),
                            )
                                : null,
                          ),
                          child: imageUrl.isEmpty
                              ? const Icon(Icons.image_not_supported,
                              size: 40, color: Colors.grey)
                              : null,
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
