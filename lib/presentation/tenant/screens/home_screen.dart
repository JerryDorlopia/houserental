import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:house_renting_app/presentation/auth/screens/login_screen.dart';
import 'package:house_renting_app/presentation/landlord/screens/landlord_dashboard.dart';
import 'package:house_renting_app/presentation/landlord/screens/add_property_screen.dart';
import 'package:house_renting_app/presentation/landlord/screens/manage_properties_screen.dart';
import 'package:house_renting_app/presentation/landlord/screens/booking_requests_screen.dart';
import 'package:house_renting_app/presentation/landlord/screens/property_analytics_screen.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/property_repository.dart';
import '../../../data/models/user_model.dart';
import '../../../data/models/property_model.dart';
import 'property_list_screen.dart';
import 'search_screen.dart';
import 'booking_history_screen.dart';
import 'property_comparison_screen.dart';
import 'virtual_tour_screen.dart';
import '../../common/screens/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  final AuthRepository _authRepository = AuthRepository();
  final PropertyRepository _propertyRepository = PropertyRepository();
  UserModel? _currentUser;
  int _currentIndex = 0;
  List<PropertyModel> _allProperties = [];
  
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _loadCurrentUser();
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

    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.2, 1.0, curve: Curves.elasticOut),
    ));

    _controller.forward();
  }

  Future<void> _loadCurrentUser() async {
    final user = await _authRepository.getCurrentUser();
    setState(() {
      _currentUser = user;
    });
  }

  Future<void> _loadProperties() async {
    try {
      final properties = await _propertyRepository.getProperties();
      setState(() {
        _allProperties = properties;
      });
    } catch (e) {
      print('Error loading properties: $e');
    }
  }

  Future<void> _signOut() async {
    await _authRepository.signOut();
    Navigator.pushAndRemoveUntil(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => LoginScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 600),
      ),
      (route) => false,
    );
  }

  Widget _buildUserSection() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF000428),
            Color(0xFF004e92),
            Color(0xFF005C97),
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: 40, bottom: 20, left: 16, right: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Avatar and Info
            Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF00B4DB),
                        Color(0xFF0083B0),
                      ],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.4),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _currentUser?.fullName ?? 'Welcome!',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _currentUser?.email ?? '',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _currentUser?.userType == 'landlord' ? '🏠 Landlord' : '👤 Tenant',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Welcome Message
            Text(
              _currentUser?.userType == 'landlord' 
                  ? 'Manage Your Properties'
                  : 'Find Your Perfect Home',
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
                fontWeight: FontWeight.w300,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isSelected = false,
    Color? iconColor,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFF00B4DB).withOpacity(0.2) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: isSelected ? Border.all(color: const Color(0xFF00B4DB)) : null,
      ),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            gradient: isSelected 
                ? const LinearGradient(
                    colors: [
                      Color(0xFF00B4DB),
                      Color(0xFF0083B0),
                    ],
                  )
                : null,
            color: isSelected ? null : Colors.grey[800],
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: isSelected ? Colors.white : (iconColor ?? Colors.white70),
            size: 20,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isSelected ? const Color(0xFF00B4DB) : Colors.white,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
        onTap: onTap,
      ),
    );
  }

  // Get the appropriate body based on user type and current index
  Widget _getBody() {
    final isLandlord = _currentUser?.userType == 'landlord';
    
    if (isLandlord) {
      // Landlord navigation
      switch (_currentIndex) {
        case 0:
          return LandlordDashboard();
        case 1:
          return PropertyListScreen();
        case 2:
          return BookingHistoryScreen();
        case 3:
          return _buildPropertyComparisonScreen();
        case 4:
          return _buildVirtualTourSelectionScreen();
        default:
          return LandlordDashboard();
      }
    } else {
      // Tenant navigation
      switch (_currentIndex) {
        case 0:
          return PropertyListScreen();
        case 1:
          return BookingHistoryScreen();
        case 2:
          return _buildPropertyComparisonScreen();
        case 3:
          return _buildVirtualTourSelectionScreen();
        default:
          return PropertyListScreen();
      }
    }
  }

  Widget _buildPropertyComparisonScreen() {
    if (_allProperties.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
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
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withOpacity(0.4),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(
                Icons.compare_arrows_rounded,
                size: 50,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Property Comparison',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Select properties to compare',
              style: TextStyle(
                fontSize: 18,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                // Navigate to property selection for comparison
                _showPropertySelectionForComparison();
              },
              child: const Text('Select Properties'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00B4DB),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      );
    }

    // For demo, show comparison with first 3 properties
    final propertiesToCompare = _allProperties.take(3).toList();
    return PropertyComparisonScreen(properties: propertiesToCompare);
  }

  Widget _buildVirtualTourSelectionScreen() {
    if (_allProperties.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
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
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withOpacity(0.4),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(
                Icons.video_camera_back_rounded,
                size: 50,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Virtual Tours',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Select a property for virtual tour',
              style: TextStyle(
                fontSize: 18,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                // Navigate to property selection for virtual tour
                _showPropertySelectionForVirtualTour();
              },
              child: const Text('Select Property'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00B4DB),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      );
    }

    // For demo, show virtual tour of first property
    return VirtualTourScreen(property: _allProperties.first);
  }

  void _showPropertySelectionForComparison() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.8,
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
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'Select Properties to Compare',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: _allProperties.length,
                itemBuilder: (context, index) {
                  final property = _allProperties[index];
                  return ListTile(
                    leading: property.images.isNotEmpty
                        ? Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              image: DecorationImage(
                                image: MemoryImage(_decodeBase64Image(property.images.first)),
                                fit: BoxFit.cover,
                              ),
                            ),
                          )
                        : Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: const Color(0xFF00B4DB),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.home, color: Colors.white),
                          ),
                    title: Text(
                      property.title,
                      style: const TextStyle(color: Colors.white),
                    ),
                    subtitle: Text(
                      '\$${property.price.toStringAsFixed(0)}/month',
                      style: const TextStyle(color: Colors.white70),
                    ),
                    trailing: const Icon(Icons.add, color: Colors.white),
                    onTap: () {
                      // Add property to comparison logic
                      Navigator.pop(context);
                      // For now, navigate directly with selected properties
                      final selectedProperties = [property];
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PropertyComparisonScreen(properties: selectedProperties),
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
    );
  }

  void _showPropertySelectionForVirtualTour() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.8,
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
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'Select Property for Virtual Tour',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: _allProperties.length,
                itemBuilder: (context, index) {
                  final property = _allProperties[index];
                  return ListTile(
                    leading: property.images.isNotEmpty
                        ? Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              image: DecorationImage(
                                image: MemoryImage(_decodeBase64Image(property.images.first)),
                                fit: BoxFit.cover,
                              ),
                            ),
                          )
                        : Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: const Color(0xFF00B4DB),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.home, color: Colors.white),
                          ),
                    title: Text(
                      property.title,
                      style: const TextStyle(color: Colors.white),
                    ),
                    subtitle: Text(
                      property.location,
                      style: const TextStyle(color: Colors.white70),
                    ),
                    trailing: const Icon(Icons.visibility, color: Colors.white),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => VirtualTourScreen(property: property),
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
    );
  }

  Uint8List _decodeBase64Image(String base64String) {
    try {
      return base64.decode(base64String);
    } catch (e) {
      // Return a placeholder image or handle error
      return Uint8List(0);
    }
  }

  // Get bottom navigation items based on user type
  List<BottomNavigationBarItem> _getBottomNavItems() {
    final isLandlord = _currentUser?.userType == 'landlord';
    
    if (isLandlord) {
      return [
        BottomNavigationBarItem(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: _currentIndex == 0
                ? BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF00B4DB),
                        Color(0xFF0083B0),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  )
                : null,
            child: const Icon(Icons.dashboard_rounded),
          ),
          label: 'Dashboard',
        ),
        BottomNavigationBarItem(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: _currentIndex == 1
                ? BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF00B4DB),
                        Color(0xFF0083B0),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  )
                : null,
            child: const Icon(Icons.home_work_rounded),
          ),
          label: 'Properties',
        ),
        BottomNavigationBarItem(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: _currentIndex == 2
                ? BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF00B4DB),
                        Color(0xFF0083B0),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  )
                : null,
            child: const Icon(Icons.history_rounded),
          ),
          label: 'Bookings',
        ),
        BottomNavigationBarItem(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: _currentIndex == 3
                ? BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF00B4DB),
                        Color(0xFF0083B0),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  )
                : null,
            child: const Icon(Icons.compare_arrows_rounded),
          ),
          label: 'Compare',
        ),
        BottomNavigationBarItem(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: _currentIndex == 4
                ? BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF00B4DB),
                        Color(0xFF0083B0),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  )
                : null,
            child: const Icon(Icons.video_camera_back_rounded),
          ),
          label: 'Tours',
        ),
      ];
    } else {
      return [
        BottomNavigationBarItem(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: _currentIndex == 0
                ? BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF00B4DB),
                        Color(0xFF0083B0),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  )
                : null,
            child: const Icon(Icons.home_rounded),
          ),
          label: 'Properties',
        ),
        BottomNavigationBarItem(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: _currentIndex == 1
                ? BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF00B4DB),
                        Color(0xFF0083B0),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  )
                : null,
            child: const Icon(Icons.history_rounded),
          ),
          label: 'Bookings',
        ),
        BottomNavigationBarItem(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: _currentIndex == 2
                ? BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF00B4DB),
                        Color(0xFF0083B0),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  )
                : null,
            child: const Icon(Icons.compare_arrows_rounded),
          ),
          label: 'Compare',
        ),
        BottomNavigationBarItem(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: _currentIndex == 3
                ? BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF00B4DB),
                        Color(0xFF0083B0),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  )
                : null,
            child: const Icon(Icons.video_camera_back_rounded),
          ),
          label: 'Tours',
        ),
      ];
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLandlord = _currentUser?.userType == 'landlord';

    return Scaffold(
      backgroundColor: const Color(0xFF000428),
      appBar: AppBar(
        title: FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Row(
              children: [
                Icon(
                  isLandlord ? Icons.business_rounded : Icons.home_work_rounded, 
                  color: const Color(0xFF00B4DB)
                ),
                const SizedBox(width: 8),
                Text(
                  isLandlord ? 'Landlord Portal' : 'HouseRent',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 20,
                  ),
                ),
              ],
            ),
          ),
        ),
        backgroundColor: const Color(0xFF000428),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          FadeTransition(
            opacity: _fadeAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: IconButton(
                icon: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF00B4DB),
                        Color(0xFF0083B0),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.search_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    PageRouteBuilder(
                      pageBuilder: (context, animation, secondaryAnimation) => SearchScreen(),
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
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: Drawer(
        backgroundColor: const Color(0xFF001233),
        child: Column(
          children: [
            _buildUserSection(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(8),
                children: [
                  // Common menus for all users
                  if (isLandlord) 
                    _buildDrawerItem(
                      icon: Icons.dashboard_rounded,
                      title: 'Dashboard',
                      onTap: () {
                        Navigator.pop(context);
                        setState(() {
                          _currentIndex = 0;
                        });
                      },
                      isSelected: _currentIndex == 0,
                    ),
                  
                  _buildDrawerItem(
                    icon: Icons.home_rounded,
                    title: 'Browse Properties',
                    onTap: () {
                      Navigator.pop(context);
                      setState(() {
                        _currentIndex = isLandlord ? 1 : 0;
                      });
                    },
                    isSelected: isLandlord ? _currentIndex == 1 : _currentIndex == 0,
                  ),
                  
                  _buildDrawerItem(
                    icon: Icons.history_rounded,
                    title: 'Booking History',
                    onTap: () {
                      Navigator.pop(context);
                      setState(() {
                        _currentIndex = isLandlord ? 2 : 1;
                      });
                    },
                    isSelected: isLandlord ? _currentIndex == 2 : _currentIndex == 1,
                  ),

                  // Property Comparison for all users
                  _buildDrawerItem(
                    icon: Icons.compare_arrows_rounded,
                    title: 'Property Comparison',
                    onTap: () {
                      Navigator.pop(context);
                      setState(() {
                        _currentIndex = isLandlord ? 3 : 2;
                      });
                    },
                    isSelected: isLandlord ? _currentIndex == 3 : _currentIndex == 2,
                    iconColor: const Color(0xFF4CAF50),
                  ),

                  // Virtual Tours for all users
                  _buildDrawerItem(
                    icon: Icons.video_camera_back_rounded,
                    title: 'Virtual Tours',
                    onTap: () {
                      Navigator.pop(context);
                      setState(() {
                        _currentIndex = isLandlord ? 4 : 3;
                      });
                    },
                    isSelected: isLandlord ? _currentIndex == 4 : _currentIndex == 3,
                    iconColor: const Color(0xFF9C27B0),
                  ),

                  // Landlord specific menus
                  if (isLandlord) ...[
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Divider(color: Colors.white24),
                    ),
                    
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: Text(
                        'PROPERTY MANAGEMENT',
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                    
                    _buildDrawerItem(
                      icon: Icons.add_home_work_rounded,
                      title: 'Add Property',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          PageRouteBuilder(
                            pageBuilder: (context, animation, secondaryAnimation) => AddPropertyScreen(),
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
                      iconColor: const Color(0xFF4CAF50),
                    ),
                    
                    _buildDrawerItem(
                      icon: Icons.manage_accounts_rounded,
                      title: 'Manage Properties',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          PageRouteBuilder(
                            pageBuilder: (context, animation, secondaryAnimation) => ManagePropertiesScreen(),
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
                      iconColor: const Color(0xFF2196F3),
                    ),
                    
                    _buildDrawerItem(
                      icon: Icons.request_quote_rounded,
                      title: 'Booking Requests',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          PageRouteBuilder(
                            pageBuilder: (context, animation, secondaryAnimation) => BookingRequestsScreen(),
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
                      iconColor: const Color(0xFFFF9800),
                    ),
                    
                    _buildDrawerItem(
                      icon: Icons.analytics_rounded,
                      title: 'Property Analytics',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          PageRouteBuilder(
                            pageBuilder: (context, animation, secondaryAnimation) => PropertyAnalyticsScreen(),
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
                      iconColor: const Color(0xFF9C27B0),
                    ),
                  ],
                  
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Divider(color: Colors.white24),
                  ),
                  
                  _buildDrawerItem(
                    icon: Icons.person_rounded,
                    title: 'Profile',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        PageRouteBuilder(
                          pageBuilder: (context, animation, secondaryAnimation) => ProfileScreen(),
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
                  ),
                  
                  _buildDrawerItem(
                    icon: Icons.logout_rounded,
                    title: 'Sign Out',
                    onTap: _signOut,
                    iconColor: Colors.red[300],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF000428),
              Color(0xFF001E3C),
              Color(0xFF000000),
            ],
            stops: [0.0, 0.6, 1.0],
          ),
        ),
        child: _getBody(),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFF000428).withOpacity(0.9),
              const Color(0xFF001E3C).withOpacity(0.9),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: const Color(0xFF00B4DB),
          unselectedItemColor: Colors.white70,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
          type: BottomNavigationBarType.fixed,
          items: _getBottomNavItems(),
        ),
      ),
    );
  }
}