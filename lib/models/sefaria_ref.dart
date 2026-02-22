class SefariaRef {
  final String ref;
  final String? heRef;
  final bool isComplex;
  final List<String> text; // English text
  final List<String> he; // Hebrew text
  final List<Map<String, dynamic>> commentary; // Simplified commentary data

  SefariaRef({
    required this.ref,
    this.heRef,
    this.isComplex = false,
    this.text = const [],
    this.he = const [],
    this.commentary = const [],
  });

  factory SefariaRef.fromJson(Map<String, dynamic> json) {
    List<String> textContent = [];
    List<String> heContent = [];

    // Parse V3 versions if available
    if (json.containsKey('versions') && json['versions'] is List) {
      final versions = json['versions'] as List;
      for (var v in versions) {
        if (v['actualLanguage'] == 'en') {
          // If we already have English text, maybe append or prioritize?
          // For now, let's take the first one or primary one.
          // Or just collect all? Let's clear and set if we find a primary or just take the first.
          if (textContent.isEmpty) {
            textContent = _flattenToStringList(v['text']);
          }
        } else if (v['actualLanguage'] == 'he') {
          if (heContent.isEmpty) {
            heContent = _flattenToStringList(v['text']);
          }
        }
      }
    } else {
      // Fallback for older API or different structure if V3 fails/not used
      if (json.containsKey('text')) {
        textContent = _flattenToStringList(json['text']);
      }
      if (json.containsKey('he')) {
        heContent = _flattenToStringList(json['he']);
      }
    }

    return SefariaRef(
      ref: json['ref'] ?? '',
      heRef: json['heRef'],
      text: textContent,
      he: heContent,
      commentary: (json['commentary'] is List)
          ? List<Map<String, dynamic>>.from(json['commentary'])
          : [],
    );
  }

  static List<String> _flattenToStringList(dynamic data) {
    if (data == null) return [];
    if (data is String) return [data];
    if (data is List) {
      final List<String> flattened = [];
      for (var item in data) {
        flattened.addAll(_flattenToStringList(item));
      }
      return flattened;
    }
    return [data.toString()];
  }
}
