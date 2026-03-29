import '../entities/stock.dart';

abstract class StockRepository {
  Future<List<Stock>> fetchStocks(List<String> symbols);
  Future<Stock> fetchStock(String symbol);
}
