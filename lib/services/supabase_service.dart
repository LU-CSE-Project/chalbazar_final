import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/rice_lot_model.dart';
import '../models/price_setting_model.dart';

class SupabaseService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Rice Lot Operations
  Future<RiceLot?> getRiceLotByCode(String uniqueCode) async {
    try {
      final response = await _supabase
          .from('rice_lots')
          .select('*, users(name)')
          .eq('unique_code', uniqueCode)
          .single();
      
      return RiceLot.fromMap(response);
    } catch (e) {
      return null;
    }
  }

  Future<List<RiceLot>> getRiceLotsByFarmer(String farmerId) async {
    final response = await _supabase
        .from('rice_lots')
        .select()
        .eq('farmer_id', farmerId)
        .order('created_at', ascending: false);
    
    return response.map<RiceLot>((lot) => RiceLot.fromMap(lot)).toList();
  }

  // Price Setting Operations
  Future<PriceSetting?> getPriceSetting(String userType, String riceType) async {
    try {
      final response = await _supabase
          .from('price_settings')
          .select()
          .eq('user_type', userType)
          .eq('rice_type', riceType)
          .order('created_at', ascending: false)
          .limit(1)
          .single();
      
      return PriceSetting.fromMap(response);
    } catch (e) {
      return null;
    }
  }

  Future<void> updatePriceSetting(PriceSetting setting) async {
    await _supabase.from('price_settings').insert({
      'user_type': setting.userType,
      'rice_type': setting.riceType,
      'past_price': setting.pastPrice,
      'updated_price': setting.updatedPrice,
      'past_profit_percentage': setting.pastProfitPercentage,
      'updated_profit_percentage': setting.updatedProfitPercentage,
    });
  }

  // Transaction Operations
  Future<void> recordTransaction({
    required String uniqueCode,
    required String fromUserType,
    required String toUserType,
    required double price,
    required String transactionType,
  }) async {
    await _supabase.from('transactions').insert({
      'unique_code': uniqueCode,
      'from_user_type': fromUserType,
      'to_user_type': toUserType,
      'price': price,
      'transaction_type': transactionType,
    });
  }

  // Get last transaction price
  Future<double?> getLastTransactionPrice(String uniqueCode, String toUserType) async {
    try {
      final response = await _supabase
          .from('transactions')
          .select('price')
          .eq('unique_code', uniqueCode)
          .eq('to_user_type', toUserType)
          .order('created_at', ascending: false)
          .limit(1)
          .single();
      
      return (response['price'] as num).toDouble();
    } catch (e) {
      return null;
    }
  }
}