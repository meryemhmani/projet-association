import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../Api/Api.dart';
import '../../models/Radio/Emission.dart';
import '../../services/RadioService.dart';
import 'SaisonList.dart';

class EmissionItem extends StatelessWidget {
  final Emission emission;
  final RadioService radioService;
  final int? currentAccountId;

  const EmissionItem({
    Key? key,
    required this.emission,
    required this.radioService,
    required this.currentAccountId,
  }) : super(key: key);

  void _openSeasonPage(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SeasonListPage(
          radioService: radioService,
          emissionId: emission.id,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy');

    return Semantics(
      container: true,
      label: "Émission: ${emission.name}",
      child: Padding(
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image + Infos
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Exemple si tu veux une image (optionnel)

                  const SizedBox(width: 12),

                  // Infos texte
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildInfoLine("Nom", emission.name),
                        _buildInfoLine("Description", emission.description),
                        _buildInfoLine("Langue", emission.languageName),
                        _buildInfoLine("Type", emission.emissionTypeName),
                        _buildInfoLine("Tags", emission.tags.join(", ")),
                        _buildInfoLine(
                          "Date de début",
                          dateFormat.format(emission.startDate),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: Semantics(
                  label: "Voir les épisodes et saisons",
                  button: true,
                  child: TextButton(
                    onPressed: () => _openSeasonPage(context),
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      "Voir les épisodes et saisons",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Construit l’URL complète du poster
  String _getPosterUrl(String posterPath) {
    if (posterPath.isEmpty) return '';
    if (posterPath.startsWith("http")) return posterPath;
    return "${AppConfig.baseUrl}/emissions/$posterPath";
  }

  Widget _buildInfoLine(String label, String value) {
    return Semantics(
      label: "$label : $value",
      child: Padding(
        padding: const EdgeInsets.only(bottom: 4.0),
        child: Text(
          "$label: $value",
          style: const TextStyle(color: Colors.black87, fontSize: 14),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}

// Liste scrollable
Widget buildEmissionList(
    List<Emission> items,
    RadioService radioService,
    int? currentAccountId,
    ) {
  if (items.isEmpty) {
    return const Center(
      child: Text(
        "Aucune émission à afficher",
        style: TextStyle(color: Colors.black87, fontSize: 16),
      ),
    );
  }

  return ListView.builder(
    padding: const EdgeInsets.only(bottom: 16),
    itemCount: items.length,
    itemBuilder: (context, index) {
      return EmissionItem(
        emission: items[index],
        radioService: radioService,
        currentAccountId: currentAccountId,
      );
    },
  );
}
