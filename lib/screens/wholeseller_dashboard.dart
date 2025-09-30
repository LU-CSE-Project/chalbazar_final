import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;
import '../models/user_model.dart' as my_models;
import '../models/rice_lot_model.dart';
import '../models/price_setting_model.dart';
import '../services/supabase_service.dart';
import 'homepage.dart';

class WholesellerDashboard extends StatefulWidget {
  final my_models.User user;

  const WholesellerDashboard({super.key, required this.user});

  @override
  _WholesellerDashboardState createState() => _WholesellerDashboardState();
}

class _WholesellerDashboardState extends State<WholesellerDashboard> {
  final SupabaseService _supabaseService = SupabaseService();
  final TextEditingController _uniqueCodeController = TextEditingController();
  RiceLot? _currentRiceLot;
  PriceSetting? _priceSetting;
  double? _purchasePrice;
  double? _sellingPrice;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('পাইকারী বিক্রেতার ড্যাশবোর্ড (Wholeseller Dashboard)'),
        backgroundColor: Colors.purple[700],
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
                      backgroundColor: Colors.purple[100],
                      child: Icon(Icons.store, color: Colors.purple[700]),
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
                              color: Colors.purple[800],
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
                            'মোবাইল: ${widget.user.mobile}',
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

            // Search Section
            Card(
              elevation: 4,
              child: Padding(
                padding: EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    Text(
                      'চাল লট খুঁজুন',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.purple[800],
                      ),
                    ),
                    SizedBox(height: 20),
                    TextFormField(
                      controller: _uniqueCodeController,
                      decoration: InputDecoration(
                        labelText: 'ইউনিক কোড লিখুন (Enter Unique Code)',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.qr_code),
                        suffixIcon: IconButton(
                          icon: Icon(Icons.search),
                          onPressed: _searchRiceLot,
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            // Display Results
            if (_currentRiceLot != null) ..._buildRiceLotInfo(),
            if (_currentRiceLot != null && _priceSetting != null) ..._buildPriceInfo(),
            if (_currentRiceLot != null && _purchasePrice != null && _sellingPrice != null) 
              _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildRiceLotInfo() {
    return [
      SizedBox(height: 20),
      Card(
        elevation: 4,
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'চাল লটের তথ্য (Rice Lot Information)',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),
              ListTile(
                leading: Icon(Icons.code, color: Colors.purple),
                title: Text('ইউনিক কোড'),
                subtitle: Text(_currentRiceLot!.uniqueCode, style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              ListTile(
                leading: Icon(Icons.agriculture, color: Colors.purple),
                title: Text('চালের ধরণ'),
                subtitle: Text(_currentRiceLot!.type, style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              ListTile(
                leading: Icon(Icons.scale, color: Colors.purple),
                title: Text('চালের পরিমাণ'),
                subtitle: Text('${_currentRiceLot!.quantityKg} কেজি', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    ];
  }

  List<Widget> _buildPriceInfo() {
    return [
      SizedBox(height: 20),
      Card(
        elevation: 4,
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'মূল্য তথ্য (Price Information)',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),
              ListTile(
                leading: Icon(Icons.shopping_cart, color: Colors.green),
                title: Text('আপনার ক্রয়মূল্যঃ'),
                subtitle: Text(
                  '${_purchasePrice?.toStringAsFixed(2)} টাকা/কেজি',
                  style: TextStyle(fontSize: 16, color: Colors.green, fontWeight: FontWeight.bold),
                ),
              ),
              ListTile(
                leading: Icon(Icons.sell, color: Colors.blue),
                title: Text('আপনার বিক্রয়মূল্যঃ'),
                subtitle: Text(
                  '${_sellingPrice?.toStringAsFixed(2)} টাকা/কেজি',
                  style: TextStyle(fontSize: 16, color: Colors.blue, fontWeight: FontWeight.bold),
                ),
              ),
              ListTile(
                leading: Icon(Icons.trending_up, color: Colors.purple),
                title: Text('মুনাফার হার'),
                subtitle: Text(
                  '${_priceSetting!.updatedProfitPercentage}%',
                  style: TextStyle(fontSize: 14, color: Colors.purple, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    ];
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 20),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed: _confirmPurchase,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple[700],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: EdgeInsets.symmetric(vertical: 15),
              ),
              child: Text(
                'ক্রয় নিশ্চিত করুন (Confirm Purchase)',
                style: TextStyle(fontSize: 16, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _searchRiceLot() async {
    if (_uniqueCodeController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('দয়া করে ইউনিক কোড লিখুন'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      final riceLot = await _supabaseService.getRiceLotByCode(_uniqueCodeController.text);
      
      if (riceLot == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('ইউনিক কোডটি পাওয়া যায়নি'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Get miller's selling price (last transaction price to miller)
      final millerSellingPrice = await _supabaseService.getLastTransactionPrice(
        riceLot.uniqueCode, 
        'miller'
      );

      if (millerSellingPrice == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('চালকল মালিকের বিক্রয় মূল্য পাওয়া যায়নি'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      final priceSetting = await _supabaseService.getPriceSetting('wholeseller', riceLot.type);

      if (priceSetting == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('এই চালের ধরনের জন্য মূল্য নির্ধারণ করা হয়নি'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      setState(() {
        _currentRiceLot = riceLot;
        _priceSetting = priceSetting;
        _purchasePrice = millerSellingPrice;
        _sellingPrice = _calculateSellingPrice(_purchasePrice!, priceSetting.updatedProfitPercentage!);
      });

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('তথ্য খুঁজে পেতে সমস্যা: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  double _calculateSellingPrice(double purchasePrice, double profitPercentage) {
    return purchasePrice * (1 + profitPercentage / 100);
  }

  Future<void> _confirmPurchase() async {
    try {
      // Record transaction
      await _supabaseService.recordTransaction(
        uniqueCode: _currentRiceLot!.uniqueCode,
        fromUserType: 'miller',
        toUserType: 'wholeseller',
        price: _purchasePrice!,
        transactionType: 'purchase',
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('সফলভাবে ক্রয় নিশ্চিত করা হয়েছে'),
          backgroundColor: Colors.green,
        ),
      );

      // Reset form
      setState(() {
        _currentRiceLot = null;
        _priceSetting = null;
        _purchasePrice = null;
        _sellingPrice = null;
        _uniqueCodeController.clear();
      });

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('ক্রয় নিশ্চিত করতে সমস্যা: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    _uniqueCodeController.dispose();
    super.dispose();
  }
}