import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({super.key});

  @override
  _RegistrationPageState createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  final _formKey = GlobalKey<FormState>();
  final _supabase = Supabase.instance.client;
  
  String _selectedUserType = 'farmer';
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _nidController = TextEditingController();
  final TextEditingController _districtController = TextEditingController();
  final TextEditingController _upazilaController = TextEditingController();

  final List<String> _districts = [
    'ঢাকা', 'চট্টগ্রাম', 'রাজশাহী', 'খুলনা', 'বরিশাল', 'সিলেট', 'রংপুর', 'ময়মনসিংহ'
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('অ্যাকাউন্ট খুলুন (Open an account)'),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _selectedUserType,
                  decoration: InputDecoration(
                    labelText: 'ব্যবহারকারীর ধরন (User Type)',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    DropdownMenuItem(value: 'farmer', child: Text('চাষী (Farmer)')),
                    DropdownMenuItem(value: 'miller', child: Text('চালকল মালিক (Miller)')),
                    DropdownMenuItem(value: 'wholeseller', child: Text('পাইকারী বিক্রেতা (Wholeseller)')),
                    DropdownMenuItem(value: 'retailer', child: Text('খুচরা বিক্রেতা (Retailer)')),
                    DropdownMenuItem(value: 'consumer', child: Text('ভোক্তা (Consumer)')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedUserType = value!;
                    });
                  },
                ),
                SizedBox(height: 20),
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'নাম (Name)',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'দয়া করে নাম লিখুন';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 20),
                TextFormField(
                  controller: _mobileController,
                  decoration: InputDecoration(
                    labelText: 'মোবাইল নম্বর (Mobile Number)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'দয়া করে মোবাইল নম্বর লিখুন';
                    }
                    if (value.length != 11) {
                      return 'সঠিক মোবাইল নম্বর লিখুন';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 20),
                TextFormField(
                  controller: _nidController,
                  decoration: InputDecoration(
                    labelText: 'জাতীয় পরিচয়পত্র নম্বর (NID)',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'দয়া করে NID নম্বর লিখুন';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 20),
                DropdownButtonFormField<String>(
                  initialValue: _districtController.text.isEmpty ? null : _districtController.text,
                  decoration: InputDecoration(
                    labelText: 'জেলা (District)',
                    border: OutlineInputBorder(),
                  ),
                  items: _districts.map((district) {
                    return DropdownMenuItem(
                      value: district,
                      child: Text(district),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _districtController.text = value!;
                    });
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'দয়া করে জেলা নির্বাচন করুন';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 20),
                TextFormField(
                  controller: _upazilaController,
                  decoration: InputDecoration(
                    labelText: 'উপজেলা/থানা (Upazila/Thana)',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'দয়া করে উপজেলা/থানা লিখুন';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _registerUser,
                    child: Text(
                      'রেজিস্টার করুন (Register)',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _registerUser() async {
    if (_formKey.currentState!.validate()) {
      try {
        final response = await _supabase.from('users').insert({
          'user_type': _selectedUserType,
          'name': _nameController.text,
          'mobile': _mobileController.text,
          'nid': _nidController.text,
          'district': _districtController.text,
          'upazila': _upazilaController.text,
        }).select();
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('সফলভাবে রেজিস্টার করা হয়েছে!')),
        );
        
        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('রেজিস্টার করতে সমস্যা হয়েছে: $e')),
        );
      }
    }
  }
}