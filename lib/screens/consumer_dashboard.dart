import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;
import '../models/user_model.dart' as my_models;
import '../models/rice_lot_model.dart';
import '../services/supabase_service.dart';
import 'homepage.dart';

class ConsumerDashboard extends StatefulWidget {
  final my_models.User user;

  const ConsumerDashboard({super.key, required this.user});

  @override
  _ConsumerDashboardState createState() => _ConsumerDashboardState();
}

class _ConsumerDashboardState extends State<ConsumerDashboard> {
  final SupabaseService _supabaseService = SupabaseService();
  final TextEditingController _uniqueCodeController = TextEditingController();
  RiceLot? _currentRiceLot;
  double? _purchasePrice;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('ভোক্তার ড্যাশবোর্ড (Consumer Dashboard)'),
        backgroundColor: Colors.teal[700],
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
                      backgroundColor: Colors.teal[100],
                      child: Icon(Icons.person, color: Colors.teal[700]),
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
                              color: Colors.teal[800],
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
                      'চালের ট্রেসিবিলিটি চেক করুন (Check Rice Traceability)',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.teal[800],
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'ইউনিক কোড দিয়ে চালের সম্পূর্ণ ইতিহাস দেখুন',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                      textAlign: TextAlign.center,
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
            if (_currentRiceLot != null && _purchasePrice != null) ..._buildPriceInfo(),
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
                leading: Icon(Icons.code, color: Colors.teal),
                title: Text('ইউনিক কোড'),
                subtitle: Text(_currentRiceLot!.uniqueCode, style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              ListTile(
                leading: Icon(Icons.agriculture, color: Colors.teal),
                title: Text('চালের ধরণ'),
                subtitle: Text(_currentRiceLot!.type, style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              ListTile(
                leading: Icon(Icons.scale, color: Colors.teal),
                title: Text('চালের পরিমাণ'),
                subtitle: Text('${_currentRiceLot!.quantityKg} কেজি', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              ListTile(
                leading: Icon(Icons.calendar_today, color: Colors.teal),
                title: Text('উৎপাদনের তারিখ'),
                subtitle: Text(
                  '${_currentRiceLot!.createdAt.day}/${_currentRiceLot!.createdAt.month}/${_currentRiceLot!.createdAt.year}',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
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
              SizedBox(height: 10),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.teal[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'এই মূল্যটি খুচরা বিক্রেতার কাছ থেকে ক্রয়ের জন্য প্রযোজ্য',
                  style: TextStyle(fontSize: 14, color: Colors.teal[800]),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    ];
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

      // Get retailer's selling price (last transaction price to retailer)
      final retailerSellingPrice = await _supabaseService.getLastTransactionPrice(
        riceLot.uniqueCode, 
        'retailer'
      );

      setState(() {
        _currentRiceLot = riceLot;
        _purchasePrice = retailerSellingPrice;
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

  @override
  void dispose() {
    _uniqueCodeController.dispose();
    super.dispose();
  }
}