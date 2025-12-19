import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb, debugPrint;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:plant_new/models/color_constants.dart';
import 'package:plant_new/models/plant_model.dart';
import 'package:plant_new/services/database_service.dart';
import 'package:plant_new/services/notification_service.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

class AddPlantScreen extends StatefulWidget {
  const AddPlantScreen({super.key});

  @override
  State<AddPlantScreen> createState() => _AddPlantScreenState();
}

class _AddPlantScreenState extends State<AddPlantScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _typeController = TextEditingController();
  final _intervalController = TextEditingController();

  File? _plantImage;
  Uint8List? _webImageBytes;
  bool _isLoading = false;

  final plantRepository = PlantRepository();
  final uuid = const Uuid();

  @override
  void dispose() {
    _nameController.dispose();
    _typeController.dispose();
    _intervalController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 75,
      );
      if (image == null) return;

      if (kIsWeb) {
        final bytes = await image.readAsBytes();
        setState(() {
          _plantImage = null;
          _webImageBytes = bytes;
        });
      } else {
        final imageFile = File(image.path);
        setState(() {
          _webImageBytes = null;
          _plantImage = imageFile;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to pick image: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<String?> _saveImageLocally(File imageFile) async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final fileName = '${uuid.v4()}${p.extension(imageFile.path)}';
      final localPath = p.join(appDir.path, fileName);

      final newFile = await imageFile.copy(localPath);
      return newFile.path;
    } catch (e) {
      debugPrint('Error saving image locally: $e');
      return null;
    }
  }

  void _savePlant() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      String? localImagePath;

      // 1. Handle Image: Save the image locally if not on Web
      if (!kIsWeb && _plantImage != null) {
        localImagePath = await _saveImageLocally(_plantImage!);
        if (localImagePath == null) throw Exception("Could not save image locally.");
      }

      // 2. Create Plant Object
      final newPlant = Plant(
        id: uuid.v4(),
        name: _nameController.text.trim(),
        type: _typeController.text.trim(),
        wateringIntervalDays: int.parse(_intervalController.text),
        lastWatered: DateTime.now(),
        imagePath: localImagePath,
      );

      await plantRepository.addPlant(newPlant);
      await NotificationService.instance.scheduleWateringNotification(newPlant);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Plant saved successfully!'), backgroundColor: kPrimaryColor),
        );

        // Reset form and UI
        _formKey.currentState?.reset();
        _nameController.clear();
        _typeController.clear();
        _intervalController.clear();
        setState(() {
          _plantImage = null;
          _webImageBytes = null;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving plant: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add New Plant'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Image Picker
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 70,
                      backgroundColor: kSoftGreen,
                      // Conditional check for displaying image
                      backgroundImage: kIsWeb && _webImageBytes != null
                          ? MemoryImage(_webImageBytes!) as ImageProvider<Object>?
                          : _plantImage != null
                          ? FileImage(_plantImage!)
                          : null,
                      child: (_plantImage == null && _webImageBytes == null)
                          ? const Icon(Icons.photo_camera, size: 60, color: kGreyColor)
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: CircleAvatar(
                        radius: 22,
                        backgroundColor: kPrimaryColor,
                        child: IconButton(
                          icon: const Icon(Icons.edit, size: 22, color: kCardColor),
                          onPressed: _pickImage,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Form Fields
              _buildTextField(
                  controller: _nameController,
                  label: "Plant's Name",
                  hint: "e.g., Monty the Monstera",
                  icon: Icons.eco_outlined
              ),
              const SizedBox(height: 16),
              _buildTextField(
                  controller: _typeController,
                  label: "Plant Type",
                  hint: "e.g., Succulent, Fern",
                  icon: Icons.local_florist_outlined
              ),
              const SizedBox(height: 16),
              _buildTextField(
                  controller: _intervalController,
                  label: "Watering Schedule (days)",
                  hint: "e.g., 7",
                  icon: Icons.schedule_outlined,
                  isNumber: true
              ),
              const SizedBox(height: 40),

              // Save Button
              ElevatedButton.icon(
                onPressed: _isLoading ? null : _savePlant,
                icon: _isLoading
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.save_outlined, color: kCardColor),
                label: Text(_isLoading ? 'Saving...' : 'Save Plant'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool isNumber = false
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: kGreyColor),
        hintText: hint,
        hintStyle: TextStyle(color: kGreyColor.withValues(alpha: 0.7)),
        prefixIcon: Icon(icon, color: kGreyColor),
        filled: true,
        fillColor: kCardColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: kPrimaryColor, width: 2),
        ),
      ),
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      inputFormatters: isNumber ? [FilteringTextInputFormatter.digitsOnly] : [],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter a value';
        }
        if (isNumber && int.tryParse(value) == null) {
          return 'Please enter a valid number';
        }
        return null;
      },
    );
  }
}