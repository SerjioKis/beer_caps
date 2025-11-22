class Country {
  final String name;
  final String flagAsset;
  final List<String> regions;
  const Country({
    required this.name,
    required this.flagAsset,
    required this.regions,
    String? flagUrl,
  });
}
