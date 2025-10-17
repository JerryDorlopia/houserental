import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';

class FilterWidget extends StatefulWidget {
  final String selectedLocation;
  final double minPrice;
  final double maxPrice;
  final String selectedPropertyType;
  final int minBedrooms;
  final int minBathrooms;
  final bool? furnished;
  final ValueChanged<String> onLocationChanged;
  final ValueChanged<RangeValues> onPriceChanged;
  final ValueChanged<String> onPropertyTypeChanged;
  final ValueChanged<int> onBedroomsChanged;
  final ValueChanged<int> onBathroomsChanged;
  final ValueChanged<bool?> onFurnishedChanged;
  final VoidCallback onClearFilters;

  const FilterWidget({
    Key? key,
    required this.selectedLocation,
    required this.minPrice,
    required this.maxPrice,
    required this.selectedPropertyType,
    required this.minBedrooms,
    required this.minBathrooms,
    required this.furnished,
    required this.onLocationChanged,
    required this.onPriceChanged,
    required this.onPropertyTypeChanged,
    required this.onBedroomsChanged,
    required this.onBathroomsChanged,
    required this.onFurnishedChanged,
    required this.onClearFilters,
  }) : super(key: key);

  @override
  _FilterWidgetState createState() => _FilterWidgetState();
}

class _FilterWidgetState extends State<FilterWidget> {
  late RangeValues _priceRange;

  @override
  void initState() {
    super.initState();
    _priceRange = RangeValues(widget.minPrice, widget.maxPrice);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        border: Border(
          bottom: BorderSide(color: Colors.grey[300]!),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Filters',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              TextButton(
                onPressed: widget.onClearFilters,
                child: Text('Clear All'),
              ),
            ],
          ),
          SizedBox(height: 16),
          Text('Location', style: TextStyle(fontWeight: FontWeight.bold)),
          DropdownButtonFormField<String>(
            value: widget.selectedLocation.isEmpty ? null : widget.selectedLocation,
            items: [
              DropdownMenuItem(value: '', child: Text('All Locations')),
              ...AppConstants.districts.map((location) {
                return DropdownMenuItem(value: location, child: Text(location));
              }),
            ],
            onChanged: (value) => widget.onLocationChanged(value ?? ''),
            decoration: InputDecoration(border: OutlineInputBorder()),
          ),
          SizedBox(height: 16),
          Text('Price Range: \$${_priceRange.start.round()} - \$${_priceRange.end.round()}',
              style: TextStyle(fontWeight: FontWeight.bold)),
          RangeSlider(
            values: _priceRange,
            min: 0,
            max: 10000,
            divisions: 100,
            labels: RangeLabels(
              '\$${_priceRange.start.round()}',
              '\$${_priceRange.end.round()}',
            ),
            onChanged: (values) {
              setState(() {
                _priceRange = values;
              });
              widget.onPriceChanged(values);
            },
          ),
          SizedBox(height: 16),
          Text('Property Type', style: TextStyle(fontWeight: FontWeight.bold)),
          DropdownButtonFormField<String>(
            value: widget.selectedPropertyType.isEmpty ? null : widget.selectedPropertyType,
            items: [
              DropdownMenuItem(value: '', child: Text('All Types')),
              ...AppConstants.propertyTypes.map((type) {
                return DropdownMenuItem(value: type, child: Text(type));
              }),
            ],
            onChanged: (value) => widget.onPropertyTypeChanged(value ?? ''),
            decoration: InputDecoration(border: OutlineInputBorder()),
          ),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Min Bedrooms', style: TextStyle(fontWeight: FontWeight.bold)),
                    DropdownButtonFormField<int>(
                      value: widget.minBedrooms,
                      items: [0, 1, 2, 3, 4, 5].map((bedrooms) {
                        return DropdownMenuItem(
                          value: bedrooms,
                          child: Text(bedrooms == 0 ? 'Any' : '$bedrooms+'),
                        );
                      }).toList(),
                      onChanged: (value) => widget.onBedroomsChanged(value ?? 0),
                      decoration: InputDecoration(border: OutlineInputBorder()),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Min Bathrooms', style: TextStyle(fontWeight: FontWeight.bold)),
                    DropdownButtonFormField<int>(
                      value: widget.minBathrooms,
                      items: [0, 1, 2, 3, 4].map((bathrooms) {
                        return DropdownMenuItem(
                          value: bathrooms,
                          child: Text(bathrooms == 0 ? 'Any' : '$bathrooms+'),
                        );
                      }).toList(),
                      onChanged: (value) => widget.onBathroomsChanged(value ?? 0),
                      decoration: InputDecoration(border: OutlineInputBorder()),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Text('Furnishing', style: TextStyle(fontWeight: FontWeight.bold)),
          Row(
            children: [
              Expanded(
                child: RadioListTile<bool?>(
                  title: Text('Any'),
                  value: null,
                  groupValue: widget.furnished,
                  onChanged: widget.onFurnishedChanged,
                ),
              ),
              Expanded(
                child: RadioListTile<bool?>(
                  title: Text('Furnished'),
                  value: true,
                  groupValue: widget.furnished,
                  onChanged: widget.onFurnishedChanged,
                ),
              ),
              Expanded(
                child: RadioListTile<bool?>(
                  title: Text('Unfurnished'),
                  value: false,
                  groupValue: widget.furnished,
                  onChanged: widget.onFurnishedChanged,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}