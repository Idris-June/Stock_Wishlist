import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/stock_model.dart';

abstract class StockRemoteDataSource {
  Future<List<StockModel>> fetchStocks(List<String> symbols);
  Future<StockModel> fetchStock(String symbol);
}

class StockRemoteDataSourceImpl implements StockRemoteDataSource {
  final http.Client httpClient;

  StockRemoteDataSourceImpl({required this.httpClient});

  @override
  Future<List<StockModel>> fetchStocks(List<String> symbols) async {
    final futures = symbols.map((symbol) => fetchStock(symbol)).toList();
    return await Future.wait(futures);
  }

  @override
  Future<StockModel> fetchStock(String symbol) async {
    try {
      final quoteUrl = Uri.parse(
        '${AppConstants.finnhubBaseUrl}${AppConstants.quoteEndpoint}?symbol=$symbol&token=${AppConstants.finnhubApiKey}',
      );

      final quoteResponse = await httpClient.get(quoteUrl).timeout(
        const Duration(seconds: AppConstants.apiTimeoutSeconds),
        onTimeout: () => throw NetworkException(message: 'Request timeout'),
      );

      if (quoteResponse.statusCode == 200) {
        final quoteJson = jsonDecode(quoteResponse.body) as Map<String, dynamic>;
        print('Quote JSON for $symbol: $quoteJson'); // Debug log

        if (quoteJson.isEmpty || quoteJson['c'] == null) {
          throw ApiException(
            message: 'Invalid stock symbol or no data available',
            statusCode: quoteResponse.statusCode,
          );
        }

        final companyName = await _fetchCompanyName(symbol);
        return StockModel.fromJson(quoteJson, symbol, companyName);
      } else if (quoteResponse.statusCode == 429) {
        throw ApiException(
          message: 'Rate limited. Please retry later.',
          statusCode: quoteResponse.statusCode,
        );
      } else {
        throw ApiException(
          message: 'Failed to fetch stock data',
          statusCode: quoteResponse.statusCode,
        );
      }
    } on ApiException {
      rethrow;
    } catch (e) {
      throw NetworkException(message: 'Unexpected error: $e');
    }
  }
  Future<String> _fetchCompanyName(String symbol) async {
    try {
      final url = Uri.parse(
        '${AppConstants.finnhubBaseUrl}${AppConstants.companyProfileEndpoint}?symbol=$symbol&token=${AppConstants.finnhubApiKey}',
      );

      final response = await httpClient.get(url).timeout(
        const Duration(seconds: AppConstants.apiTimeoutSeconds),
        onTimeout: () => throw NetworkException(message: 'Request timeout'),
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return (json['name'] as String?)?.trim() ?? symbol;
      }
      return symbol;
    } catch (_) {
      return symbol;
    }
  }}
