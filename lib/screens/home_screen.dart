import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:plant_new/models/color_constants.dart';
import 'package:plant_new/models/plant_model.dart';
import 'package:plant_new/screens/plant_card.dart';
import 'package:plant_new/screens/edit_plant_screen.dart';
import 'package:plant_new/screens/add_plant_screen.dart';
import 'package:plant_new/screens/setting_screen.dart';
import 'package:plant_new/widgets/stats_card.dart';
import 'package:plant_new/services/database_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final plantRepository = PlantRepository();
  BannerAd? _bannerAd;
  bool _isBannerAdReady = false;

  @override
  void initState() {
    super.initState();
    _loadBannerAd();
  }

  void _loadBannerAd() {
    _bannerAd = BannerAd(
      adUnitId: 'ca-app-pub-3940256099942544/6300978111', // Test banner ad unit ID
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          setState(() {
            _isBannerAdReady = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('Ad failed to load: ${error.code} - ${error.message}');
          ad.dispose();
          // Retry after 30 seconds
          Future.delayed(const Duration(seconds: 30), () {
            if (mounted) _loadBannerAd();
          });
        },
      ),
    );
    _bannerAd!.load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  Future<void> _waterPlant(Plant plant) async {
    await plantRepository.updateLastWatered(plant, DateTime.now());
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Watered ${plant.name}! '),
          backgroundColor: Colors.green[700],
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  int _plantsToWaterCount(List<Plant> plants) => plants.where((p) => p.isOverdue).length;

  void _openQuickNavigation() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.home_outlined),
                title: const Text('Home'),
                onTap: () {
                  Navigator.pop(context); // We are already on Home
                },
              ),
              ListTile(
                leading: const Icon(Icons.add_box_outlined),
                title: const Text('Add Plant'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AddPlantScreen()),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.settings_outlined),
                title: const Text('Settings'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showBasicInfo() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('About Your Garden'),
          content: const Text(
            'This screen shows an overview of your plants.\n\n'
            '• The stats cards summarize total plants, plants that need water, '
            'and your overall garden health.\n'
            '• Tap a plant card to edit or delete it.\n'
            '• Use the bottom navigation or the menu icon to move between Home, Add Plant, and Settings.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  void _showUserProfile(User? user) {
    final String? displayName = user?.displayName;
    final String? email = user?.email;
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('User Profile'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Name: $displayName'),
              Text('Email: $email'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final String? displayName = user?.displayName;
    final String? email = user?.email;
    final String initialsSource = (displayName != null && displayName.isNotEmpty)
        ? displayName
        : (email ?? 'A');
    final String avatarInitial =
        initialsSource.trim().isNotEmpty ? initialsSource.trim()[0].toUpperCase() : 'A';
    final String greetingName = (displayName != null && displayName.isNotEmpty)
        ? displayName.split(' ').first
        : 'Planter';

    return Scaffold(
      bottomNavigationBar: _isBannerAdReady
          ? SizedBox(
              height: _bannerAd!.size.height.toDouble(),
              width: _bannerAd!.size.width.toDouble(),
              child: AdWidget(ad: _bannerAd!),
            )
          : null,
      appBar: AppBar(
        title: const Text('My Garden'),
        leading: IconButton(
          icon: const Icon(Icons.menu, color: kTextColor),
          onPressed: _openQuickNavigation,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: GestureDetector(
              onTap: () => _showUserProfile(user),
              child: CircleAvatar(
                backgroundColor: kSoftGreen,
                radius: 20,
                child: Text(
                  avatarInitial,
                  style: const TextStyle(
                    color: kPrimaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: ValueListenableBuilder<Box<Plant>>(
        valueListenable: plantRepository.listenable(),
        builder: (context, box, _) {
          final plants = box.values.toList();
          final plantsToWaterCount = _plantsToWaterCount(plants);
          final int gardenHealth = plants.isEmpty
              ? 100
              : (((plants.length - plantsToWaterCount) / plants.length) * 100)
                  .round();

          return CustomScrollView(
            slivers: [
              // Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Container(
                    padding: const EdgeInsets.all(24.0),
                    decoration: BoxDecoration(
                      color: kPrimaryColor,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hello, $greetingName! 👋',
                          style: const TextStyle(
                            color: kBeige,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          plantsToWaterCount > 0
                              ? 'You have $plantsToWaterCount plants that need water today.'
                              : 'Your plants are all happy and watered!',
                          style: TextStyle(
                            color: kBeige.withValues(alpha: 0.9),
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Stats Cards
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 155,
                  child: ListView(
                    padding: const EdgeInsets.only(left: 20, right: 8),
                    scrollDirection: Axis.horizontal,
                    children: [
                      StatsCard(
                        title: 'Total Plants',
                        value: plants.length.toString(),
                        icon: Icons.eco_outlined,
                        color: kPrimaryColor,
                      ),
                      StatsCard(
                        title: 'Plants to Water',
                        value: plantsToWaterCount.toString(),
                        icon: Icons.water_drop_outlined,
                        color: plantsToWaterCount > 0
                            ? Colors.amber.shade800
                            : kPrimaryColor,
                      ),
                      StatsCard(
                        title: 'Garden Health',
                        value: '$gardenHealth%',
                        icon: Icons.health_and_safety_outlined,
                        color: kPrimaryColor,
                      ),
                    ],
                  ),
                ),
              ),

              // My Plants title
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20.0, 32.0, 20.0, 16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'My Plants',
                        style: TextStyle(
                          color: kTextColor,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: () {},
                        child:
                        const Text('See All', style: TextStyle(color: kPrimaryColor)),
                      ),
                    ],
                  ),
                ),
              ),

              // Plant list
              plants.isEmpty
                  ? SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.eco,
                          size: 80, color: kGreyColor.withValues(alpha: 0.5)),
                      const SizedBox(height: 16),
                      const Text(
                        'No plants yet!',
                        style: TextStyle(fontSize: 18, color: kGreyColor),
                      ),
                    ],
                  ),
                ),
              )
                  : SliverList(
                delegate: SliverChildBuilderDelegate(
                      (context, index) {
                    final plant = plants[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20.0, vertical: 8.0),
                      child: ModernPlantCard(
                        plant: plant,
                        onWaterPressed: () => _waterPlant(plant),
                        onEditPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => EditPlantScreen(plant: plant),
                            ),
                          );
                        },
                      ),
                    );
                  },
                  childCount: plants.length,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}