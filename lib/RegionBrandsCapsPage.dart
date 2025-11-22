import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'BeerCapDetailsPage.dart';

// Экран показа пробок брендов выбранного региона России
class RegionBrandsCapsPage extends StatefulWidget {
  final String regionId;
  final String regionName;
  final SupabaseClient supabase;

  const RegionBrandsCapsPage({
    super.key,
    required this.regionId,
    required this.regionName,
    required this.supabase,
  });

  @override
  RegionBrandsCapsPageState createState() => RegionBrandsCapsPageState();
}

class RegionBrandsCapsPageState extends State<RegionBrandsCapsPage> {
  List<Map<String, dynamic>> brandsWithCaps = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchBrandsAndCaps();
  }

  Future<void> fetchBrandsAndCaps() async {
    setState(() {
      isLoading = true;
    });

    try {
      // 1. Получаем бренды для региона из relations
      final relationsResponse = await widget.supabase
          .from('relations')
          .select('id_brand')
          .eq('id_region', widget.regionId);
      final brandIds = (relationsResponse as List)
          .map((e) => e['id_brand'].toString())
          .toList();

      if (brandIds.isEmpty) {
        setState(() {
          brandsWithCaps = [];
          isLoading = false;
        });
        return;
      }

      // 2. Получаем данные брендов из beer_brand
      final brandsResponse = await widget.supabase
          .from('beer_brand')
          .select('id_brand, brand_name, brand_img')
          .filter('id_brand', 'in', '(${brandIds.join(",")})');

      List<Map<String, dynamic>> combinedList = [];

      // 3. Для каждого бренда получаем пробки по региону и бренду
      for (var brand in brandsResponse) {
        final capsResponse = await widget.supabase
            .from('beer_caps')
            .select('id_beercaps, image_url')
            .eq('region_id', widget.regionId)
            .eq('brand_id', brand['id_brand']);

        combinedList.add({
          'brand': brand,
          'caps': capsResponse,
        });
      }

      setState(() {
        brandsWithCaps = combinedList;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Ошибка загрузки данных: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.regionName)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(widget.regionName)),
      body: ListView.separated(
        padding: const EdgeInsets.all(12),
        itemCount: brandsWithCaps.length,
        separatorBuilder: (_, __) => Divider(color: Color(0xFF6B4C00)),
        itemBuilder: (context, index) {
          final brand = brandsWithCaps[index]['brand'];
          final caps = brandsWithCaps[index]['caps'] as List<dynamic>;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (brand['brand_img'] != null && brand['brand_img'].isNotEmpty)
                    Image.network(
                      brand['brand_img'],
                      width: 60,
                      height: 60,
                      fit: BoxFit.contain,
                    )
                  else
                    Container(
                      width: 40,
                      height: 40,
                      color: Colors.grey.shade300,
                      child: const Icon(Icons.image_not_supported),
                    ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      brand['brand_name'] ?? '',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      softWrap: true,
                      overflow: TextOverflow.visible,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: caps.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemBuilder: (context, capIndex) {
                  final cap = caps[capIndex];

                  Widget capImage() {
                    if (cap['image_url'] != null && cap['image_url'].isNotEmpty) {
                      return Image.network(
                        cap['image_url'],
                        fit: BoxFit.contain,
                      );
                    } else {
                      return Center(
                        child: Text(
                          'Без изображения',
                          style: TextStyle(color: Colors.grey.shade600),
                          textAlign: TextAlign.center,
                        ),
                      );
                    }
                  }

                  return GestureDetector(
                    onTap: () {
                      // Открыть экран полной информации о пробке
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => BeerCapDetailsPage(
                            beerCapData: cap,
                            supabase: widget.supabase,
                          ),
                        ),
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                        color: Colors.white,
                      ),
                      child: capImage(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
            ],
          );
        },
      ),
    );
  }
}
