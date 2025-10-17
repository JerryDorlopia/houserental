import 'package:flutter/material.dart';
import '../../../data/models/property_model.dart';

class PropertyComparisonScreen extends StatefulWidget {
  final List<PropertyModel> properties;

  const PropertyComparisonScreen({Key? key, required this.properties}) : super(key: key);

  @override
  _PropertyComparisonScreenState createState() => _PropertyComparisonScreenState();
}

class _PropertyComparisonScreenState extends State<PropertyComparisonScreen> with SingleTickerProviderStateMixin {
  // Animation controllers
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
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

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
                                'Compare Properties',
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

                  // Property Count
                  SlideTransition(
                    position: _slideAnimation,
                    child: FadeTransition(
                      opacity: _fadeAnimation,
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Color(0xFF00B4DB),
                                Color(0xFF0083B0),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.blue.withOpacity(0.4),
                                blurRadius: 8,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Text(
                            '${widget.properties.length} Properties Compared',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 16),

                  Expanded(
                    child: RefreshIndicator(
                      backgroundColor: Color(0xFF004e92),
                      color: Colors.white,
                      onRefresh: () async {
                        // Refresh logic if needed
                      },
                      child: ListView(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        children: [
                          // Basic Features Comparison
                          SlideTransition(
                            position: _slideAnimation,
                            child: FadeTransition(
                              opacity: _fadeAnimation,
                              child: _buildComparisonTable(),
                            ),
                          ),

                          SizedBox(height: 16),

                          // Amenities Comparison
                          SlideTransition(
                            position: _slideAnimation,
                            child: FadeTransition(
                              opacity: _fadeAnimation,
                              child: _buildAmenitiesComparison(),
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

  Widget _buildComparisonTable() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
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
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Container(
            constraints: BoxConstraints(
              minWidth: MediaQuery.of(context).size.width - 32,
            ),
            child: DataTable(
              headingRowColor: MaterialStateProperty.all(Colors.white.withOpacity(0.1)),
              dataRowColor: MaterialStateProperty.resolveWith<Color>((Set<MaterialState> states) {
                return Colors.transparent;
              }),
              dividerThickness: 1,
              dataRowHeight: 60,
              headingRowHeight: 70,
              columns: [
                DataColumn(
                  label: Container(
                    padding: EdgeInsets.all(8),
                    child: Text(
                      'Feature',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                ...widget.properties.asMap().entries.map((entry) {
                  final index = entry.key;
                  final property = entry.value;
                  final colors = [
                    Color(0xFF00B4DB),
                    Color(0xFF4CAF50),
                    Color(0xFFFF9800),
                    Color(0xFF9C27B0),
                    Color(0xFFF44336),
                  ];
                  final color = colors[index % colors.length];
                  
                  return DataColumn(
                    label: Container(
                      constraints: BoxConstraints(maxWidth: 120),
                      padding: EdgeInsets.all(8),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            property.title.split(' ').take(2).join(' '),
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                            maxLines: 2,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ],
              rows: [
                _buildComparisonRow('Price', widget.properties.map((p) => '\$${p.price.toStringAsFixed(0)}/mo').toList(), Icons.attach_money),
                _buildComparisonRow('Location', widget.properties.map((p) => p.location.split(',').first).toList(), Icons.location_on),
                _buildComparisonRow('Type', widget.properties.map((p) => p.propertyType).toList(), Icons.category),
                _buildComparisonRow('Bedrooms', widget.properties.map((p) => '${p.bedrooms} bed').toList(), Icons.hotel),
                _buildComparisonRow('Bathrooms', widget.properties.map((p) => '${p.bathrooms} bath').toList(), Icons.bathtub),
                _buildComparisonRow('Area', widget.properties.map((p) => '${p.area} sq ft').toList(), Icons.square_foot),
                _buildComparisonRow('Furnished', widget.properties.map((p) => p.isFurnished ? 'Yes' : 'No').toList(), Icons.weekend),
                _buildComparisonRow('Status', widget.properties.map((p) => p.isAvailable ? 'Available' : 'Rented').toList(), Icons.circle),
              ],
            ),
          ),
        ),
      ),
    );
  }

  DataRow _buildComparisonRow(String label, List<String> values, IconData icon) {
    return DataRow(
      cells: [
        DataCell(
          Container(
            padding: EdgeInsets.all(8),
            child: Row(
              children: [
                Icon(icon, size: 16, color: Color(0xFF00B4DB)),
                SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
        ...values.asMap().entries.map((entry) {
          final index = entry.key;
          final value = entry.value;
          final colors = [
            Color(0xFF00B4DB),
            Color(0xFF4CAF50),
            Color(0xFFFF9800),
            Color(0xFF9C27B0),
            Color(0xFFF44336),
          ];
          final color = colors[index % colors.length];
          
          return DataCell(
            Container(
              padding: EdgeInsets.all(8),
              child: Text(
                value,
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          );
        }).toList(),
      ],
    );
  }

  Widget _buildAmenitiesComparison() {
    final amenities = _getAllAmenities();
    
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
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
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.emoji_objects, color: Color(0xFF00B4DB)),
                SizedBox(width: 8),
                Text(
                  'Amenities Comparison',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            
            // Property headers
            Container(
              padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(
                      'Amenity',
                      style: TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  ...widget.properties.asMap().entries.map((entry) {
                    final index = entry.key;
                    final property = entry.value;
                    final colors = [
                      Color(0xFF00B4DB),
                      Color(0xFF4CAF50),
                      Color(0xFFFF9800),
                      Color(0xFF9C27B0),
                      Color(0xFFF44336),
                    ];
                    final color = colors[index % colors.length];
                    
                    return Expanded(
                      child: Column(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'P${index + 1}',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
            
            SizedBox(height: 12),
            
            // Amenities list
            ...amenities.map((amenity) {
              return Container(
                margin: EdgeInsets.only(bottom: 8),
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withOpacity(0.1)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        amenity,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    ...widget.properties.map((property) {
                      final hasAmenity = property.amenities.contains(amenity);
                      return Expanded(
                        child: Icon(
                          hasAmenity ? Icons.check_circle : Icons.remove_circle,
                          color: hasAmenity ? Color(0xFF4CAF50) : Colors.red.withOpacity(0.6),
                          size: 20,
                        ),
                      );
                    }).toList(),
                  ],
                ),
              );
            }).toList(),
            
            // Legend
            Container(
              margin: EdgeInsets.only(top: 16),
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Row(
                    children: [
                      Icon(Icons.check_circle, size: 16, color: Color(0xFF4CAF50)),
                      SizedBox(width: 4),
                      Text(
                        'Available',
                        style: TextStyle(color: Colors.white70, fontSize: 10),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Icon(Icons.remove_circle, size: 16, color: Colors.red.withOpacity(0.6)),
                      SizedBox(width: 4),
                      Text(
                        'Not Available',
                        style: TextStyle(color: Colors.white70, fontSize: 10),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<String> _getAllAmenities() {
    final allAmenities = <String>{};
    for (final property in widget.properties) {
      allAmenities.addAll(property.amenities);
    }
    return allAmenities.toList()..sort();
  }
}