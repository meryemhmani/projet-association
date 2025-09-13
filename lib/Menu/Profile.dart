import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // Pour stocker les informations modifiables
  final _nameController = TextEditingController(text: "Aya Ben Ali");
  final _schoolController = TextEditingController(
    text:
        "Association Tunisienne pour la Scolarisation des Enfants Aveugles du Sfax  ",
  );
  final _ageController = TextEditingController(text: "9 ans");
  final _classController = TextEditingController(text: "3ᵉ A");
  final _matriculeController = TextEditingController(text: "ELV-2025-014");
  final _dobController = TextEditingController(text: "12/03/2016");
  final _addressController = TextEditingController(
    text: "Rue de la Liberté, Sfax",
  );
  final _motherController = TextEditingController(
    text: "Syrine Ben Ali - 22 000 111",
  );
  final _fatherController = TextEditingController(
    text: "Mehdi Ben Ali - 23 111 222",
  );
  final _remarksController = TextEditingController(
    text:
        "• Très bonne participation en classe.\n"
        "• Doit améliorer la concentration en sciences.\n"
        "• Lecture fluide et écriture claire.",
  );

  File? _imageFile;

  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(
      source: source,
      imageQuality: 80,
    );
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Profil de l'élève"), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Photo de profil modifiable
            Semantics(
              label: "Photo de profil de l'élève",
              image: true,
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundImage: _imageFile != null
                        ? FileImage(_imageFile!)
                        : const AssetImage("assets/student.png")
                              as ImageProvider,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: InkWell(
                      onTap: () => _showImageSourceActionSheet(context),
                      child: const CircleAvatar(
                        radius: 20,
                        backgroundColor: Colors.blue,
                        child: Icon(Icons.camera_alt, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Nom et école
            _buildTextField("Nom", _nameController),
            _buildTextField("École", _schoolController),

            const Divider(height: 40, thickness: 1),

            // Infos principales
            const Text(
              "Informations personnelles",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            _buildTextField("Âge", _ageController),
            _buildTextField("Classe", _classController),
            _buildTextField("Matricule", _matriculeController),
            _buildTextField("Date de naissance", _dobController),
            _buildTextField("Adresse", _addressController),

            const Divider(height: 40, thickness: 1),

            // Contacts parents
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Contacts Parents",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 10),
            _buildTextField("Mère", _motherController),
            _buildTextField("Père", _fatherController),

            const Divider(height: 40, thickness: 1),

            // Remarques
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Remarques",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 10),
            _buildTextField("Remarques", _remarksController, maxLines: 5),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Semantics(
        label: "$label",
        child: TextField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
          ),
        ),
      ),
    );
  }

  void _showImageSourceActionSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text("Galerie"),
              onTap: () {
                Navigator.of(context).pop();
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text("Caméra"),
              onTap: () {
                Navigator.of(context).pop();
                _pickImage(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }
}
