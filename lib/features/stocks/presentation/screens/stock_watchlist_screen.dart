import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/stock.dart';
import '../providers/stock_provider.dart';
import '../widgets/stocks_list_widget.dart';
import '../widgets/stock_error_widget.dart';

class StockWatchlistScreen extends ConsumerStatefulWidget {
  const StockWatchlistScreen({super.key});

  @override
  ConsumerState<StockWatchlistScreen> createState() =>
      _StockWatchlistScreenState();
}

class _StockWatchlistScreenState extends ConsumerState<StockWatchlistScreen> {
  late TextEditingController searchController;

  @override
  void initState() {
    super.initState();
    searchController = TextEditingController();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stocksAsyncValue = ref.watch(stocksProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Stock Watchlist',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 24,
            color: Color(0xFF061A40),
          ),
        ),
        centerTitle: false,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        color: const Color(0xFFF4F7FB),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            children: [
              
              const SizedBox(height: 12),
              Expanded(
                child: stocksAsyncValue.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, stackTrace) {
                    final isNetworkError = error is NetworkException;
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (isNetworkError) {
                        showOfflineDialog(context, ref);
                      }
                    });
                    return StockErrorWidget(
                      error: error,
                      onRetry: () => ref.invalidate(stocksProvider),
                    );
                  },
                  data: (stocks) {
                    final filteredStocks = ref.watch(filteredStocksProvider);

                    return StocksListWidget(
                      stocks: filteredStocks,
                      searchController: searchController,
                      onRefresh: () async {
                        ref.invalidate(stocksProvider);
                        await ref.read(stocksProvider.future);
                      },
                      onStockTap: (stock) => showStockDialog(context, stock),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void showOfflineDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('No Internet Connection'),
        content: const Text(
          'Please check your internet connection and try again.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              ref.invalidate(stocksProvider);
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  void showStockDialog(BuildContext context, Stock stock) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Symbol: ${stock.symbol}'),
        duration: const Duration(seconds: 2),
      ),
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(stock.symbol),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Name: ${stock.name}'),
            const SizedBox(height: 8),
            Text('Price: \$${stock.currentPrice.toStringAsFixed(2)}'),
            const SizedBox(height: 8),
            Text(
              'Change: ${stock.change >= 0 ? '+' : ''}${stock.change.toStringAsFixed(2)}',
            ),
            const SizedBox(height: 8),
            Text(
              '% Change: ${stock.percentChange >= 0 ? '+' : ''}${stock.percentChange.toStringAsFixed(2)}%',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
