import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stock_watchlist/features/stocks/presentation/providers/stock_provider.dart';
import '../../domain/entities/stock.dart';
import 'stock_tile.dart';
import 'empty_widget.dart';

class StocksListWidget extends ConsumerWidget {
  final List<Stock> stocks;
  final Future<void> Function() onRefresh;
  final void Function(Stock) onStockTap;
  final TextEditingController searchController;

  const StocksListWidget({
    super.key,
    required this.stocks,
    required this.onRefresh,
    required this.onStockTap,
    required this.searchController,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    return Container(
      color: const Color(0xFFF4F7FB),
      child: RefreshIndicator(
        color: const Color(0xFF1565C0),
        onRefresh: onRefresh,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 20),
          children: [
            const SizedBox(height: 12),

            /// 🔥 SEARCH FIELD (FIXED)
            TextField(
              controller: searchController,
              onChanged: (value) {
                ref.read(searchQueryProvider.notifier).update(value);
              },
              decoration: InputDecoration(
                hintText: 'Search stocks',
                hintStyle: const TextStyle(color: Color(0xFF707C98)),
                prefixIcon: const Icon(Icons.search, color: Color(0xFF6078A9)),
                filled: true,
                fillColor: Colors.white,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF1565C0)),
                ),
              ),
            ),

            const SizedBox(height: 10),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Instrument',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF6F7C98),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Price Change',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF6F7C98),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            if (stocks.isEmpty)
              const EmptyWidget()
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: stocks.length,
                itemBuilder: (context, index) {
                  final stock = stocks[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: StockTile(
                      stock: stock,
                      onTap: () => onStockTap(stock),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}