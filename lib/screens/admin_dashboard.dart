import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;
import '../models/user_model.dart' as my_models;
import '../models/price_setting_model.dart';
import '../services/supabase_service.dart';
import '../utils/constants.dart';
import 'homepage.dart';

class AdminDashboard extends StatefulWidget {
  final my_models.User user;

  const AdminDashboard({super.key, required this.user});

  @override
  _AdminDashboardState createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final SupabaseService _supabaseService = SupabaseService();
  String? _selectedUserType;
  String? _selectedRiceType;
  final TextEditingController _pastPriceController = TextEditingController();
  final TextEditingController _updatedPriceController = TextEditingController();
  final TextEditingController _pastProfitController = TextEditingController();
  final TextEditingController _updatedProfitController = TextEditingController();

  bool _isFarmerSelected() => _selectedUserType == 'farmer';
  bool _isSupplyChainSelected() => _selectedUserType != null && _selectedUserType != 'farmer';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('এডমিন ড্যাশবোর্ড (Admin Dashboard)'),
        backgroundColor: Colors.indigo[700],
        actions: [
          IconButton(
            icon: Icon(Icons.logout, color: Colors.white),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => HomePage()),
              );
            },
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight,
              ),
              child: Padding(
                padding: EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min, // ← CRITICAL: Use min size here
                  children: [
                    // Welcome Section
                    Card(
                      elevation: 4,
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: Colors.indigo[100],
                              child: Icon(Icons.admin_panel_settings, color: Colors.indigo[700]),
                            ),
                            SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'স্বাগতম, ${widget.user.name}',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.indigo[800],
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'পদবী: ${widget.user.designation ?? 'এডমিন'}',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                  Text(
                                    'সংস্থা: ${widget.user.organization ?? 'সরকারী সংস্থা'}',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 20),

                    // Price Adjustment Section
                    Card(
                      elevation: 4,
                      child: Padding(
                        padding: EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min, // ← CRITICAL: Use min size here too
                          children: [
                            Text(
                              'দাম/ মুনাফার হার সমন্বয় করুন (Adjust Price/Profit Rate)',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.indigo[800],
                              ),
                            ),
                            SizedBox(height: 20),
                            DropdownButtonFormField<String>(
                              initialValue: _selectedUserType,
                              decoration: InputDecoration(
                                labelText: 'ব্যবহারকারীর ধরন নির্বাচন করুন (Select User Type)',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.groups),
                              ),
                              items: [
                                DropdownMenuItem<String>(value: 'farmer', child: Text('চাষী (Farmer)')),
                                DropdownMenuItem<String>(value: 'miller', child: Text('চালকল মালিক (Miller)')),
                                DropdownMenuItem<String>(value: 'wholeseller', child: Text('পাইকারী বিক্রেতা (Wholeseller)')),
                                DropdownMenuItem<String>(value: 'retailer', child: Text('খুচরা বিক্রেতা (Retailer)')),
                              ],
                              onChanged: (value) {
                                setState(() {
                                  _selectedUserType = value;
                                  _selectedRiceType = null;
                                  _clearAllFields();
                                  _loadExistingSettings();
                                });
                              },
                            ),
                            SizedBox(height: 20),
                            if (_selectedUserType != null) ..._buildRiceTypeSelection(),
                            if (_selectedRiceType != null) ..._buildPriceFields(),
                          ],
                        ),
                      ),
                    ),
                    
                    SizedBox(height: 40), // Extra space at bottom
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  List<Widget> _buildRiceTypeSelection() {
    return [
      DropdownButtonFormField<String>(
        initialValue: _selectedRiceType,
        decoration: InputDecoration(
          labelText: 'ধানের/চালের ধরণ নির্বাচন করুন (Select Rice Type)',
          border: OutlineInputBorder(),
          prefixIcon: Icon(Icons.agriculture),
        ),
        items: AppConstants.riceTypes.map((type) {
          return DropdownMenuItem<String>(
            value: type,
            child: Text(type),
          );
        }).toList(),
        onChanged: (value) {
          setState(() {
            _selectedRiceType = value;
            _loadExistingSettings();
          });
        },
      ),
      SizedBox(height: 20),
    ];
  }

  List<Widget> _buildPriceFields() {
    return [
      if (_isFarmerSelected()) ..._buildFarmerFields(),
      if (_isSupplyChainSelected()) ..._buildSupplyChainFields(),
      SizedBox(height: 20),
      SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          onPressed: _updatePriceSettings,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.indigo[700],
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: Text(
            'আপডেট করুন (Update)',
            style: TextStyle(fontSize: 16, color: Colors.white),
          ),
        ),
      ),
    ];
  }

  List<Widget> _buildFarmerFields() {
    return [
      TextFormField(
        controller: _pastPriceController,
        decoration: InputDecoration(
          labelText: 'পূর্বের মূল্য (Past Price) - ঐচ্ছিক (Optional)',
          border: OutlineInputBorder(),
          prefixIcon: Icon(Icons.history),
        ),
        keyboardType: TextInputType.number,
      ),
      SizedBox(height: 20),
      TextFormField(
        controller: _updatedPriceController,
        decoration: InputDecoration(
          labelText: 'আপডেটেড মূল্য (Updated Price) *',
          border: OutlineInputBorder(),
          prefixIcon: Icon(Icons.attach_money),
        ),
        keyboardType: TextInputType.number,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'দয়া করে আপডেটেড মূল্য লিখুন';
          }
          return null;
        },
      ),
    ];
  }

  List<Widget> _buildSupplyChainFields() {
    return [
      TextFormField(
        controller: _pastProfitController,
        decoration: InputDecoration(
          labelText: 'পূর্বের মুনাফার হার (%) (Past Profit Percentage) - ঐচ্ছিক',
          border: OutlineInputBorder(),
          prefixIcon: Icon(Icons.history),
        ),
        keyboardType: TextInputType.number,
      ),
      SizedBox(height: 20),
      TextFormField(
        controller: _updatedProfitController,
        decoration: InputDecoration(
          labelText: 'আপডেটেড মুনাফার হার (%) (Updated Profit Percentage) *',
          border: OutlineInputBorder(),
          prefixIcon: Icon(Icons.percent),
        ),
        keyboardType: TextInputType.number,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'দয়া করে আপডেটেড মুনাফার হার লিখুন';
          }
          return null;
        },
      ),
    ];
  }

  Future<void> _loadExistingSettings() async {
    if (_selectedUserType == null || _selectedRiceType == null) return;

    try {
      final existingSetting = await _supabaseService.getPriceSetting(
        _selectedUserType!, 
        _selectedRiceType!
      );

      setState(() {
        if (existingSetting != null) {
          if (_isFarmerSelected()) {
            _pastPriceController.text = existingSetting.pastPrice?.toString() ?? '';
            _updatedPriceController.text = existingSetting.updatedPrice.toString();
          } else {
            _pastProfitController.text = existingSetting.pastProfitPercentage?.toString() ?? '';
            _updatedProfitController.text = existingSetting.updatedProfitPercentage?.toString() ?? '';
          }
        } else {
          _clearAllFields();
        }
      });
    } catch (e) {
      print('Error loading existing settings: $e');
    }
  }

  void _clearAllFields() {
    _pastPriceController.clear();
    _updatedPriceController.clear();
    _pastProfitController.clear();
    _updatedProfitController.clear();
  }

  Future<void> _updatePriceSettings() async {
    if (_selectedUserType == null || _selectedRiceType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('দয়া করে ব্যবহারকারীর ধরন এবং চালের ধরণ নির্বাচন করুন'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_isFarmerSelected() && _updatedPriceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('দয়া করে আপডেটেড মূল্য লিখুন'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_isSupplyChainSelected() && _updatedProfitController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('দয়া করে আপডেটেড মুনাফার হার লিখুন'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      final priceSetting = PriceSetting(
        id: '',
        userType: _selectedUserType!,
        riceType: _selectedRiceType!,
        pastPrice: _isFarmerSelected() && _pastPriceController.text.isNotEmpty
            ? double.parse(_pastPriceController.text)
            : null,
        updatedPrice: _isFarmerSelected()
            ? double.parse(_updatedPriceController.text)
            : 0.0,
        pastProfitPercentage: _isSupplyChainSelected() && _pastProfitController.text.isNotEmpty
            ? double.parse(_pastProfitController.text)
            : null,
        updatedProfitPercentage: _isSupplyChainSelected() && _updatedProfitController.text.isNotEmpty
            ? double.parse(_updatedProfitController.text)
            : null,
        createdAt: DateTime.now(),
      );

      await _supabaseService.updatePriceSetting(priceSetting);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('সফলভাবে আপডেট করা হয়েছে'),
          backgroundColor: Colors.green,
        ),
      );

      // Clear fields after successful update
      _clearAllFields();
      setState(() {
        _selectedUserType = null;
        _selectedRiceType = null;
      });

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('আপডেট করতে সমস্যা: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    _pastPriceController.dispose();
    _updatedPriceController.dispose();
    _pastProfitController.dispose();
    _updatedProfitController.dispose();
    super.dispose();
  }
}