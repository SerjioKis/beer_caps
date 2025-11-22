import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BeerCapDetailsPage extends StatelessWidget {
  final Map<String, dynamic> beerCapData;
  final SupabaseClient supabase;

  const BeerCapDetailsPage({
    super.key,
    required this.beerCapData,
    required this.supabase,
  });

  Future<Map<String, dynamic>?> fetchFullCapDetails() async {
    final id = beerCapData['id_beercaps'];
    final response = await supabase
        .from('beer_caps')
        .select('id_beercaps, image_url, country_id, region_id, brand_id, country(country_name, country_img), region(region_name, region_img), beer_brand(brand_name, brand_img)')
        .eq('id_beercaps', id)
        .maybeSingle();

    if (response != null) {
      return Map<String, dynamic>.from(response);
    }
    return null;
  }

  Widget _buildInfoRow(String? imgUrl, String text) {
    const double iconSize = 48;
    return Row(
      children: [
        if (imgUrl != null && imgUrl.isNotEmpty)
          Image.network(
            imgUrl,
            width: iconSize,
            height: iconSize,
            fit: BoxFit.contain,
          )
        else
          Container(
            width: iconSize,
            height: iconSize,
            color: Colors.grey.shade300,
            child: const Icon(Icons.image_not_supported, size: 16),
          ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // ширина экрана для вычисления размера изображения
    final screenWidth = MediaQuery.of(context).size.width;
    final imageWidth = screenWidth * 0.75;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Детали пробки'),
      ),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: fetchFullCapDetails(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data == null) {
            return const Center(child: Text('Информация недоступна'));
          }

          final cap = snapshot.data!;
          final imageUrl = cap['image_url'] as String? ?? '';

          // Получаем данные страны, региона, бренда с учетом возможных null
          final country = cap['country'] as Map<String, dynamic>?;
          final region = cap['region'] as Map<String, dynamic>?;
          final brand = cap['beer_brand'] as Map<String, dynamic>?;

          Widget beerCapImage() {
            if (imageUrl.isNotEmpty) {
              return Image.network(imageUrl, fit: BoxFit.contain);
            } else {
              return Container(
                color: Colors.grey.shade300,
                child: const Center(child: Text('Нет изображения')),
              );
            }
          }

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: ListView(
              children: [
                Container(
                  width: imageWidth,
                  height: imageWidth,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade400, width: 2),
                  ),
                  clipBehavior: Clip.hardEdge,
                  child: beerCapImage(),
                ),
                const SizedBox(height: 16),
                if (country != null)
                  _buildInfoRow(
                    country['country_img'] as String?,
                    country['country_name'] as String? ?? '',
                  ),
                const SizedBox(height: 12),
                if (country != null &&
                    (country['country_name']?.toString().toLowerCase() == 'россия') &&
                    region != null)
                  _buildInfoRow(
                    region['region_img'] as String?,
                    region['region_name'] as String? ?? '',
                  ),
                if (country != null &&
                    (country['country_name']?.toString().toLowerCase() == 'россия') &&
                    region != null)
                  const SizedBox(height: 12),
                if (brand != null)
                  _buildInfoRow(
                    brand['brand_img'] as String?,
                    brand['brand_name'] as String? ?? '',
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
