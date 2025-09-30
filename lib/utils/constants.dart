class AppConstants {
  static const List<String> districts = [
    'ঢাকা', 'চট্টগ্রাম', 'রাজশাহী', 'খুলনা', 'বরিশাল', 'সিলেট', 'রংপুর', 'ময়মনসিংহ'
  ];

  static const List<String> riceTypes = [
    'BRRI-28', 'BRRI-29', 'Minikit', 'Kalozira', 'Nazirshail'
  ];

  static const List<String> userTypes = [
    'farmer', 'miller', 'wholeseller', 'retailer', 'consumer', 'admin'
  ];

  static const Map<String, String> riceTypePrefixes = {
    'BRRI-28': 'B28',
    'BRRI-29': 'B29',
    'Minikit': 'MIN',
    'Kalozira': 'KAL',
    'Nazirshail': 'NAZ',
  };
}