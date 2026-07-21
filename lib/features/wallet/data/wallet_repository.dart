import 'package:dio/dio.dart';
import 'package:livrauto/core/models/wallet_summary_model.dart';
import 'package:livrauto/services/api_service.dart';

class WalletRepository {
  final ApiService _apiService;

  WalletRepository(this._apiService);

  Future<WalletSummaryModel> getWalletSummary(String filter) async {
    try {
      final response = await _apiService.get('/api/wallet/summary?filter=$filter');
      final data = response.data['data'] ?? response.data;
      return WalletSummaryModel.fromJson(data);
    } catch (e) {
      if (e is DioException && e.response != null) {
        throw Exception(e.response?.data['status_message'] ?? 'Erreur API inconnue');
      }
      throw Exception('Erreur réseau ou interne');
    }
  }
}
