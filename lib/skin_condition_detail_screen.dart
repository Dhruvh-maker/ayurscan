import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:ayurscan/models/skin_model.dart'; // Import your updated model

class SkinConditionDetailScreen extends StatelessWidget {
  final SkinCondition condition;

  const SkinConditionDetailScreen({super.key, required this.condition});

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(condition.name),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero Image Section
            Container(
              height: 250,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
                child: Image.network(
                  condition.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey[300],
                      child: const Center(
                        child: Icon(Icons.image_not_supported, size: 50),
                      ),
                    );
                  },
                ),
              ),
            ),

            // Content Section
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    condition.name,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.teal,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Description
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey[200]!),
                    ),
                    child: Text(
                      condition.description,
                      style: const TextStyle(
                        fontSize: 16,
                        height: 1.6,
                        color: Colors.black87,
                      ),
                      textAlign: TextAlign.justify,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Medicines Section
                  if (condition.medicines.isNotEmpty) ...[
                    Row(
                      children: [
                        Icon(
                          Icons.medical_services,
                          color: Colors.teal[600],
                          size: 28,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Recommended Medicines',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.teal,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Medicine Cards
                    ...condition.medicines.map(
                      (medicine) => _buildMedicineCard(medicine),
                    ),
                  ],

                  // Disclaimer
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.orange[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.orange[200]!),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.warning_amber,
                          color: Colors.orange[700],
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Disclaimer: This information is for educational purposes only. Always consult with a healthcare professional before starting any treatment. Some medicines may require a prescription.',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.orange[800],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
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

  Widget _buildMedicineCard(Medicine medicine) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _getMedicineTypeColor(medicine.type).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            _getMedicineTypeIcon(medicine.type),
            color: _getMedicineTypeColor(medicine.type),
            size: 24,
          ),
        ),
        title: Text(
          medicine.name,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _getMedicineTypeColor(medicine.type).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                medicine.type.toUpperCase(),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: _getMedicineTypeColor(medicine.type),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              medicine.description,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                height: 1.3,
              ),
            ),
          ],
        ),
        children: [
          const Divider(),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.store, color: Colors.teal[600], size: 20),
              const SizedBox(width: 8),
              const Text(
                'Available at:',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: medicine.links
                .map((link) => _buildStoreButton(link))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildStoreButton(MedicineLink link) {
    return ElevatedButton.icon(
      onPressed: () => _launchURL(link.url),
      icon: Icon(_getStoreIcon(link.storeName), size: 18),
      label: Text(
        link.storeName,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: _getStoreColor(link.storeName),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        elevation: 2,
      ),
    );
  }

  Color _getMedicineTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'topical':
        return Colors.blue;
      case 'oral':
        return Colors.green;
      case 'otc':
        return Colors.orange;
      default:
        return Colors.teal;
    }
  }

  IconData _getMedicineTypeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'topical':
        return Icons.healing;
      case 'oral':
        return Icons.medication;
      case 'otc':
        return Icons.local_pharmacy;
      default:
        return Icons.medical_services;
    }
  }

  Color _getStoreColor(String storeName) {
    switch (storeName.toLowerCase()) {
      case 'amazon india':
        return const Color(0xFF232F3E);
      case 'flipkart health+':
        return const Color(0xFF047BD5);
      case 'pharmeasy':
        return const Color(0xFF10A310);
      case 'apollo pharmacy':
        return const Color(0xFF00A651);
      case 'netmeds':
        return const Color(0xFF2E7D32);
      case 'medplus':
        return const Color(0xFF1976D2);
      case 'truemeds':
        return const Color(0xFF8E24AA);
      default:
        return Colors.teal;
    }
  }

  IconData _getStoreIcon(String storeName) {
    switch (storeName.toLowerCase()) {
      case 'amazon india':
        return Icons.shopping_cart;
      case 'flipkart health+':
        return Icons.local_mall;
      case 'pharmeasy':
      case 'apollo pharmacy':
      case 'netmeds':
      case 'medplus':
      case 'truemeds':
        return Icons.local_pharmacy;
      default:
        return Icons.store;
    }
  }
}
