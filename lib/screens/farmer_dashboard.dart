import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;
import '../models/user_model.dart' as my_models;
import '../models/rice_lot_model.dart';
import '../services/supabase_service.dart';
import 'homepage.dart';

class FarmerDashboard extends StatefulWidget {
  final my_models.User user;

  const FarmerDashboard({super.key, required this.user});

  @override
  _FarmerDashboardState createState() => _FarmerDashboardState();
}

class _FarmerDashboardState extends State<FarmerDashboard> {
  final supabase.SupabaseClient _supabase = supabase.Supabase.instance.client;
  final SupabaseService _supabaseService = SupabaseService();
  final TextEditingController _quantityController = TextEditingController();
  String? _selectedType;
  String? _generatedCode;
  int _counter = 1000;

  final List<String> _riceTypes = [
    'BRRI-28', 'BRRI-29', 'Minikit', 'Kalozira', 'Nazirshail'
  ];

  @override
  void initState() {
    super.initState();
    _loadCounter();
  }

  Future<void> _loadCounter() async {
    try {
      final response = await _supabase
          .from('rice_lots')
          .select('unique_code')
          .order('created_at', ascending: false)
          .limit(1);

      if (response.isNotEmpty && response[0]['unique_code'] != null) {
        final lastCode = response[0]['unique_code'] as String;
        final parts = lastCode.split('-');
        if (parts.length > 1) {
          final lastNumber = int.tryParse(parts.last) ?? 1000;
          setState(() {
            _counter = lastNumber + 1;
          });
        }
      }
    } catch (e) {
      print('Error loading counter: $e');
      setState(() {
        _counter = 1000;
      });
    }
  }

  String _generateUniqueCode(String type) {
    String prefix;
    switch (type) {
      case 'BRRI-28':
        prefix = 'B28';
        break;
      case 'BRRI-29':
        prefix = 'B29';
        break;
      case 'Minikit':
        prefix = 'MIN';
        break;
      case 'Kalozira':
        prefix = 'KAL';
        break;
      case 'Nazirshail':
        prefix = 'NAZ';
        break;
      default:
        prefix = 'UNK';
    }
    return '$prefix-${_counter.toString().padLeft(4, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('চাষীর ড্যাশবোর্ড (Farmer Dashboard)'),
        backgroundColor: Colors.green[700],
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
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Section
            Card(
              elevation: 4,
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: Colors.green[100],
                      child: Icon(Icons.person, color: Colors.green[700]),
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
                              color: Colors.green[800],
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'জেলা: ${widget.user.district}',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                          Text(
                            'উপজেলা: ${widget.user.upazila}',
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
            SizedBox(height: 30),

            // Form Section
            Card(
              elevation: 4,
              child: Padding(
                padding: EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    Text(
                      'ধান লট রেজিস্টার করুন',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.green[800],
                      ),
                    ),
                    SizedBox(height: 20),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedType,
                      decoration: InputDecoration(
                        labelText: 'ধানের ধরণ (Type)',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.agriculture),
                      ),
                      items: _riceTypes.map((type) {
                        return DropdownMenuItem(
                          value: type,
                          child: Text(type),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedType = value;
                        });
                      },
                      validator: (value) {
                        if (value == null) {
                          return 'দয়া করে ধানের ধরণ নির্বাচন করুন';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 20),
                    TextFormField(
                      controller: _quantityController,
                      decoration: InputDecoration(
                        labelText: 'পরিমাণ (কেজি) - Quantity in KG',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.scale),
                        suffixText: 'কেজি',
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'দয়া করে পরিমাণ লিখুন';
                        }
                        if (double.tryParse(value) == null) {
                          return 'সঠিক সংখ্যা লিখুন';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 30),

                    // Generated Code Display
                    if (_generatedCode != null) ...[
                      Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.green[50],
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.green),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'সফলভাবে জেনারেট করা হয়েছে!',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.green[800],
                              ),
                            ),
                            SizedBox(height: 10),
                            Text(
                              'ইউনিক কোড:',
                              style: TextStyle(fontSize: 14),
                            ),
                            SizedBox(height: 5),
                            Text(
                              _generatedCode!,
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.green[700],
                                letterSpacing: 2,
                              ),
                            ),
                            SizedBox(height: 10),
                            Text(
                              'এই কোডটি সংরক্ষণ করুন এবং পরবর্তী ধাপে ব্যবহার করুন',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                                fontStyle: FontStyle.italic,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 20),
                    ],

                    // Generate Button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _generateCode,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green[700],
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: _generatedCode == null
                            ? Text(
                                'ইউনিক কোড জেনারেট করুন (Generate Unique Code)',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                'নতুন কোড জেনারেট করুন (Generate New Code)',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Instructions Section
            SizedBox(height: 20),
            Card(
              elevation: 2,
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'নির্দেশাবলী:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green[700],
                      ),
                    ),
                    SizedBox(height: 8),
                    Text('• ধানের ধরণ সঠিকভাবে নির্বাচন করুন'),
                    Text('• পরিমাণ কেজি এককে লিখুন'),
                    Text('• জেনারেট করা কোডটি সংরক্ষণ করুন'),
                    Text('• কোডটি চালকল মালিককে প্রদান করুন'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _generateCode() async {
    if (_selectedType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('দয়া করে ধানের ধরণ নির্বাচন করুন'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_quantityController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('দয়া করে ধানের পরিমাণ লিখুন'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final quantity = double.tryParse(_quantityController.text);
    if (quantity == null || quantity <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('দয়া করে সঠিক পরিমাণ লিখুন'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      final uniqueCode = _generateUniqueCode(_selectedType!);
      
      // Insert into database
      final response = await _supabase.from('rice_lots').insert({
        'unique_code': uniqueCode,
        'farmer_id': widget.user.id,
        'type': _selectedType,
        'quantity_kg': quantity,
      }).select();

      if (response.isNotEmpty) {
        setState(() {
          _generatedCode = uniqueCode;
          _counter++;
        });

        // Clear form for next entry
        _quantityController.clear();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('সফলভাবে কোড জেনারেট করা হয়েছে: $uniqueCode'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 5),
          ),
        );
      } else {
        throw Exception('Database insertion failed');
      }
    } catch (e) {
      print('Error generating code: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('কোড জেনারেট করতে সমস্যা হয়েছে: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }
}