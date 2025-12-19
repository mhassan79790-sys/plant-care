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

class EditPlantScreen extends StatefulWidget {
  final Plant plant;

  const EditPlantScreen({super.key, required this.plant});

  @override
  State<EditPlantScreen> createState() => _EditPlantScreenState();
}

class _EditPlantScreenState extends State<EditPlantScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _typeController;
  late final TextEditingController _intervalController;

  File? _plantImage;
  Uint8List? _webImageBytes;
  bool _isLoading = false;
  bool _imageChanged = false;
  String? _originalImagePath;

  final plantRepository = PlantRepository();
  final uuid = const Uuid();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.plant.name);
    _typeController = TextEditingController(text: widget.plant.type);
    _intervalController = TextEditingController(text: widget.plant.wateringIntervalDays.toString());
    _originalImagePath = widget.plant.imagePath;
  }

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
          _imageChanged = true;
        });
      } else {
        final imageFile = File(image.path);
        setState(() {
          _webImageBytes = null;
          _plantImage = imageFile;
          _imageChanged = true;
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

  Future<void> _deleteOldImage(String? imagePath) async {
    if (imagePath == null || kIsWeb) return;
    try {
      final file = File(imagePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      debugPrint('Error deleting old image: $e');
    }
  }

  void _updatePlant() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      String? localImagePath = _originalImagePath;

      // Handle Image: Save new image if changed
      if (_imageChanged) {
        // Delete old image if it exists and we're replacing it
        if (_originalImagePath != null) {
          await _deleteOldImage(_originalImagePath);
        }

        if (!kIsWeb && _plantImage != null) {
          localImagePath = await _saveImageLocally(_plantImage!);
          if (localImagePath == null) throw Exception("Could not save image locally.");
        } else if (kIsWeb && _webImageBytes != null) {
          // For web, we keep the original path or handle differently
          // Since web doesn't save locally, we might need to handle this differently
          // For now, we'll keep the original path on web
          localImagePath = _originalImagePath;
        }
      }

      // Update Plant Object
      widget.plant.name = _nameController.text.trim();
      widget.plant.type = _typeController.text.trim();
      widget.plant.wateringIntervalDays = int.parse(_intervalController.text);
      widget.plant.imagePath = localImagePath;

      await plantRepository.updatePlant(widget.plant);
      await NotificationService.instance.scheduleWateringNotification(widget.plant);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Plant updated successfully!'), backgroundColor: kPrimaryColor),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating plant: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _deletePlant() async {
    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Plant'),
        content: Text('Are you sure you want to delete "${widget.plant.name}"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isLoading = true);

    try {
      // Delete the plant image if it exists
      if (_originalImagePath != null) {
        await _deleteOldImage(_originalImagePath);
      }

      // Delete the plant from repository
      await plantRepository.deletePlant(widget.plant);
      await NotificationService.instance.cancelForPlant(widget.plant);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${widget.plant.name} deleted successfully'),
            backgroundColor: kPrimaryColor,
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting plant: $e'), backgroundColor: Colors.red),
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
        title: const Text('Edit Plant'),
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
                      // Display new image if changed, otherwise show existing or placeholder
                      backgroundImage: kIsWeb && _webImageBytes != null
                          ? MemoryImage(_webImageBytes!) as ImageProvider<Object>?
                          : _plantImage != null
                          ? FileImage(_plantImage!)
                          : _originalImagePath != null && !kIsWeb
                          ? FileImage(File(_originalImagePath!))
                          : null,
                      child: (_plantImage == null && _webImageBytes == null && _originalImagePath == null)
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

              // Update Button
              ElevatedButton.icon(
                onPressed: _isLoading ? null : _updatePlant,
                icon: _isLoading
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.save_outlined, color: kCardColor),
                label: Text(_isLoading ? 'Updating...' : 'Update Plant'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
              const SizedBox(height: 16),

              // Delete Button
              OutlinedButton.icon(
                onPressed: _isLoading ? null : _deletePlant,
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                label: const Text('Delete Plant', style: TextStyle(color: Colors.red)),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: const BorderSide(color: Colors.red),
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

