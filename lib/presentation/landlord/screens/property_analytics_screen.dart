import 'package:flutter/material.dart';
import '../../../data/repositories/property_repository.dart';
import '../../../data/repositories/booking_repository.dart';
import '../../../data/models/property_model.dart';
import '../../../data/models/booking_model.dart';

class PropertyAnalyticsScreen extends StatefulWidget {
  @override
  _PropertyAnalyticsScreenState createState() => _PropertyAnalyticsScreenState();
}

class _PropertyAnalyticsScreenState extends State<PropertyAnalyticsScreen> with SingleTickerProviderStateMixin {
  final PropertyRepository _propertyRepository = PropertyRepository();
  final BookingRepository _bookingRepository = BookingRepository();
  
  List<PropertyModel> _properties = [];
  List<BookingModel> _bookings = [];
  bool _isLoading = true;

  // Animation controllers
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _loadData();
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
      curve: const Interval(0.0, 0.6, curve: Curves.easeIn),
    ));

    _scaleAnimation = Tween<double>(
      begin: 0.9,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.2, 0.8, curve: Curves.elasticOut),
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
    ));

    _controller.forward();
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // In real app, get landlord ID from auth
      final landlordId = 'landlord_1';
      final properties = await _propertyRepository.getLandlordProperties(landlordId);
      final bookings = await _bookingRepository.getLandlordBookings(landlordId);
      
      setState(() {
        _properties = properties;
        _bookings = bookings;
      });
    } catch (e) {
      _showErrorSnackBar('Error loading analytics: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  AnalyticsData _calculateAnalytics() {
    final totalProperties = _properties.length;
    final availableProperties = _properties.where((p) => p.isAvailable).length;
    final rentedProperties = _properties.where((p) => !p.isAvailable).length;
    
    final totalBookings = _bookings.length;
    final pendingBookings = _bookings.where((b) => b.status == 'pending').length;
    final approvedBookings = _bookings.where((b) => b.status == 'approved').length;
    final rejectedBookings = _bookings.where((b) => b.status == 'rejected').length;
    
    final totalRevenue = _bookings
        .where((b) => b.status == 'approved')
        .fold(0.0, (sum, booking) => sum + booking.totalAmount);
    
    // Property type distribution
    final propertyTypeCount = <String, int>{};
    for (final property in _properties) {
      propertyTypeCount[property.propertyType] = 
          (propertyTypeCount[property.propertyType] ?? 0) + 1;
    }

    // Monthly revenue (mock data for demo)
    final monthlyRevenue = [
      {'month': 'Jan', 'revenue': 4500.0},
      {'month': 'Feb', 'revenue': 5200.0},
      {'month': 'Mar', 'revenue': 4800.0},
      {'month': 'Apr', 'revenue': 6100.0},
      {'month': 'May', 'revenue': 5800.0},
      {'month': 'Jun', 'revenue': 6500.0},
    ];

    return AnalyticsData(
      totalProperties: totalProperties,
      availableProperties: availableProperties,
      rentedProperties: rentedProperties,
      totalBookings: totalBookings,
      pendingBookings: pendingBookings,
      approvedBookings: approvedBookings,
      rejectedBookings: rejectedBookings,
      totalRevenue: totalRevenue,
      propertyTypeCount: propertyTypeCount,
      monthlyRevenue: monthlyRevenue,
    );
  }

  Widget _buildMetricCard(String title, String value, IconData icon, Color color) {
    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Container(
          width: 110,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                color.withOpacity(0.3),
                color.withOpacity(0.1),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 20, color: Colors.white),
                ),
                SizedBox(height: 8),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 4),
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusItem(String status, int count, Color color) {
    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Container(
          margin: EdgeInsets.symmetric(vertical: 6),
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(0.5),
                      blurRadius: 4,
                    ),
                  ],
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  status,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF00B4DB),
                      Color(0xFF0083B0),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final analytics = _calculateAnalytics();

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF000428),
              Color(0xFF004e92),
              Color(0xFF000000),
            ],
            stops: [0.0, 0.6, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // Animated background elements
            Positioned(
              top: -50,
              right: -30,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.blue.withOpacity(0.1),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            
            Positioned(
              bottom: -80,
              left: -40,
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.blueAccent.withOpacity(0.05),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),

            SafeArea(
              child: Column(
                children: [
                  // Header
                  SlideTransition(
                    position: _slideAnimation,
                    child: FadeTransition(
                      opacity: _fadeAnimation,
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Row(
                          children: [
                            GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: Container(
                                padding: EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(Icons.arrow_back, color: Colors.white),
                              ),
                            ),
                            SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                'Property Analytics',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 8),

                  // Summary Card
                  SlideTransition(
                    position: _slideAnimation,
                    child: FadeTransition(
                      opacity: _fadeAnimation,
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Container(
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFF00B4DB).withOpacity(0.3),
                                Color(0xFF0083B0).withOpacity(0.1),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white.withOpacity(0.2)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 15,
                                offset: Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Color(0xFF00B4DB),
                                      Color(0xFF0083B0),
                                    ],
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(Icons.analytics, color: Colors.white),
                              ),
                              SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Portfolio Overview',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 16,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      '${analytics.totalProperties} properties • \$${analytics.totalRevenue.toStringAsFixed(0)} revenue',
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 16),

                  Expanded(
                    child: _isLoading
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(
                                      colors: [
                                        Color(0xFF00B4DB),
                                        Color(0xFF0083B0),
                                      ],
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.blue.withOpacity(0.4),
                                        blurRadius: 10,
                                        spreadRadius: 2,
                                      ),
                                    ],
                                  ),
                                  child: Padding(
                                    padding: EdgeInsets.all(12.0),
                                    child: CircularProgressIndicator(
                                      strokeWidth: 3,
                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                      backgroundColor: Colors.transparent,
                                    ),
                                  ),
                                ),
                                SizedBox(height: 16),
                                Text(
                                  'Loading Analytics...',
                                  style: TextStyle(
                                    color: Colors.white60,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : RefreshIndicator(
                            backgroundColor: Color(0xFF004e92),
                            color: Colors.white,
                            onRefresh: _loadData,
                            child: ListView(
                              padding: EdgeInsets.symmetric(vertical: 8),
                              children: [
                                // Key Metrics
                                SlideTransition(
                                  position: _slideAnimation,
                                  child: FadeTransition(
                                    opacity: _fadeAnimation,
                                    child: Padding(
                                      padding: EdgeInsets.all(16),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Key Metrics',
                                            style: TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                            ),
                                          ),
                                          SizedBox(height: 12),
                                          Wrap(
                                            spacing: 12,
                                            runSpacing: 12,
                                            children: [
                                              _buildMetricCard(
                                                'Total Properties',
                                                analytics.totalProperties.toString(),
                                                Icons.home,
                                                Colors.blue,
                                              ),
                                              _buildMetricCard(
                                                'Available',
                                                analytics.availableProperties.toString(),
                                                Icons.home_work,
                                                Colors.green,
                                              ),
                                              _buildMetricCard(
                                                'Rented',
                                                analytics.rentedProperties.toString(),
                                                Icons.king_bed,
                                                Colors.orange,
                                              ),
                                              _buildMetricCard(
                                                'Total Revenue',
                                                '\$${analytics.totalRevenue.toStringAsFixed(0)}',
                                                Icons.attach_money,
                                                Colors.purple,
                                              ),
                                              _buildMetricCard(
                                                'Approved',
                                                analytics.approvedBookings.toString(),
                                                Icons.check_circle,
                                                Colors.teal,
                                              ),
                                              _buildMetricCard(
                                                'Pending',
                                                analytics.pendingBookings.toString(),
                                                Icons.pending,
                                                Colors.amber,
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),

                                // Property Type Distribution
                                SlideTransition(
                                  position: _slideAnimation,
                                  child: FadeTransition(
                                    opacity: _fadeAnimation,
                                    child: Container(
                                      margin: EdgeInsets.all(16),
                                      padding: EdgeInsets.all(20),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            Colors.white.withOpacity(0.1),
                                            Colors.white.withOpacity(0.05),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(color: Colors.white.withOpacity(0.2)),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.3),
                                            blurRadius: 15,
                                            offset: Offset(0, 5),
                                          ),
                                        ],
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Icon(Icons.pie_chart, color: Color(0xFF00B4DB)),
                                              SizedBox(width: 8),
                                              Text(
                                                'Property Type Distribution',
                                                style: TextStyle(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.w700,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 16),
                                          ...analytics.propertyTypeCount.entries.map((entry) {
                                            final percentage = (entry.value / analytics.totalProperties) * 100;
                                            return Padding(
                                              padding: EdgeInsets.symmetric(vertical: 8),
                                              child: Column(
                                                children: [
                                                  Row(
                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                    children: [
                                                      Expanded(
                                                        child: Text(
                                                          entry.key,
                                                          style: TextStyle(
                                                            color: Colors.white,
                                                            fontWeight: FontWeight.w500,
                                                          ),
                                                        ),
                                                      ),
                                                      Text(
                                                        '${entry.value} (${percentage.toStringAsFixed(1)}%)',
                                                        style: TextStyle(
                                                          color: Colors.white70,
                                                          fontWeight: FontWeight.w600,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  SizedBox(height: 6),
                                                  Container(
                                                    height: 6,
                                                    child: ClipRRect(
                                                      borderRadius: BorderRadius.circular(3),
                                                      child: LinearProgressIndicator(
                                                        value: entry.value / analytics.totalProperties,
                                                        backgroundColor: Colors.white.withOpacity(0.1),
                                                        color: Color(0xFF00B4DB),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            );
                                          }).toList(),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),

                                // Booking Status Distribution
                                SlideTransition(
                                  position: _slideAnimation,
                                  child: FadeTransition(
                                    opacity: _fadeAnimation,
                                    child: Container(
                                      margin: EdgeInsets.all(16),
                                      padding: EdgeInsets.all(20),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            Colors.white.withOpacity(0.1),
                                            Colors.white.withOpacity(0.05),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(color: Colors.white.withOpacity(0.2)),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.3),
                                            blurRadius: 15,
                                            offset: Offset(0, 5),
                                          ),
                                        ],
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Icon(Icons.bar_chart, color: Color(0xFF00B4DB)),
                                              SizedBox(width: 8),
                                              Text(
                                                'Booking Status',
                                                style: TextStyle(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.w700,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 16),
                                          _buildStatusItem('Approved', analytics.approvedBookings, Colors.green),
                                          _buildStatusItem('Pending', analytics.pendingBookings, Colors.orange),
                                          _buildStatusItem('Rejected', analytics.rejectedBookings, Colors.red),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),

                                // Revenue Chart (Mock)
                                SlideTransition(
                                  position: _slideAnimation,
                                  child: FadeTransition(
                                    opacity: _fadeAnimation,
                                    child: Container(
                                      margin: EdgeInsets.all(16),
                                      padding: EdgeInsets.all(20),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            Colors.white.withOpacity(0.1),
                                            Colors.white.withOpacity(0.05),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(color: Colors.white.withOpacity(0.2)),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.3),
                                            blurRadius: 15,
                                            offset: Offset(0, 5),
                                          ),
                                        ],
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Icon(Icons.trending_up, color: Color(0xFF00B4DB)),
                                              SizedBox(width: 8),
                                              Text(
                                                'Monthly Revenue Trend',
                                                style: TextStyle(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.w700,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 16),
                                          Container(
                                            height: 200,
                                            child: ListView.builder(
                                              scrollDirection: Axis.horizontal,
                                              itemCount: analytics.monthlyRevenue.length,
                                              itemBuilder: (context, index) {
                                                final data = analytics.monthlyRevenue[index];
                                                final revenue = data['revenue'] as double;
                                                final maxRevenue = analytics.monthlyRevenue
                                                    .map((m) => m['revenue'] as double)
                                                    .reduce((a, b) => a > b ? a : b);
                                                
                                                return Container(
                                                  width: 60,
                                                  margin: EdgeInsets.only(right: 16),
                                                  child: Column(
                                                    mainAxisAlignment: MainAxisAlignment.end,
                                                    children: [
                                                      Container(
                                                        padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                                        decoration: BoxDecoration(
                                                          color: Colors.black.withOpacity(0.5),
                                                          borderRadius: BorderRadius.circular(4),
                                                        ),
                                                        child: Text(
                                                          '\$${(revenue / 1000).toStringAsFixed(1)}K',
                                                          style: TextStyle(
                                                            color: Colors.white,
                                                            fontSize: 10,
                                                            fontWeight: FontWeight.w600,
                                                          ),
                                                        ),
                                                      ),
                                                      SizedBox(height: 4),
                                                      Container(
                                                        height: (revenue / maxRevenue) * 150,
                                                        width: 30,
                                                        decoration: BoxDecoration(
                                                          gradient: LinearGradient(
                                                            begin: Alignment.bottomCenter,
                                                            end: Alignment.topCenter,
                                                            colors: [
                                                              Color(0xFF00B4DB),
                                                              Color(0xFF0083B0),
                                                            ],
                                                          ),
                                                          borderRadius: BorderRadius.circular(4),
                                                          boxShadow: [
                                                            BoxShadow(
                                                              color: Colors.blue.withOpacity(0.4),
                                                              blurRadius: 6,
                                                              offset: Offset(0, 3),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                      SizedBox(height: 8),
                                                      Text(
                                                        data['month'] as String,
                                                        style: TextStyle(
                                                          color: Colors.white70,
                                                          fontSize: 12,
                                                          fontWeight: FontWeight.w600,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),

                                SizedBox(height: 20),
                              ],
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AnalyticsData {
  final int totalProperties;
  final int availableProperties;
  final int rentedProperties;
  final int totalBookings;
  final int pendingBookings;
  final int approvedBookings;
  final int rejectedBookings;
  final double totalRevenue;
  final Map<String, int> propertyTypeCount;
  final List<Map<String, dynamic>> monthlyRevenue;

  AnalyticsData({
    required this.totalProperties,
    required this.availableProperties,
    required this.rentedProperties,
    required this.totalBookings,
    required this.pendingBookings,
    required this.approvedBookings,
    required this.rejectedBookings,
    required this.totalRevenue,
    required this.propertyTypeCount,
    required this.monthlyRevenue,
  });
}