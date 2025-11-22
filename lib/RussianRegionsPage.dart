import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'RegionBrandsCapsPage.dart';

// Экран выбора региона России
class RussianRegionsPage extends StatefulWidget {
  final SupabaseClient supabase;
  const RussianRegionsPage({super.key, required this.supabase});

  @override
  RussianRegionsPageState createState() => RussianRegionsPageState();
}

// Экран выбора региона России с подгрузкой брендов по выбранному региону
class RussianRegionsPageState extends State<RussianRegionsPage> {
  List<Map<String, dynamic>> regions = [];
  bool isLoading = true;

  String? _selectedRegionImage;

  @override
  void initState() {
    super.initState();
    fetchRegions();
  }

  Future<void> fetchRegions() async {
    setState(() {
      isLoading = true;
    });
    try {
      final response = await widget.supabase
        .from('region')
        .select('id_region, region_name, region_img');

      final List<Map<String, dynamic>> loadedRegions = response.cast<Map<String, dynamic>>();

      // Сортировка по region_name по алфавиту (русский алфавит)
      loadedRegions.sort((a, b) {
        final nameA = (a['region_name'] ?? '') as String;
        final nameB = (b['region_name'] ?? '') as String;
        return nameA.toLowerCase().compareTo(nameB.toLowerCase());
      });

      setState(() {
        regions = loadedRegions;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ошибка загрузки регионов'))
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _openBrandSelection(Map<String, dynamic> region) async {
    final String regionName = region['region_name'] ?? '';
    final String regionId = region['id_region'].toString();

    try {
      // 1. Запрос к таблице relations для получения id брендов по id_region
      final relationsResponse = await widget.supabase
          .from('relations')
          .select('id_brand')
          .eq('id_region', regionId);

      List brandIds = (relationsResponse as List).map((e) => e['id_brand'].toString()).toList();

      if (brandIds.isEmpty) {
        // Если бренд по региону нет, передаем пустой список
        brandIds = [];
      }

      // 2. Запрос брендов по списку id_brand в таблице brands
      final brandsResponse = await widget.supabase
          .from('beer_brand')
          .select('id_brand, brand_name, brand_img')
          .filter('id_brand', 'in', '(${brandIds.join(",")})');


      // Преобразуем в список Map<String, String> для BrandSelectionPage
      (brandsResponse as List).map((b) {
        return {
          'id_brand': b['id_brand'].toString(),
          'name': b['brand_name'].toString(),
          'image': b['brand_img'].toString(),
        };
      }).toList();

      // 3. Переход на экран выбора бренда с передачей списка брендов региона
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RegionBrandsCapsPage(
            regionId: regionId,
            regionName: regionName,
            supabase: widget.supabase,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка загрузки брендов: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Выбор региона России')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Выбор региона России'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: GridView.builder(
          itemCount: regions.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.0,
          ),
          itemBuilder: (context, index) {
            final region = regions[index];
            final regionName = region['region_name'] ?? '';
            final imgUrl = region['region_img'];
            final isSelected = region['region_img'] == _selectedRegionImage;
            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedRegionImage = isSelected ? null : region['region_img'];
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Выбран регион: $regionName')),
                );
                _openBrandSelection(region);
              },
              child: Container(
                decoration: BoxDecoration(
                  color: isSelected ? Colors.orange.shade100 : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected ? Colors.deepOrange : Colors.grey.shade300,
                    width: 2,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 4,
                      offset: Offset(1, 2),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(8),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final maxHeight = constraints.maxHeight;
                    final maxWidth = constraints.maxWidth;

                    // Область для текста занимает примерно 25%, остальное для изображения
                    final textHeight = maxHeight * 0.25;
                    final imageHeight = maxHeight - textHeight;
                    final imageWidth = maxWidth * 0.75;

                    Widget buildRegionImage(String? imgUrl, double width, double height) {
                      if (imgUrl != null && imgUrl.isNotEmpty) {
                        return Image.network(
                          imgUrl,
                          width: width,
                          height: height.clamp(40.0, double.infinity),
                          fit: BoxFit.contain,
                        );
                      } else {
                        return Container(
                          width: width,
                          height: height.clamp(40.0, double.infinity),
                          color: Colors.grey.shade300,
                          child: Center(
                            child: Text(
                              'Нет изображения',
                              style: TextStyle(color: Colors.grey.shade600),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        );
                      }
                    }

                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        buildRegionImage(imgUrl, imageWidth, imageHeight),
                        SizedBox(
                          height: textHeight,
                          child: AutoSizeText(
                            regionName,
                            style: TextStyle(
                              color: Colors.orange.shade800,
                              fontWeight: FontWeight.bold,
                            ),
                            wrapWords: true,
                            overflowReplacement: Text(
                              regionName,
                              style: TextStyle(
                                color: Colors.orange.shade800,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
