import 'package:flutter/material.dart';
import '../../../data/repositories/property_repository.dart';
import '../../../data/models/property_model.dart';
import '../../../core/constants/app_constants.dart';
import 'property_detail_screen.dart';
import '../widgets/property_card.dart';
import '../widgets/filter_widget.dart';

class SearchScreen extends StatefulWidget {
  @override
  _SearchScreenState createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> with SingleTickerProviderStateMixin {
  final PropertyRepository _propertyRepository = PropertyRepository();
  final TextEditingController _searchController = TextEditingController();
  List<PropertyModel> _properties = [];
  List<PropertyModel> _filteredProperties = [];
  bool _isLoading = true;
  bool _showFilters = false;
  
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;

  // Filter values
  String _selectedLocation = '';
  double _minPrice = 0;
  double _maxPrice = 10000;
  String _selectedPropertyType = '';
  int _minBedrooms = 0;
  int _minBathrooms = 0;
  bool? _furnished;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _loadProperties();
  }

  void _initializeAnimations() {
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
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

  void _searchProperties() {
    final query = _searchController.text.trim();
    
    setState(() {
      _filteredProperties = _properties.where((property) {
        final matchesSearch = query.isEmpty ||
            property.title.toLowerCase().contains(query.toLowerCase()) ||
            property.description.toLowerCase().contains(query.toLowerCase()) ||
            property.location.toLowerCase().contains(query.toLowerCase());
        
        final matchesLocation = _selectedLocation.isEmpty ||
            property.location == _selectedLocation;
        
        final matchesPrice = property.price >= _minPrice && property.price <= _maxPrice;
        
        final matchesType = _selectedPropertyType.isEmpty ||
            property.propertyType == _selectedPropertyType;
        
        final matchesBedrooms = property.bedrooms >= _minBedrooms;
        final matchesBathrooms = property.bathrooms >= _minBathrooms;
        
        final matchesFurnished = _furnished == null || property.isFurnished == _furnished;
        
        return matchesSearch &&
            matchesLocation &&
            matchesPrice &&
            matchesType &&
            matchesBedrooms &&
            matchesBathrooms &&
            matchesFurnished;
      }).toList();
    });
  }

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _selectedLocation = '';
      _minPrice = 0;
      _maxPrice = 10000;
      _selectedPropertyType = '';
      _minBedrooms = 0;
      _minBathrooms = 0;
      _furnished = null;
      _filteredProperties = _properties;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000428),
      appBar: AppBar(
        title: const Text(
          'Search Properties',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
        backgroundColor: const Color(0xFF000428),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          FadeTransition(
            opacity: _fadeAnimation,
            child: ScaleTransition(
              scale: _controller.drive(
                CurveTween(curve: Curves.elasticOut),
              ),
              child: IconButton(
                icon: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: _showFilters 
                        ? const LinearGradient(
                            colors: [
                              Color(0xFF00B4DB),
                              Color(0xFF0083B0),
                            ],
                          )
                        : null,
                    color: _showFilters ? null : Colors.grey[800],
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(
                    _showFilters ? Icons.filter_list_off : Icons.filter_list,
                    color: _showFilters ? Colors.white : Colors.white70,
                    size: 20,
                  ),
                ),
                onPressed: () {
                  setState(() {
                    _showFilters = !_showFilters;
                  });
                },
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Search Bar
          FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.3),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: _controller,
                curve: const Interval(0.2, 1.0),
              )),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF001E3C),
                        Color(0xFF003366),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Search by title, location, or description...',
                      hintStyle: const TextStyle(color: Colors.white54),
                      prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF00B4DB)),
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
                        borderSide: const BorderSide(color: Color(0xFF00B4DB), width: 2),
                      ),
                      filled: true,
                      fillColor: Colors.transparent,
                      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.clear_rounded, color: Color(0xFF00B4DB)),
                        onPressed: () {
                          _searchController.clear();
                          _searchProperties();
                        },
                      ),
                    ),
                    onChanged: (value) => _searchProperties(),
                  ),
                ),
              ),
            ),
          ),

          // Filters Section
          if (_showFilters) ...[
            FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, -0.3),
                  end: Offset.zero,
                ).animate(CurvedAnimation(
                  parent: _controller,
                  curve: const Interval(0.3, 1.0),
                )),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF001E3C),
                        Color(0xFF003366),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: FilterWidget(
                    selectedLocation: _selectedLocation,
                    minPrice: _minPrice,
                    maxPrice: _maxPrice,
                    selectedPropertyType: _selectedPropertyType,
                    minBedrooms: _minBedrooms,
                    minBathrooms: _minBathrooms,
                    furnished: _furnished,
                    onLocationChanged: (location) {
                      setState(() {
                        _selectedLocation = location;
                      });
                      _searchProperties();
                    },
                    onPriceChanged: (value) {
                      setState(() {
                        _minPrice = value as double;
                      });
                      _searchProperties();
                    },
                    onPropertyTypeChanged: (type) {
                      setState(() {
                        _selectedPropertyType = type;
                      });
                      _searchProperties();
                    },
                    onBedroomsChanged: (bedrooms) {
                      setState(() {
                        _minBedrooms = bedrooms;
                      });
                      _searchProperties();
                    },
                    onBathroomsChanged: (bathrooms) {
                      setState(() {
                        _minBathrooms = bathrooms;
                      });
                      _searchProperties();
                    },
                    onFurnishedChanged: (furnished) {
                      setState(() {
                        _furnished = furnished;
                      });
                      _searchProperties();
                    },
                    onClearFilters: _clearFilters,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Results Section
          Expanded(
            child: _isLoading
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
                : _filteredProperties.isEmpty
                    ? FadeTransition(
                        opacity: _fadeAnimation,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 120,
                                height: 120,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF001E3C),
                                      Color(0xFF003366),
                                    ],
                                  ),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.3),
                                      blurRadius: 15,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.search_off_rounded,
                                  size: 50,
                                  color: Color(0xFF00B4DB),
                                ),
                              ),
                              const SizedBox(height: 24),
                              const Text(
                                'No properties found',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 40),
                                child: Text(
                                  'Try adjusting your search criteria or filters to find more properties',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14,
                                    height: 1.4,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              const SizedBox(height: 20),
                              ElevatedButton(
                                onPressed: _clearFilters,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shadowColor: Colors.transparent,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: Ink(
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFF00B4DB),
                                        Color(0xFF0083B0),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.blue.withOpacity(0.4),
                                        blurRadius: 10,
                                        offset: const Offset(0, 5),
                                      ),
                                    ],
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                    child: const Text(
                                      'Clear All Filters',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : FadeTransition(
                        opacity: _fadeAnimation,
                        child: RefreshIndicator(
                          backgroundColor: const Color(0xFF00B4DB),
                          color: Colors.white,
                          onRefresh: _loadProperties,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: GridView.builder(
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
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}