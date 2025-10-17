import 'dart:convert';
import 'package:flutter/material.dart';
import '../../../data/repositories/property_repository.dart';
import '../../../data/models/property_model.dart';
import 'property_detail_screen.dart';
import '../widgets/property_card.dart';

class PropertyListScreen extends StatefulWidget {
  @override
  _PropertyListScreenState createState() => _PropertyListScreenState();
}

class _PropertyListScreenState extends State<PropertyListScreen> with SingleTickerProviderStateMixin {
  final PropertyRepository _propertyRepository = PropertyRepository();
  final PageController _pageController = PageController(viewportFraction: 0.85);
  List<PropertyModel> _properties = [];
  List<PropertyModel> _filteredProperties = [];
  List<PropertyModel> _featuredProperties = [];
  bool _isLoading = true;
  int _currentFeaturedIndex = 0;
  
  // Filter states
  String _selectedLocation = 'All';
  RangeValues _priceRange = const RangeValues(0, 10000);
  String _selectedPropertyType = 'All';
  int _selectedBedrooms = 0;
  int _selectedBathrooms = 0;
  bool? _isFurnished;
  String _availability = 'All';
  
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;

  // Sample locations and property types
  final List<String> _locations = [
    'All',
    'Downtown',
    'Suburbs',
    'North District',
    'South District',
    'East District',
    'West District',
    'City Center',
    'Riverside',
    'Hillside'
  ];

  final List<String> _propertyTypes = [
    'All',
    'Apartment',
    'House',
    'Single Room',
    'Studio',
    'Condo',
    'Townhouse',
    'Villa'
  ];

  final List<String> _availabilityOptions = [
    'All',
    'Immediate',
    'Coming Soon'
  ];

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _loadProperties();
  }

  void _initializeAnimations() {
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.8, curve: Curves.easeIn),
    ));

    _slideAnimation = Tween<double>(
      begin: 0.3,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.2, 1.0, curve: Curves.easeOut),
    ));

    _controller.forward();
  }

  Future<void> _loadProperties() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final properties = await _propertyRepository.getProperties();
      setState(() {
        _properties = properties;
        _filteredProperties = properties;
        _featuredProperties = properties.take(3).toList();
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading properties: $e'),
          backgroundColor: Colors.red[400],
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _applyFilters() {
    List<PropertyModel> filtered = _properties.where((property) {
      // Location filter
      if (_selectedLocation != 'All' && 
          !property.location.toLowerCase().contains(_selectedLocation.toLowerCase())) {
        return false;
      }

      // Price filter
      if (property.price < _priceRange.start || property.price > _priceRange.end) {
        return false;
      }

      // Property type filter
      if (_selectedPropertyType != 'All' && 
          property.propertyType.toLowerCase() != _selectedPropertyType.toLowerCase()) {
        return false;
      }

      // Bedrooms filter
      if (_selectedBedrooms > 0 && property.bedrooms < _selectedBedrooms) {
        return false;
      }

      // Bathrooms filter
      if (_selectedBathrooms > 0 && property.bathrooms < _selectedBathrooms) {
        return false;
      }

      // Furnished filter
      if (_isFurnished != null && property.isFurnished != _isFurnished) {
        return false;
      }

      // Availability filter
      if (_availability != 'All') {
        if (_availability == 'Immediate' && !property.isAvailable) {
          return false;
        }
        if (_availability == 'Coming Soon' && property.isAvailable) {
          return false;
        }
      }

      return true;
    }).toList();

    setState(() {
      _filteredProperties = filtered;
    });
  }

  void _resetFilters() {
    setState(() {
      _selectedLocation = 'All';
      _priceRange = const RangeValues(0, 10000);
      _selectedPropertyType = 'All';
      _selectedBedrooms = 0;
      _selectedBathrooms = 0;
      _isFurnished = null;
      _availability = 'All';
      _filteredProperties = _properties;
    });
  }

  void _removeFilter(String filterType) {
    setState(() {
      switch (filterType) {
        case 'location':
          _selectedLocation = 'All';
          break;
        case 'propertyType':
          _selectedPropertyType = 'All';
          break;
        case 'bedrooms':
          _selectedBedrooms = 0;
          break;
        case 'bathrooms':
          _selectedBathrooms = 0;
          break;
        case 'furnished':
          _isFurnished = null;
          break;
        case 'availability':
          _availability = 'All';
          break;
        case 'price':
          _priceRange = const RangeValues(0, 10000);
          break;
      }
      _applyFilters();
    });
  }

  Widget _buildFilterChips() {
    final List<Map<String, String>> activeFilters = [];
    
    if (_selectedLocation != 'All') activeFilters.add({'type': 'location', 'label': _selectedLocation});
    if (_selectedPropertyType != 'All') activeFilters.add({'type': 'propertyType', 'label': _selectedPropertyType});
    if (_selectedBedrooms > 0) activeFilters.add({'type': 'bedrooms', 'label': '${_selectedBedrooms}+ Beds'});
    if (_selectedBathrooms > 0) activeFilters.add({'type': 'bathrooms', 'label': '${_selectedBathrooms}+ Baths'});
    if (_isFurnished != null) activeFilters.add({'type': 'furnished', 'label': _isFurnished! ? 'Furnished' : 'Unfurnished'});
    if (_availability != 'All') activeFilters.add({'type': 'availability', 'label': _availability});
    if (_priceRange.start > 0 || _priceRange.end < 10000) {
      activeFilters.add({'type': 'price', 'label': '\$${_priceRange.start.toInt()}-\$${_priceRange.end.toInt()}'});
    }

    if (activeFilters.isEmpty) return const SizedBox();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: activeFilters.map((filter) {
          return Chip(
            label: Text(filter['label']!),
            backgroundColor: const Color(0xFF00B4DB),
            deleteIcon: const Icon(Icons.close, size: 16),
            onDeleted: () {
              _removeFilter(filter['type']!);
            },
            labelStyle: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          );
        }).toList(),
      ),
    );
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildFilterContent(),
    );
  }

  Widget _buildFilterContent() {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF001E3C),
            Color(0xFF000428),
          ],
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
      ),
      child: Column(
        children: [
          // Drag handle
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Filters',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: Colors.white),
                ),
              ],
            ),
          ),
          
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                children: [
                  // Location Filter
                  _buildFilterSection(
                    title: 'Location',
                    icon: Icons.location_on,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _locations.map((location) {
                        return SizedBox(
                          width: 100, // Fixed width for consistent buttons
                          child: _buildFilterButton(
                            text: location,
                            isSelected: _selectedLocation == location,
                            onTap: () {
                              setState(() {
                                _selectedLocation = location;
                              });
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Price Range Filter
                  _buildFilterSection(
                    title: 'Price Range',
                    icon: Icons.attach_money,
                    child: Column(
                      children: [
                        RangeSlider(
                          values: _priceRange,
                          min: 0,
                          max: 10000,
                          divisions: 20,
                          labels: RangeLabels(
                            '\$${_priceRange.start.toInt()}',
                            '\$${_priceRange.end.toInt()}',
                          ),
                          onChanged: (RangeValues values) {
                            setState(() {
                              _priceRange = values;
                            });
                          },
                          activeColor: const Color(0xFF00B4DB),
                          inactiveColor: Colors.white.withOpacity(0.3),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '\$${_priceRange.start.toInt()}',
                              style: const TextStyle(color: Colors.white70),
                            ),
                            Text(
                              '\$${_priceRange.end.toInt()}',
                              style: const TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Property Type Filter
                  _buildFilterSection(
                    title: 'Property Type',
                    icon: Icons.home_work,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _propertyTypes.map((type) {
                        return SizedBox(
                          width: 100, // Fixed width for consistent buttons
                          child: _buildFilterButton(
                            text: type,
                            isSelected: _selectedPropertyType == type,
                            onTap: () {
                              setState(() {
                                _selectedPropertyType = type;
                              });
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Rooms & Bathrooms
                  Row(
                    children: [
                      Expanded(
                        child: _buildFilterSection(
                          title: 'Bedrooms',
                          icon: Icons.hotel,
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [0, 1, 2, 3, 4, 5].map((beds) {
                              return SizedBox(
                                width: 60, // Fixed width for bedroom buttons
                                child: _buildFilterButton(
                                  text: beds == 0 ? 'Any' : '$beds+',
                                  isSelected: _selectedBedrooms == beds,
                                  onTap: () {
                                    setState(() {
                                      _selectedBedrooms = beds;
                                    });
                                  },
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildFilterSection(
                          title: 'Bathrooms',
                          icon: Icons.bathtub,
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [0, 1, 2, 3, 4].map((baths) {
                              return SizedBox(
                                width: 60, // Fixed width for bathroom buttons
                                child: _buildFilterButton(
                                  text: baths == 0 ? 'Any' : '$baths+',
                                  isSelected: _selectedBathrooms == baths,
                                  onTap: () {
                                    setState(() {
                                      _selectedBathrooms = baths;
                                    });
                                  },
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Furnished & Availability - FIXED TEXT DISPLAY
                  Row(
                    children: [
                      Expanded(
                        child: _buildFilterSection(
                          title: 'Furnished',
                          icon: Icons.chair,
                          child: Column(
                            children: [
                              _buildWideFilterButton(
                                text: 'Any',
                                isSelected: _isFurnished == null,
                                onTap: () {
                                  setState(() {
                                    _isFurnished = null;
                                  });
                                },
                              ),
                              const SizedBox(height: 8),
                              _buildWideFilterButton(
                                text: 'Furnished',
                                isSelected: _isFurnished == true,
                                onTap: () {
                                  setState(() {
                                    _isFurnished = true;
                                  });
                                },
                              ),
                              const SizedBox(height: 8),
                              _buildWideFilterButton(
                                text: 'Unfurnished',
                                isSelected: _isFurnished == false,
                                onTap: () {
                                  setState(() {
                                    _isFurnished = false;
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildFilterSection(
                          title: 'Availability',
                          icon: Icons.calendar_today,
                          child: Column(
                            children: _availabilityOptions.map((availability) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: _buildWideFilterButton(
                                  text: availability,
                                  isSelected: _availability == availability,
                                  onTap: () {
                                    setState(() {
                                      _availability = availability;
                                    });
                                  },
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
          
          // Action Buttons
          Container(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      _resetFilters();
                      Navigator.pop(context);
                    },
                    child: const Text(
                      'Reset All',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: const BorderSide(color: Colors.white30),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      _applyFilters();
                      Navigator.pop(context);
                    },
                    child: const Text(
                      'Apply Filters',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00B4DB),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Regular filter button for location, property type, etc.
  Widget _buildFilterButton({
    required String text,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF00B4DB) : Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFF00B4DB) : Colors.white.withOpacity(0.3),
          ),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white70,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  // Wide filter button for furnished/availability options
  Widget _buildWideFilterButton({
    required String text,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity, // Takes full width
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF00B4DB) : Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFF00B4DB) : Colors.white.withOpacity(0.3),
          ),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white70,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildFilterSection({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: const Color(0xFF00B4DB)),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        child,
      ],
    );
  }

  Widget _buildFeaturedProperties() {
    if (_featuredProperties.isEmpty) return const SizedBox();

    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.3),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: _controller,
          curve: const Interval(0.3, 1.0),
        )),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Featured Header
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: [
                  Icon(Icons.star_rounded, color: Color(0xFF00B4DB), size: 24),
                  SizedBox(width: 8),
                  Text(
                    'Featured Properties',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            // Featured Properties Carousel
            SizedBox(
              height: 240,
              child: PageView.builder(
                controller: _pageController,
                itemCount: _featuredProperties.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentFeaturedIndex = index;
                  });
                },
                itemBuilder: (context, index) {
                  final property = _featuredProperties[index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        PageRouteBuilder(
                          pageBuilder: (context, animation, secondaryAnimation) => PropertyDetailScreen(property: property),
                          transitionsBuilder: (context, animation, secondaryAnimation, child) {
                            return SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(1, 0),
                                end: Offset.zero,
                              ).animate(animation),
                              child: child,
                            );
                          },
                        ),
                      );
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: _currentFeaturedIndex == index ? 0 : 8,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF001E3C),
                            Color(0xFF003366),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.4),
                            blurRadius: 15,
                            offset: const Offset(0, 8),
                          ),
                          BoxShadow(
                            color: _currentFeaturedIndex == index 
                                ? const Color(0xFF00B4DB).withOpacity(0.3)
                                : Colors.transparent,
                            blurRadius: 20,
                            spreadRadius: 2,
                          ),
                        ],
                        border: _currentFeaturedIndex == index
                            ? Border.all(color: const Color(0xFF00B4DB), width: 2)
                            : null,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Property Image with error handling
                            Expanded(
                              flex: 2,
                              child: property.images.isNotEmpty
                                  ? _buildPropertyImage(property.images.first)
                                  : Container(
                                      color: const Color(0xFF001E3C),
                                      child: const Center(
                                        child: Icon(
                                          Icons.home_work_rounded,
                                          size: 50,
                                          color: Color(0xFF00B4DB),
                                        ),
                                      ),
                                    ),
                            ),
                            
                            // Property Details
                            Expanded(
                              flex: 1,
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      property.title,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 15,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          '\$${property.price.toStringAsFixed(0)}/month',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF00B4DB),
                                            fontSize: 16,
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                          decoration: BoxDecoration(
                                            gradient: const LinearGradient(
                                              colors: [
                                                Color(0xFF00B4DB),
                                                Color(0xFF0083B0),
                                              ],
                                            ),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            property.propertyType.toUpperCase(),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 9,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            
            // Page Indicators
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: _featuredProperties.asMap().entries.map((entry) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: _currentFeaturedIndex == entry.key ? 20 : 8,
                  height: 6,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(3),
                    gradient: _currentFeaturedIndex == entry.key
                        ? const LinearGradient(
                            colors: [
                              Color(0xFF00B4DB),
                              Color(0xFF0083B0),
                            ],
                          )
                        : null,
                    color: _currentFeaturedIndex == entry.key
                        ? null
                        : Colors.white.withOpacity(0.3),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // Helper method to safely build property images
  Widget _buildPropertyImage(String base64Image) {
    try {
      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: MemoryImage(base64Decode(base64Image)),
            fit: BoxFit.cover,
          ),
        ),
      );
    } catch (e) {
      // Fallback if base64 decoding fails
      return Container(
        color: const Color(0xFF001E3C),
        child: const Center(
          child: Icon(
            Icons.home_work_rounded,
            size: 50,
            color: Color(0xFF00B4DB),
          ),
        ),
      );
    }
  }

  Widget _buildPropertiesGrid() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.3),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: _controller,
          curve: const Interval(0.5, 1.0),
        )),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // All Properties Header with Filter Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: [
                  const Icon(Icons.apartment_rounded, color: Color(0xFF00B4DB), size: 24),
                  const SizedBox(width: 8),
                  const Text(
                    'All Properties',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: _showFilterSheet,
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF00B4DB),
                            Color(0xFF0083B0),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.filter_list, color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            // Active Filters Chips
            _buildFilterChips(),
            
            // Properties Grid
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _filteredProperties.isEmpty
                  ? Column(
                      children: [
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFF00B4DB),
                                Color(0xFF0083B0),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: const Icon(
                            Icons.search_off_rounded,
                            size: 50,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No properties found',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Try adjusting your filters',
                          style: TextStyle(
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _resetFilters,
                          child: const Text('Reset Filters'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00B4DB),
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    )
                  : GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 0.75,
                      ),
                      itemCount: _filteredProperties.length,
                      itemBuilder: (context, index) {
                        final property = _filteredProperties[index];
                        return PropertyCard(property: property);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000428),
      body: _isLoading
          ? Center(
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF00B4DB),
                      Color(0xFF0083B0),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withOpacity(0.4),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: const Padding(
                  padding: EdgeInsets.all(12.0),
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
              ),
            )
          : RefreshIndicator(
              backgroundColor: const Color(0xFF00B4DB),
              color: Colors.white,
              onRefresh: _loadProperties,
              child: ListView(
                children: [
                  _buildFeaturedProperties(),
                  _buildPropertiesGrid(),
                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }
}