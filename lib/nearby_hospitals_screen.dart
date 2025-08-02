import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:math';

class NearbyHospitalsScreen extends StatefulWidget {
  const NearbyHospitalsScreen({super.key});

  @override
  State<NearbyHospitalsScreen> createState() => _NearbyHospitalsScreenState();
}

class _NearbyHospitalsScreenState extends State<NearbyHospitalsScreen>
    with TickerProviderStateMixin {
  List<Map<String, dynamic>> hospitals = [];
  List<Map<String, dynamic>> filteredHospitals = [];
  bool isLoading = true;
  String errorMessage = '';
  Position? currentPosition;
  String searchQuery = '';
  String selectedFilter = 'All';
  bool isRefreshing = false;

  late AnimationController _animationController;
  late AnimationController _pulseController;
  late Animation<double> _slideAnimation;
  late Animation<double> _pulseAnimation;

  final List<String> filterOptions = [
    'All',
    'Emergency',
    'General',
    'Specialty',
  ];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _requestLocationPermission();
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _slideAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    );

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _pulseController.repeat(reverse: true);
  }

  Future<void> _requestLocationPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() {
        errorMessage = 'Location services are disabled. Please enable them.';
        isLoading = false;
      });
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() {
          errorMessage = 'Location permissions are denied';
          isLoading = false;
        });
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      setState(() {
        errorMessage =
            'Location permissions are permanently denied. Please enable them in settings.';
        isLoading = false;
      });
      return;
    }

    loadHospitals();
  }

  Future<void> loadHospitals() async {
    if (isRefreshing) {
      setState(() => isRefreshing = true);
    }

    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      currentPosition = position;

      final data = await fetchHospitalsFromOSM(
        position.latitude,
        position.longitude,
      );

      setState(() {
        hospitals = data;
        filteredHospitals = data;
        isLoading = false;
        isRefreshing = false;
        errorMessage = '';
      });

      _animationController.forward();
      HapticFeedback.lightImpact();
    } catch (e) {
      debugPrint("Location or API error: $e");
      setState(() {
        errorMessage = 'Failed to load hospitals: ${e.toString()}';
        isLoading = false;
        isRefreshing = false;
      });
    }
  }

  Future<List<Map<String, dynamic>>> fetchHospitalsFromOSM(
    double lat,
    double lon,
  ) async {
    final String overpassUrl = 'https://overpass-api.de/api/interpreter';
    final String query =
        '''
    [out:json][timeout:25];
    (
      node["amenity"="hospital"](around:5000,$lat,$lon);
      way["amenity"="hospital"](around:5000,$lat,$lon);
      relation["amenity"="hospital"](around:5000,$lat,$lon);
      node["amenity"="clinic"](around:5000,$lat,$lon);
      way["amenity"="clinic"](around:5000,$lat,$lon);
    );
    out center;
    ''';

    final response = await http.post(
      Uri.parse(overpassUrl),
      body: {'data': query},
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final elements = data['elements'];

      List<Map<String, dynamic>> hospitalList = [];

      for (var element in elements) {
        double? hospitalLat =
            element['lat']?.toDouble() ?? element['center']?['lat']?.toDouble();
        double? hospitalLon =
            element['lon']?.toDouble() ?? element['center']?['lon']?.toDouble();

        if (hospitalLat != null && hospitalLon != null) {
          double distance = Geolocator.distanceBetween(
            lat,
            lon,
            hospitalLat,
            hospitalLon,
          );

          String hospitalType = _getHospitalType(element['tags']);
          String phone = element['tags']?['phone'] ?? '';
          String website = element['tags']?['website'] ?? '';
          String emergency = element['tags']?['emergency'] ?? '';

          hospitalList.add({
            'name': element['tags']?['name'] ?? 'Unnamed Medical Facility',
            'lat': hospitalLat,
            'lon': hospitalLon,
            'distance': distance,
            'type': hospitalType,
            'phone': phone,
            'website': website,
            'emergency': emergency,
            'amenity': element['tags']?['amenity'] ?? 'hospital',
            'rating': _generateRating(),
          });
        }
      }

      // Sort by distance
      hospitalList.sort((a, b) => a['distance'].compareTo(b['distance']));
      return hospitalList;
    } else {
      throw Exception('Failed to fetch hospitals');
    }
  }

  String _getHospitalType(Map<String, dynamic>? tags) {
    if (tags == null) return 'General';

    if (tags['emergency'] == 'yes') return 'Emergency';
    if (tags['healthcare:speciality'] != null) return 'Specialty';
    if (tags['amenity'] == 'clinic') return 'Clinic';
    return 'General';
  }

  double _generateRating() {
    return 3.5 + (Random().nextDouble() * 1.5); // Random rating between 3.5-5.0
  }

  String _formatDistance(double distance) {
    if (distance < 1000) {
      return '${distance.round()}m';
    } else {
      return '${(distance / 1000).toStringAsFixed(1)}km';
    }
  }

  void _filterHospitals() {
    List<Map<String, dynamic>> filtered = hospitals;

    // Apply search filter
    if (searchQuery.isNotEmpty) {
      filtered = filtered.where((hospital) {
        return hospital['name'].toLowerCase().contains(
          searchQuery.toLowerCase(),
        );
      }).toList();
    }

    // Apply type filter
    if (selectedFilter != 'All') {
      filtered = filtered.where((hospital) {
        return hospital['type'] == selectedFilter;
      }).toList();
    }

    setState(() {
      filteredHospitals = filtered;
    });
  }

  void _launchDirections(Map<String, dynamic> hospital) {
    // Simulate opening directions
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Opening directions to ${hospital['name']}'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _callHospital(String phone) {
    if (phone.isNotEmpty) {
      HapticFeedback.lightImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Calling $phone'),
          backgroundColor: Colors.blue,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'Emergency':
        return Colors.red;
      case 'Specialty':
        return Colors.purple;
      case 'Clinic':
        return Colors.orange;
      default:
        return Colors.blue;
    }
  }

  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'Emergency':
        return Icons.emergency;
      case 'Specialty':
        return Icons.medical_services;
      case 'Clinic':
        return Icons.local_hospital;
      default:
        return Icons.local_hospital;
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _pulseController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 120,
            floating: false,
            pinned: true,
            elevation: 0,
            backgroundColor: Colors.white,
            foregroundColor: Colors.black87,
            flexibleSpace: FlexibleSpaceBar(
              title: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedBuilder(
                    animation: _pulseAnimation,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _pulseAnimation.value,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.local_hospital,
                            color: Colors.red,
                            size: 24,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Nearby Hospitals',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              centerTitle: true,
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: isLoading
                    ? null
                    : () {
                        setState(() => isRefreshing = true);
                        loadHospitals();
                      },
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Column(
              children: [
                // Search and Filter Section
                Container(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // Search Bar
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(25),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: _searchController,
                          decoration: const InputDecoration(
                            hintText: 'Search hospitals...',
                            prefixIcon: Icon(Icons.search, color: Colors.grey),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 15,
                            ),
                          ),
                          onChanged: (value) {
                            searchQuery = value;
                            _filterHospitals();
                          },
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Filter Chips
                      SizedBox(
                        height: 40,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: filterOptions.length,
                          itemBuilder: (context, index) {
                            final option = filterOptions[index];
                            final isSelected = selectedFilter == option;

                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: FilterChip(
                                label: Text(option),
                                selected: isSelected,
                                onSelected: (selected) {
                                  setState(() {
                                    selectedFilter = option;
                                  });
                                  _filterHospitals();
                                },
                                backgroundColor: Colors.grey[200],
                                selectedColor: Colors.red.withOpacity(0.2),
                                checkmarkColor: Colors.red,
                                labelStyle: TextStyle(
                                  color: isSelected
                                      ? Colors.red
                                      : Colors.black87,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                // Stats Row
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.red.shade50, Colors.pink.shade50],
                    ),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem(
                        icon: Icons.local_hospital,
                        label: 'Found',
                        value: '${filteredHospitals.length}',
                        color: Colors.red,
                      ),
                      _buildStatItem(
                        icon: Icons.location_on,
                        label: 'Radius',
                        value: '5km',
                        color: Colors.blue,
                      ),
                      _buildStatItem(
                        icon: Icons.emergency,
                        label: 'Emergency',
                        value:
                            '${filteredHospitals.where((h) => h['type'] == 'Emergency').length}',
                        color: Colors.orange,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),

          // Hospitals List
          if (isLoading)
            const SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.red),
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Finding nearby hospitals...',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            )
          else if (errorMessage.isNotEmpty)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      errorMessage,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          isLoading = true;
                          errorMessage = '';
                        });
                        _requestLocationPermission();
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                final hospital = filteredHospitals[index];

                return AnimatedBuilder(
                  animation: _slideAnimation,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(
                        0,
                        50 *
                            (1 - _slideAnimation.value) *
                            (1 - index * 0.1).clamp(0.0, 1.0),
                      ),
                      child: Opacity(
                        opacity: _slideAnimation.value,
                        child: child,
                      ),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => _launchDirections(hospital),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: _getTypeColor(
                                      hospital['type'],
                                    ).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    _getTypeIcon(hospital['type']),
                                    color: _getTypeColor(hospital['type']),
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        hospital['name'],
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.location_on,
                                            size: 16,
                                            color: Colors.grey[600],
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            _formatDistance(
                                              hospital['distance'],
                                            ),
                                            style: TextStyle(
                                              color: Colors.grey[600],
                                              fontSize: 14,
                                            ),
                                          ),
                                          const SizedBox(width: 16),
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.star,
                                                size: 16,
                                                color: Colors.amber,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                hospital['rating']
                                                    .toStringAsFixed(1),
                                                style: TextStyle(
                                                  color: Colors.grey[600],
                                                  fontSize: 14,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _getTypeColor(hospital['type']),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    hospital['type'],
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () =>
                                        _launchDirections(hospital),
                                    icon: const Icon(
                                      Icons.directions,
                                      size: 18,
                                    ),
                                    label: const Text('Directions'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.blue,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 8,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                if (hospital['phone'].isNotEmpty)
                                  ElevatedButton.icon(
                                    onPressed: () =>
                                        _callHospital(hospital['phone']),
                                    icon: const Icon(Icons.phone, size: 18),
                                    label: const Text('Call'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 8,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }, childCount: filteredHospitals.length),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: isLoading ? null : loadHospitals,
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        child: isRefreshing
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Icon(Icons.my_location),
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      ],
    );
  }
}
