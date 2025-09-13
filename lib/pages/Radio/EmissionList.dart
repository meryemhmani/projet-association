import 'package:flutter/material.dart';
import '../../models/Radio/Emission.dart';
import '../../services/RadioService.dart';
import 'EmissionItem.dart'; // Crée un widget similaire à ReportageItem pour l'émission

class EmissionListPage extends StatefulWidget {
  final RadioService radioService;
  final int currentAccountId;

  const EmissionListPage({
    Key? key,
    required this.radioService,
    required this.currentAccountId,
    required List<Emission> emissions,
  }) : super(key: key);

  @override
  State<EmissionListPage> createState() => _EmissionListPageState();
}

class _EmissionListPageState extends State<EmissionListPage> {
  List<dynamic> emissions = [];
  List<dynamic> filteredEmissions = [];
  List<dynamic> types = [];
  String? selectedType;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => loading = true);
    try {
      final e = await widget.radioService.getEmissionList();
      final t = await widget.radioService.getEmissionTypeList();
      setState(() {
        emissions = e['items'] ?? [];
        types = t['items'] ?? [];
        filteredEmissions = List.from(emissions);
      });
    } catch (err) {
      debugPrint("Erreur chargement emissions/types: $err");
    } finally {
      setState(() => loading = false);
    }
  }

  void _filterByType(String? typeId) {
    setState(() {
      selectedType = typeId;
      if (typeId == null || typeId.isEmpty) {
        filteredEmissions = List.from(emissions);
      } else {
        filteredEmissions =
            emissions.where((e) => e['type_id'].toString() == typeId).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Émissions")),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          // Dropdown pour filtrer par type
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Semantics(
              label: "Filtrer les émissions par type",
              child: DropdownButton<String>(
                isExpanded: true,
                hint: const Text("Sélectionner un type"),
                value: selectedType,
                items: [
                  const DropdownMenuItem(
                    value: null,
                    child: Text("Tous les types"),
                  ),
                  ...types.map((type) {
                    return DropdownMenuItem(
                      value: type['id'].toString(),
                      child: Text(type['name']),
                    );
                  }).toList()
                ],
                onChanged: _filterByType,
              ),
            ),
          ),
          // Liste des émissions
          Expanded(
            child: ListView.builder(
              itemCount: filteredEmissions.length,
              itemBuilder: (context, index) {
                final e = filteredEmissions[index];
                return Semantics(
                  label: "Émission: ${e['title']}",
                  hint: "Double tap pour voir les détails",
                  button: true,
                  child: EmissionItem(
                    emission: Emission.fromJson(e),
                    radioService: widget.radioService,
                    currentAccountId: widget.currentAccountId,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
