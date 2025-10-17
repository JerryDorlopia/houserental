import 'dart:convert';
import 'package:flutter/material.dart';
import '../../../data/models/property_model.dart';
import '../screens/property_detail_screen.dart';

class PropertyCard extends StatelessWidget {
  final PropertyModel property;

  const PropertyCard({Key? key, required this.property}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => 
                PropertyDetailScreen(property: property),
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
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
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
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Property Image with error handling
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
              child: property.images.isNotEmpty
                  ? _buildPropertyImage(property.images.first)
                  : Container(
                      height: 120,
                      width: double.infinity,
                      color: const Color(0xFF001E3C),
                      child: const Center(
                        child: Icon(
                          Icons.home_work_rounded,
                          size: 40,
                          color: Color(0xFF00B4DB),
                        ),
                      ),
                    ),
            ),
            
            // Property Details - Fixed overflow by using Expanded and constraining content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          property.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          property.location.split(',').first, // Show only first part of location
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 12,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 8),
                    
                    // Bedrooms and Bathrooms
                    Row(
                      children: [
                        Icon(Icons.hotel_rounded, size: 14, color: Colors.white.withOpacity(0.7)),
                        const SizedBox(width: 4),
                        Text(
                          '${property.bedrooms} bed',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.7),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Icon(Icons.bathtub_rounded, size: 14, color: Colors.white.withOpacity(0.7)),
                        const SizedBox(width: 4),
                        Text(
                          '${property.bathrooms} bath',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 8),
                    
                    // Price and Type
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            '\$${property.price.toStringAsFixed(0)}/month',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF00B4DB),
                              fontSize: 14, // Slightly smaller
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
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
    );
  }

  // Helper method to safely build property images
  Widget _buildPropertyImage(String base64Image) {
    try {
      return Container(
        height: 120,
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
        height: 120,
        width: double.infinity,
        color: const Color(0xFF001E3C),
        child: const Center(
          child: Icon(
            Icons.home_work_rounded,
            size: 40,
            color: Color(0xFF00B4DB),
          ),
        ),
      );
    }
  }
}