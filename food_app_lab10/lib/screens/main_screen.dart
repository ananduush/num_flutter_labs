import 'package:flutter/material.dart';
import '../models/item.dart';
import '../models/customer.dart';
import '../widgets/menu_list_item.dart';
import '../widgets/dragging_list_item.dart';
import '../widgets/customer_cart.dart';
import 'order_page.dart';

const List<Item> _items = [
  Item(
    name: 'Green Tea',
    totalPriceCents: 200,
    uid: '1',
    imageProvider: AssetImage('assets/green_tea.jpg'),
  ),
  Item(
    name: 'Black Tea',
    totalPriceCents: 250,
    uid: '2',
    imageProvider: AssetImage('assets/black_tea.jpg'),
  ),
  Item(
    name: 'Milk Tea',
    totalPriceCents: 300,
    uid: '3',
    imageProvider: AssetImage('assets/milk_tea.jpg'),
  ),
  Item(
    name: 'Dumplings',
    totalPriceCents: 500,
    uid: '4',
    imageProvider: AssetImage('assets/dumplings.jpg'),
  ),
  Item(
    name: 'Noodle Soup',
    totalPriceCents: 600,
    uid: '5',
    imageProvider: AssetImage('assets/noodle_soup.jpg'),
  ),
  Item(
    name: 'Fried Rice',
    totalPriceCents: 700,
    uid: '6',
    imageProvider: AssetImage('assets/fried_rice.jpg'),
  ),
  Item(
    name: 'Cake Slice',
    totalPriceCents: 400,
    uid: '7',
    imageProvider: AssetImage('assets/cake.jpg'),
  ),
];

class MainScreen extends StatefulWidget {
  const MainScreen({super.key, required this.user});

  final Customer user;

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Food Ordering'),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Center(
              child: Text(
                'Welcome, ${widget.user.name}',
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _buildMenuList(),
          ),
          _buildUserCart(),
        ],
      ),
    );
  }

  Widget _buildMenuList() {
    return ListView.separated(
      padding: const EdgeInsets.all(16.0),
      itemCount: _items.length,
      separatorBuilder: (context, index) {
        return const SizedBox(height: 12.0);
      },
      itemBuilder: (context, index) {
        final item = _items[index];
        return _buildMenuItem(item: item);
      },
    );
  }

  Widget _buildMenuItem({required Item item}) {
    return GestureDetector(
      onTap: () {
        _itemDroppedOnCustomerCart(item: item);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${item.name} added to cart!'),
            duration: const Duration(seconds: 2),
            backgroundColor: Colors.green,
          ),
        );
      },
      child: LongPressDraggable<Item>(
        data: item,
        dragAnchorStrategy: pointerDragAnchorStrategy,
        feedback: DraggingListItem(
          dragKey: GlobalKey(),
          photoProvider: item.imageProvider,
        ),
        child: MenuListItem(
          name: item.name,
          price: item.formattedTotalItemPrice,
          photoProvider: item.imageProvider,
        ),
      ),
    );
  }

  Widget _buildUserCart() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 20.0),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6.0),
              child: DragTarget<Item>(
                builder: (context, candidateItems, rejectedItems) {
                  return GestureDetector(
                    onTap: () {
                      if (widget.user.items.isNotEmpty) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => OrderPage(items: widget.user.items),
                          ),
                        );
                      }
                    },
                    child: CustomerCart(
                      hasItems: widget.user.items.isNotEmpty,
                      highlighted: candidateItems.isNotEmpty,
                      customer: widget.user,
                    ),
                  );
                },
                onAcceptWithDetails: (details) {
                  _itemDroppedOnCustomerCart(item: details.data);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _itemDroppedOnCustomerCart({required Item item}) {
    setState(() {
      widget.user.items.add(item);
    });
  }
}