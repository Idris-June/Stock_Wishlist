import '../../domain/entities/stock.dart';

class StockModel extends Stock {
  StockModel({
    required super.symbol,
    required super.name,
    required super.currentPrice,
    required super.change,
    required super.percentChange,
  });

  factory StockModel.fromJson(Map<String, dynamic> json, String symbol, [String name = '']) {
    return StockModel(
      symbol: symbol,
      name: name.isNotEmpty ? name : symbol,
      currentPrice: (json['c'] as num?)?.toDouble() ?? 0.0,
      change: (json['d'] as num?)?.toDouble() ?? 0.0,
      percentChange: (json['dp'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'symbol': symbol,
      'name': name,
      'currentPrice': currentPrice,
      'change': change,
      'percentChange': percentChange,
    };
  }

  factory StockModel.fromOurJson(Map<String, dynamic> json) {
    return StockModel(
      symbol: json['symbol'] as String? ?? '',
      name: json['name'] as String? ?? '',
      currentPrice: (json['currentPrice'] as num?)?.toDouble() ?? 0.0,
      change: (json['change'] as num?)?.toDouble() ?? 0.0,
      percentChange: (json['percentChange'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
