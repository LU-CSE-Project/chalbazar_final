import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;
import '../models/user_model.dart' as my_models;
import 'farmer_dashboard.dart';
import 'miller_dashboard.dart';
import 'wholeseller_dashboard.dart';
import 'retailer_dashboard.dart';
import 'consumer_dashboard.dart';
import 'admin_dashboard.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final supabase.SupabaseClient _supabase = supabase.Supabase.instance.client;
  final TextEditingController _mobileController = TextEditingController();
  bool _isAdminLogin = false;
  bool _isLoading = false;
  
  // Admin fields
  String? _selectedOrganization;
  String? _selectedDesignation;
  String? _selectedDistrict;
  final TextEditingController _govtIdController = TextEditingController();
  final TextEditingController _nidController = TextEditingController();

  // User Type Selection
  String? _selectedUserType;

  final List<String> _organizations = [
    'Directorate General of Foods',
    'Directorate of National Consumer Rights Protection'
  ];

  final List<String> _designations = [
    'District Controller of Foods',
    'Assistant Controller of Foods',
    'Deputy Director',
    'Assistant Director'
  ];

  final List<String> _districts = [
    'Sylhet'
  ];

  final List<String> _userTypes = [
    'farmer',
    'miller', 
    'wholeseller',
    'retailer',
    'consumer'
  ];

  final Map<String, String> _userTypeLabels = {
    'farmer': 'কৃষক (Farmer)',
    'miller': 'মিলার (Miller)',
    'wholeseller': 'পাইকারী বিক্রেতা (Wholeseller)',
    'retailer': 'খুচরা বিক্রেতা (Retailer)',
    'consumer': 'ভোক্তা (Consumer)',
  };

  final Map<String, Color> _userTypeColors = {
    'farmer': Colors.green,
    'miller': Colors.orange,
    'wholeseller': Colors.blue,
    'retailer': Colors.purple,
    'consumer': Colors.red,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('লগইন (Login)'),
        backgroundColor: Colors.green[700],
      ),
      body: _isLoading 
          ? Center(child: CircularProgressIndicator())
          : Padding(
        padding: EdgeInsets.all(20.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Admin/User Toggle
              Card(
                elevation: 4,
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: SwitchListTile(
                    title: Text(
                      'এডমিন লগইন (Admin Login)',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green[800],
                      ),
                    ),
                    subtitle: Text(_isAdminLogin 
                        ? 'সরকারী কর্মকর্তাদের জন্য' 
                        : 'সাধারণ ব্যবহারকারীদের জন্য'),
                    value: _isAdminLogin,
                    onChanged: (value) {
                      setState(() {
                        _isAdminLogin = value;
                        _clearAllFields();
                      });
                    },
                  ),
                ),
              ),
              SizedBox(height: 20),
              
              if (!_isAdminLogin) ..._buildUserLogin(),
              if (_isAdminLogin) ..._buildAdminLogin(),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildUserLogin() {
    return [
      Card(
        elevation: 4,
        child: Padding(
          padding: EdgeInsets.all(20.0),
          child: Column(
            children: [
              Text(
                'সাধারণ ব্যবহারকারী লগইন',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.green[800],
                ),
              ),
              SizedBox(height: 20),
              
              // User Type Selection
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _selectedUserType,
                decoration: InputDecoration(
                  labelText: 'ব্যবহারকারীর ধরন (User Type)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 16.0),
                ),
                items: _userTypes.map((userType) {
                  return DropdownMenuItem<String>(
                    value: userType,
                    child: Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: _userTypeColors[userType],
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: 12),
                        Text(_userTypeLabels[userType]!),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedUserType = value;
                  });
                },
              ),
              SizedBox(height: 20),
              
              TextFormField(
                controller: _mobileController,
                decoration: InputDecoration(
                  labelText: 'মোবাইল নম্বর (Mobile Number)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.phone),
                  prefixText: '+88 ',
                  hintText: '017XXXXXXXX',
                ),
                keyboardType: TextInputType.phone,
                maxLength: 11,
              ),
              SizedBox(height: 10),
              Text(
                'দয়া করে আপনার ব্যবহারকারীর ধরন এবং মোবাইল নম্বর দিন',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _loginUser,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[700],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    'লগইন (Login)',
                    style: TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ),
              ),
              SizedBox(height: 10),
              _buildUserTypeInfo(),
            ],
          ),
        ),
      ),
    ];
  }

  Widget _buildUserTypeInfo() {
    return ExpansionTile(
      title: Text(
        'ব্যবহারকারীর ধরন সম্পর্কে (About User Types)',
        style: TextStyle(fontSize: 14, color: Colors.grey[700]),
      ),
      children: [
        Padding(
          padding: EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildUserTypeDescription('কৃষক (Farmer)', 'ধান চাষ করেন এবং উৎপাদিত ফসল বিক্রি করেন', Colors.green),
              _buildUserTypeDescription('মিলার (Miller)', 'ধান থেকে চাল প্রক্রিয়াকরণ করেন', Colors.orange),
              _buildUserTypeDescription('পাইকারী বিক্রেতা (Wholeseller)', 'বড় পরিমাণে চাল ক্রয়-বিক্রয় করেন', Colors.blue),
              _buildUserTypeDescription('খুচরা বিক্রেতা (Retailer)', 'ছোট পরিমাণে চাল বিক্রি করেন', Colors.purple),
              _buildUserTypeDescription('ভোক্তা (Consumer)', 'চাল ক্রয় করেন এবং ব্যবহার করেন', Colors.red),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildUserTypeDescription(String title, String description, Color color) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 4.0),
      color: color.withOpacity(0.1),
      child: Padding(
        padding: EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            SizedBox(height: 4),
            Text(
              description,
              style: TextStyle(fontSize: 11, color: Colors.grey[700]),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildAdminLogin() {
    return [
      Card(
        elevation: 4,
        child: Padding(
          padding: EdgeInsets.all(20.0),
          child: Column(
            children: [
              Text(
                'সরকারী কর্মকর্তা লগইন',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo[800],
                ),
              ),
              SizedBox(height: 20),
              
              // Field 1: Organization
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _selectedOrganization,
                decoration: InputDecoration(
                  labelText: 'সংস্থা (Organization)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.account_balance),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 16.0),
                ),
                items: _organizations.map((org) {
                  return DropdownMenuItem<String>(
                    value: org,
                    child: Text(
                      org,
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedOrganization = value;
                  });
                },
              ),
              SizedBox(height: 20),
              
              // Field 2: Designation
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _selectedDesignation,
                decoration: InputDecoration(
                  labelText: 'পদবী (Designation)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.badge),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 16.0),
                ),
                items: _designations.map((designation) {
                  return DropdownMenuItem<String>(
                    value: designation,
                    child: Text(
                      designation,
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedDesignation = value;
                  });
                },
              ),
              SizedBox(height: 20),
              
              // Field 3: District
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _selectedDistrict,
                decoration: InputDecoration(
                  labelText: 'জেলা (District)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.location_city),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 16.0),
                ),
                items: _districts.map((district) {
                  return DropdownMenuItem<String>(
                    value: district,
                    child: Text(district),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedDistrict = value;
                  });
                },
              ),
              SizedBox(height: 20),
              
              // Field 4: Govt. ID
              TextFormField(
                controller: _govtIdController,
                decoration: InputDecoration(
                  labelText: 'সরকারী আইডি (Govt. ID)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.credit_card),
                  hintText: 'যেমন: DGF-1001, DNCRP-3001',
                ),
              ),
              SizedBox(height: 20),
              
              // Field 5: NID
              TextFormField(
                controller: _nidController,
                decoration: InputDecoration(
                  labelText: 'জাতীয় পরিচয়পত্র নম্বর (NID)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.perm_identity),
                  hintText: 'যেমন: 123456781',
                ),
                keyboardType: TextInputType.number,
                maxLength: 17,
              ),
              SizedBox(height: 30),
              
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _loginAdmin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo[700],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    'এডমিন লগইন (Admin Login)',
                    style: TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ),
              ),
              SizedBox(height: 10),
              _buildAdminTestCredentials(),
            ],
          ),
        ),
      ),
    ];
  }

  Widget _buildAdminTestCredentials() {
    return ExpansionTile(
      title: Text(
        'টেস্ট ক্রেডেনশিয়াল (Test Credentials)',
        style: TextStyle(fontSize: 14, color: Colors.grey[700]),
      ),
      children: [
        Padding(
          padding: EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCredentialItem('Directorate General of Foods', 'District Controller of Foods', 'DGF-1001', '123456781'),
              _buildCredentialItem('Directorate General of Foods', 'Assistant Controller of Foods', 'DGF-2001', '123456782'),
              _buildCredentialItem('Directorate of National Consumer Rights Protection', 'Deputy Director', 'DNCRP-3001', '123456783'),
              _buildCredentialItem('Directorate of National Consumer Rights Protection', 'Assistant Director', 'DNCRP-4001', '123456784'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCredentialItem(String org, String designation, String govtId, String nid) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 4.0),
      child: Padding(
        padding: EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('সংস্থা: $org', style: TextStyle(fontSize: 12)),
            Text('পদবী: $designation', style: TextStyle(fontSize: 12)),
            Text('সরকারী আইডি: $govtId', style: TextStyle(fontSize: 12)),
            Text('এনআইডি: $nid', style: TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Future<void> _loginUser() async {
    String mobile = _mobileController.text.trim();
    
    // Validate user type and mobile
    if (_selectedUserType == null) {
      _showError('দয়া করে ব্যবহারকারীর ধরন নির্বাচন করুন');
      return;
    }
    
    if (mobile.isEmpty) {
      _showError('দয়া করে মোবাইল নম্বর লিখুন');
      return;
    }

    if (mobile.length != 11) {
      _showError('সঠিক মোবাইল নম্বর লিখুন (11 ডিজিট)');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      print('User login attempt:');
      print('User Type: $_selectedUserType');
      print('Mobile: $mobile');
      
      // Query users table with BOTH user_type and mobile
      final response = await _supabase
          .from('users')
          .select()
          .eq('user_type', _selectedUserType!)
          .eq('mobile', mobile);

      print('User login response: $response');
      print('User login response length: ${response.length}');

      if (response.isNotEmpty) {
        final userData = response[0];
        final user = my_models.User.fromMap(userData);
        
        print('User login successful: ${user.name}');
        print('User type: ${user.userType}');
        
        _navigateToDashboard(user);
      } else {
        _showError('এই মোবাইল নম্বর এবং ব্যবহারকারী ধরনের সাথে কোন অ্যাকাউন্ট নেই।\nদয়া করে সঠিক তথ্য দিন বা রেজিস্ট্রেশন করুন।');
      }
    } catch (e) {
      print('User login error: $e');
      _showError('লগইন করতে সমস্যা হয়েছে: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loginAdmin() async {
    // Validate all 5 admin fields
    if (_selectedOrganization == null || 
        _selectedDesignation == null || 
        _selectedDistrict == null || 
        _govtIdController.text.isEmpty || 
        _nidController.text.isEmpty) {
      _showError('দয়া করে সব এডমিন তথ্য পূরণ করুন');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      print('Admin login attempt:');
      print('Organization: $_selectedOrganization');
      print('Designation: $_selectedDesignation');
      print('District: $_selectedDistrict');
      print('Govt ID: ${_govtIdController.text}');
      print('NID: ${_nidController.text}');

      // Direct query to admin_users table without execute()
      final response = await _supabase
          .from('admin_users')
          .select()
          .eq('organization', _selectedOrganization!)
          .eq('designation', _selectedDesignation!)
          .eq('district', _selectedDistrict!)
          .eq('govt_id', _govtIdController.text.trim())
          .eq('nid', _nidController.text.trim());

      print('Admin login response: $response');
      print('Admin login response length: ${response.length}');

      if (response.isNotEmpty) {
        final adminData = response[0];
        print('Admin login successful! ID: ${adminData['id']}');
        
        // Create admin user object
        final adminUser = my_models.User(
          id: adminData['id'] as String,
          userType: 'admin',
          name: '${adminData['designation']} - ${adminData['organization']}',
          mobile: '00000000000',
          nid: adminData['nid'] as String,
          district: adminData['district'] as String,
          upazila: 'সিলেট সদর',
          organization: adminData['organization'] as String,
          designation: adminData['designation'] as String,
          govtId: adminData['govt_id'] as String,
          createdAt: DateTime.parse(adminData['created_at']),
        );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => AdminDashboard(user: adminUser)),
        );
      } else {
        print('Admin login failed - no matching record found');
        _showError('এডমিন তথ্য মেলেনি। দয়া করে সঠিক তথ্য দিন');
      }
    } catch (e) {
      print('Admin login error: $e');
      _showError('এডমিন লগইন করতে সমস্যা হয়েছে: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _navigateToDashboard(my_models.User user) {
    Widget dashboard;
    
    switch (user.userType) {
      case 'farmer':
        dashboard = FarmerDashboard(user: user);
        break;
      case 'miller':
        dashboard = MillerDashboard(user: user);
        break;
      case 'wholeseller':
        dashboard = WholesellerDashboard(user: user);
        break;
      case 'retailer':
        dashboard = RetailerDashboard(user: user);
        break;
      case 'consumer':
        dashboard = ConsumerDashboard(user: user);
        break;
      case 'admin':
        dashboard = AdminDashboard(user: user);
        break;
      default:
        _showError('অজানা ব্যবহারকারী ধরন: ${user.userType}');
        return;
    }
    
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => dashboard),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: Duration(seconds: 4),
      ),
    );
  }

  void _clearAllFields() {
    _mobileController.clear();
    _selectedUserType = null;
    _selectedOrganization = null;
    _selectedDesignation = null;
    _selectedDistrict = null;
    _govtIdController.clear();
    _nidController.clear();
  }

  @override
  void dispose() {
    _mobileController.dispose();
    _govtIdController.dispose();
    _nidController.dispose();
    super.dispose();
  }
}