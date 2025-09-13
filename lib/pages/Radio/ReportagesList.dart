import 'package:flutter/material.dart';

import '../../models/Radio/Reportage.dart';
import '../../services/RadioService.dart';
import 'ReportageList.dart';

class ReportageListPage extends StatefulWidget {
  final RadioService radioService;
  final int currentAccountId;

  const ReportageListPage({
    Key? key,
    required this.radioService,
    required this.currentAccountId,
    required List<Reportage> reportages,
  }) : super(key: key);

  @override
  State<ReportageListPage> createState() => _ReportageListPageState();
}

class _ReportageListPageState extends State<ReportageListPage> {
  List<dynamic> reportages = [];
  List<dynamic> filteredReportages = [];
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
      final r = await widget.radioService.getReportageList();
      final t = await widget.radioService.getReportageTypeList();
      setState(() {
        reportages = r;
        types = t['items'] ?? [];
        filteredReportages = List.from(reportages);
      });
    } catch (e) {
      debugPrint("Erreur chargement reportages/types: $e");
    } finally {
      setState(() => loading = false);
    }
  }

  void _filterByType(String? typeId) {
    setState(() {
      selectedType = typeId;
      if (typeId == null || typeId.isEmpty) {
        filteredReportages = List.from(reportages);
      } else {
        filteredReportages = reportages
            .where((r) => r['type_id'].toString() == typeId)
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Reportages")),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Semantics(
              label: "Filtrer les reportages par type",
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
          // Liste des reportages avec Semantics
          Expanded(
            child: ListView.builder(
              itemCount: filteredReportages.length,
              itemBuilder: (context, index) {
                final r = filteredReportages[index];
                return Semantics(
                  label: "Reportage: ${r['title']}",
                  hint: "Double tap pour voir les détails",
                  button: true,
                  child: ReportageItem(
                    reportage: Reportage.fromJson(r),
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
