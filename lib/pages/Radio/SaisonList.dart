import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/Radio/Season.dart';
import '../../services/RadioService.dart';
import 'EpisodeList.dart';

class SeasonListPage extends StatefulWidget {
  final RadioService radioService;
  final int emissionId;

  const SeasonListPage({
    Key? key,
    required this.radioService,
    required this.emissionId,
  }) : super(key: key);

  @override
  _SeasonListPageState createState() => _SeasonListPageState();
}

class _SeasonListPageState extends State<SeasonListPage> {
  late Future<List<Season>> _futureSeasons;
  int? _currentAccountId; // ✅ récupère après login

  @override
  void initState() {
    super.initState();
    _futureSeasons = _loadSeasons();
  }

  Future<List<Season>> _loadSeasons() async {
    final response = await widget.radioService.getSeasonList(
      widget.emissionId.toString(),
    );
    if (response is Map && response['items'] is List) {
      return (response['items'] as List)
          .map((json) => Season.fromJson(json))
          .toList();
    } else {
      throw Exception("Format inattendu pour les saisons");
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat("dd/MM/yyyy");
    return Scaffold(
      appBar: AppBar(title: const Text('Saisons')),
      body: FutureBuilder<List<Season>>(
        future: _futureSeasons,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Erreur: ${snapshot.error}'));
          }
          final seasons = snapshot.data ?? [];
          if (seasons.isEmpty) {
            return const Center(child: Text('Aucune saison disponible'));
          }

          return ListView.builder(
            itemCount: seasons.length,
            itemBuilder: (context, index) {
              final season = seasons[index];
              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  title: Text(
                    season.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    "Du ${dateFormat.format(season.startDate)} au ${dateFormat.format(season.endDate)}",
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => EpisodesPage(
                          seasonId: season.id, // ✅ passe l’ID de la saison
                          radioService: widget.radioService,
                          currentAccountId: _currentAccountId,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
