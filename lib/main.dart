import 'package:flutter/material.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

void main() {
  runApp(const MyApp());
}

class Product {
  final int id;
  final String title;

  Product({required this.id, required this.title});
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      home: const InfiniteListScreen(),
    );
  }
}

class InfiniteListScreen extends StatefulWidget {
  const InfiniteListScreen({super.key});

  @override
  State<InfiniteListScreen> createState() => _InfiniteListScreenState();
}

class _InfiniteListScreenState extends State<InfiniteListScreen> {
  static const int _pageSize = 15;

  final List<Product> _allLocalProducts = List.generate(
    1000,
    (i) => Product(id: i + 1, title: "ကုန်ပစ္စည်း အမှတ် - ${i + 1}"),
  );

  late final PagingController<int, Product> _pagingController =
      PagingController<int, Product>(
        value: PagingState<int, Product>(),
        getNextPageKey: (state) {
          final loadedItems = state.items?.length ?? 0;

          if (loadedItems >= 100) return null;

          return (loadedItems ~/ _pageSize) + 1;
        },
        fetchPage: (pageKey) async {
          await Future.delayed(const Duration(seconds: 1));

          final startIndex = (pageKey - 1) * _pageSize;

          if (startIndex >= 100) return [];

          final endIndex = startIndex + _pageSize;

          return _allLocalProducts.sublist(
            startIndex,
            endIndex > 100 ? 100 : endIndex,
          );
        },
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Pagination v5.1.1 Fixed"),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: ValueListenableBuilder<PagingState<int, Product>>(
        valueListenable: _pagingController,
        builder: (context, state, _) {
          return PagedListView<int, Product>(
            state: state,
            fetchNextPage: _pagingController.fetchNextPage,
            builderDelegate: PagedChildBuilderDelegate<Product>(
              itemBuilder: (context, item, index) {
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    leading: CircleAvatar(child: Text("${item.id}")),
                    title: Text(item.title),
                  ),
                );
              },
              firstPageProgressIndicatorBuilder: (_) =>
                  const Center(child: CircularProgressIndicator()),
              newPageProgressIndicatorBuilder: (_) =>
                  const Center(child: CircularProgressIndicator()),
              noItemsFoundIndicatorBuilder: (_) =>
                  const Center(child: Text("No Items Found")),
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _pagingController.dispose();
    super.dispose();
  }
}
