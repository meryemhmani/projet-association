import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:radioweb/pages/Radio/ReportagesList.dart';

import '../../models/Radio/Emission.dart';
import '../../models/Radio/Reportage.dart';
import '../../services/RadioService.dart';
import 'EmissionList.dart';
import 'ReportageList.dart';

class RadioCarouselPage extends StatefulWidget {
  const RadioCarouselPage({super.key});

  @override
  State<RadioCarouselPage> createState() => _RadioCarouselPageState();
}

class _RadioCarouselPageState extends State<RadioCarouselPage> {
  final RadioService _radioService = RadioService(const FlutterSecureStorage());
  int? _currentAccountId;
  bool _loading = true;
  bool _loadingData = false;
  String? _errorMessage;
  int _selectedIndex = 0;
  List<Emission> _emissions = [];
  List<Reportage> _reportages = [];

  @override
  void initState() {
    super.initState();
    _loadCurrentAccountId();
  }

  Future<void> _loadCurrentAccountId() async {
    try {
      final accountIdStr = await _radioService.storage.read(key: 'account_id');
      if (accountIdStr != null) {
        setState(() {
          _currentAccountId = int.tryParse(accountIdStr);
        });
        // Charger les données une fois l'accountId obtenu
        _fetchData(_selectedIndex);
      } else {
        setState(() {
          _loading = false;
          _errorMessage = "Utilisateur non connecté";
        });
      }
    } catch (e) {
      setState(() {
        _loading = false;
        _errorMessage = "Erreur de chargement";
      });
    }
  }

  Future<void> _fetchData(int index) async {
    if (_currentAccountId == null) return;

    setState(() {
      _loadingData = true;
      _errorMessage = null;
      _selectedIndex = index;
    });

    try {
      if (index == 0) {
        final data = await _radioService.getEmissionList();
        final list = (data['items'] ?? []) as List;
        final emissions = list.map((json) => Emission.fromJson(json)).toList();
        setState(() {
          _emissions = emissions;
          _loadingData = false;
          _loading = false;
        });
      } else {
        final data = await _radioService.getReportageList();
        final reportages = data.map<Reportage>((json) => Reportage.fromJson(json)).toList();
        setState(() {
          _reportages = reportages;
          _loadingData = false;
          _loading = false;
        });
      }
    } catch (e) {
      setState(() {
        _loadingData = false;
        _loading = false;
        _errorMessage = "Erreur de chargement";
      });
    }
  }

  Widget _buildCategoryCard({
    required String title,
    required String imageUrl,
    required int index,
  }) {
    return GestureDetector(
      onTap: () {
        if (_selectedIndex != index) {
          _fetchData(index);
        }
      },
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
              color: Colors.black.withOpacity(0.25),
              blurRadius: 6,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ClipOval(
              child: Image.asset(
                imageUrl,
                width: 80,
                height: 80,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(Icons.radio, size: 80, color: Colors.white);
                },
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Text(
          _errorMessage!,
          style: const TextStyle(color: Colors.red),
        ),
      );
    }

    if (_currentAccountId == null) {
      return const Center(child: Text("Chargement de l'utilisateur..."));
    }

    if (_loadingData) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_selectedIndex == 0) {
      if (_emissions.isEmpty) {
        return const Center(child: Text("Aucune émission disponible"));
      }
      return EmissionListPage(
        emissions: _emissions,
        radioService: _radioService,
        currentAccountId: _currentAccountId!,
      );
    } else {
      if (_reportages.isEmpty) {
        return const Center(child: Text("Aucun reportage disponible"));
      }
      return ReportageListPage(
        reportages: _reportages,
        radioService: _radioService,
        currentAccountId: _currentAccountId!,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const SizedBox(height: 20),
          CarouselSlider(
            options: CarouselOptions(
              height: 240,
              enlargeCenterPage: true,
              viewportFraction: 0.6,
              onPageChanged: (index, reason) {
                if (_selectedIndex != index) {
                  _fetchData(index);
                }
              },
            ),
            items: [
              _buildCategoryCard(
                title: "Émissions",
                imageUrl: 'images/img.png',
                index: 0,
              ),
              _buildCategoryCard(
                title: "Reportages",
                imageUrl: 'images/img_1.png',
                index: 1,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded( // Utiliser Expanded pour que le contenu prenne l'espace restant
            child: _buildContent(),
          ),
        ],
      ),
    );
  }
}