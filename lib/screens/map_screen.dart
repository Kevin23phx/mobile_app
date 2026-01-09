import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../constants/text_styles.dart';
import '../data/sample_data.dart';
import '../models/opportunity.dart';
import '../widgets/opportunity_card.dart';
import '../widgets/bottom_nav.dart';
import 'detail_screen.dart';

/// Map screen showing opportunities with filters
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  int _currentIndex = 1;
  String _selectedFilter = 'Tous';
  final _searchController = TextEditingController();
  List<Opportunity> _filteredOpportunities = SampleData.opportunities;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilter(String filter) {
    setState(() {
      _selectedFilter = filter;
      if (filter == 'Tous') {
        _filteredOpportunities = SampleData.opportunities;
      } else if (filter == 'Fermes') {
        _filteredOpportunities =
            SampleData.getByType(OpportunityType.ferme);
      } else if (filter == 'Offres') {
        _filteredOpportunities =
            SampleData.getByType(OpportunityType.emploi);
      } else if (filter == 'Projets ONG') {
        _filteredOpportunities =
            SampleData.getByType(OpportunityType.ong);
      }
    });
  }

  void _onNavTap(int index) {
    if (index == 0) {
      Navigator.pop(context);
    } else if (index != 1) {
      setState(() => _currentIndex = index);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              color: AppColors.white,
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Expanded(
                        child: Text(
                          'Carte des opportunités',
                          style: AppTextStyles.h3,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Search Bar
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Rechercher...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(color: AppColors.grayLight),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(color: AppColors.grayLight),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(
                          color: AppColors.primaryLight,
                          width: 2,
                        ),
                      ),
                      filled: true,
                      fillColor: AppColors.grayLightest,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Filter Chips
            Container(
              color: AppColors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    _FilterChip(
                      label: 'Tous',
                      isSelected: _selectedFilter == 'Tous',
                      onTap: () => _applyFilter('Tous'),
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Fermes',
                      isSelected: _selectedFilter == 'Fermes',
                      onTap: () => _applyFilter('Fermes'),
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Offres',
                      isSelected: _selectedFilter == 'Offres',
                      onTap: () => _applyFilter('Offres'),
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Projets ONG',
                      isSelected: _selectedFilter == 'Projets ONG',
                      onTap: () => _applyFilter('Projets ONG'),
                    ),
                  ],
                ),
              ),
            ),
            // Map Preview
            Container(
              height: 200,
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.grayLightest,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Stack(
                  children: [
                    // Map placeholder
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.primaryLight.withOpacity(0.1),
                            AppColors.accentOrange.withOpacity(0.1),
                          ],
                        ),
                      ),
                    ),
                    // Markers overlay
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _MapPainter(_filteredOpportunities.length),
                      ),
                    ),
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.map,
                            size: 48,
                            color: AppColors.primaryLight,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${_filteredOpportunities.length} opportunités',
                            style: AppTextStyles.bodyBold.copyWith(
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Opportunities List
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Opportunités disponibles',
                    style: AppTextStyles.h3,
                  ),
                  Text(
                    '${_filteredOpportunities.length}',
                    style: AppTextStyles.h3.copyWith(
                      color: AppColors.primaryLight,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.only(bottom: 80),
                itemCount: _filteredOpportunities.length,
                itemBuilder: (context, index) {
                  return OpportunityCard(
                    opportunity: _filteredOpportunities[index],
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DetailScreen(
                            opportunity: _filteredOpportunities[index],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNav(
        currentIndex: _currentIndex,
        onTap: _onNavTap,
      ),
    );
  }
}

/// Filter chip widget
class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryDark : AppColors.white,
          border: Border.all(
            color: AppColors.primaryDark,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: isSelected ? AppColors.white : AppColors.primaryDark,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// Simple map painter to show markers
class _MapPainter extends CustomPainter {
  final int markerCount;

  _MapPainter(this.markerCount);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.accentOrange
      ..style = PaintingStyle.fill;

    // Draw some random markers
    for (int i = 0; i < markerCount.clamp(0, 10); i++) {
      final x = size.width * (0.2 + (i * 0.08));
      final y = size.height * (0.3 + ((i % 3) * 0.2));
      canvas.drawCircle(Offset(x, y), 6, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
