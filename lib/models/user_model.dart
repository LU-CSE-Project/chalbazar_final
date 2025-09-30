class User {
  final String id;
  final String userType;
  final String name;
  final String mobile;
  final String nid;
  final String district;
  final String upazila;
  final String? organization;
  final String? designation;
  final String? govtId;
  final String? businessName;
  final String? licenseNumber;
  final String? address;
  final DateTime createdAt;

  User({
    required this.id,
    required this.userType,
    required this.name,
    required this.mobile,
    required this.nid,
    required this.district,
    required this.upazila,
    this.organization,
    this.designation,
    this.govtId,
    this.businessName,
    this.licenseNumber,
    this.address,
    required this.createdAt, // This should match what you're passing
  });

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] ?? '',
      userType: map['user_type'] ?? '',
      name: map['name'] ?? '',
      mobile: map['mobile'] ?? '',
      nid: map['nid'] ?? '',
      district: map['district'] ?? '',
      upazila: map['upazila'] ?? '',
      organization: map['organization'],
      designation: map['designation'],
      govtId: map['govt_id'],
      businessName: map['business_name'],
      licenseNumber: map['license_number'],
      address: map['address'],
      createdAt: map['created_at'] != null 
          ? DateTime.parse(map['created_at'])
          : DateTime.now(),
    );
  }

  String get userTypeBangla {
    switch (userType) {
      case 'farmer': return 'চাষী';
      case 'miller': return 'চালকল মালিক';
      case 'wholeseller': return 'পাইকারী বিক্রেতা';
      case 'retailer': return 'খুচরা বিক্রেতা';
      case 'consumer': return 'ভোক্তা';
      case 'admin': return 'এডমিন';
      default: return userType;
    }
  }
}