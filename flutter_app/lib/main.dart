import "package:flutter/material.dart";
import "database_helper.dart";

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CampusEatsApp());
}

class CampusEatsApp extends StatelessWidget {
  const CampusEatsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "CampusEats",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFEF6C22)),
        scaffoldBackgroundColor: const Color(0xFFF8F5EF),
        fontFamily: "sans-serif",
      ),
      home: const CampusEatsHome(),
    );
  }
}

class CartEntry {
  final MenuItem item;
  int quantity;
  CartEntry(this.item, this.quantity);
}

class CampusEatsHome extends StatefulWidget {
  const CampusEatsHome({super.key});

  @override
  State<CampusEatsHome> createState() => _CampusEatsHomeState();
}

class _CampusEatsHomeState extends State<CampusEatsHome> {
  int pageIndex = 0;
  List<MenuItem> menu = [];
  final List<CartEntry> cart = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadMenu();
  }

  Future<void> _loadMenu() async {
    final items = await DatabaseHelper.instance.getMenuItems();
    if (mounted) setState(() { menu = items; loading = false; });
  }

  int get cartCount => cart.fold(0, (sum, entry) => sum + entry.quantity);
  int get cartTotal => cart.fold(0, (sum, entry) => sum + entry.item.price * entry.quantity);

  void addToCart(MenuItem item) {
    setState(() {
      CartEntry? entry;
      for (final candidate in cart) {
        if (candidate.item.id == item.id) {
          entry = candidate;
          break;
        }
      }
      if (entry == null) {
        cart.add(CartEntry(item, 1));
      } else {
        entry.quantity++;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      MenuPage(menu: menu, loading: loading, onAdd: addToCart),
      CartPage(
        cart: cart,
        total: cartTotal,
        onQuantityChanged: () => setState(() {}),
        onCheckout: () async {
          final order = await _showCheckout(context);
          if (order == null) return;
          await DatabaseHelper.instance.createOrder(
            customerName: order["name"]!,
            pickupLocation: order["location"]!,
            paymentMethod: order["payment"]!,
            total: cartTotal,
            items: cart.map((entry) => "${entry.quantity}x ${entry.item.name}").join(", "),
          );
          setState(() => cart.clear());
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Order placed successfully")),
            );
          }
        },
      ),
      const AdminPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: Color(0xFFEF6C22),
              child: Text("C", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
            SizedBox(width: 8),
            Text("Campus", style: TextStyle(fontWeight: FontWeight.w800)),
            Text("Eats", style: TextStyle(color: Color(0xFFEF6C22), fontWeight: FontWeight.w800)),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.icon(
              onPressed: () => setState(() => pageIndex = 1),
              icon: const Icon(Icons.shopping_bag_outlined),
              label: Text("$cartCount"),
              style: FilledButton.styleFrom(backgroundColor: const Color(0xFF25211E)),
            ),
          ),
        ],
      ),
      body: IndexedStack(index: pageIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: pageIndex,
        onDestinationSelected: (index) => setState(() => pageIndex = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.restaurant_menu), label: "Menu"),
          NavigationDestination(icon: Icon(Icons.shopping_cart_outlined), label: "Cart"),
          NavigationDestination(icon: Icon(Icons.admin_panel_settings_outlined), label: "Admin"),
        ],
      ),
    );
  }

  Future<Map<String, String>?> _showCheckout(BuildContext context) async {
    if (cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Your cart is empty")));
      return null;
    }
    final name = TextEditingController();
    String location = "Library Cafe";
    String payment = "Cash";
    return showModalBottomSheet<Map<String, String>>(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text("Checkout", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 14),
            TextField(controller: name, decoration: const InputDecoration(labelText: "Name", border: OutlineInputBorder())),
            const SizedBox(height: 12),
            DropdownButtonFormField(
              initialValue: location,
              decoration: const InputDecoration(labelText: "Pickup location", border: OutlineInputBorder()),
              items: const ["Library Cafe", "Student Center", "Science Building"]
                  .map((value) => DropdownMenuItem(value: value, child: Text(value))).toList(),
              onChanged: (value) => location = value!,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField(
              initialValue: payment,
              decoration: const InputDecoration(labelText: "Payment", border: OutlineInputBorder()),
              items: const ["Cash", "Campus Card", "GCash"]
                  .map((value) => DropdownMenuItem(value: value, child: Text(value))).toList(),
              onChanged: (value) => payment = value!,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                if (name.text.trim().isEmpty) return;
                Navigator.pop(context, {"name": name.text.trim(), "location": location, "payment": payment});
              },
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              child: Text("Place order · ₱$cartTotal"),
            ),
          ],
        ),
      ),
    );
  }
}

class MenuPage extends StatelessWidget {
  final List<MenuItem> menu;
  final bool loading;
  final ValueChanged<MenuItem> onAdd;
  const MenuPage({super.key, required this.menu, required this.loading, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(color: const Color(0xFFEF6C22), borderRadius: BorderRadius.circular(20)),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("FRESH FROM CAMPUS KITCHENS", style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text("What are you craving?", style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold)),
              SizedBox(height: 6),
              Text("Skip the line. Order ahead and pick up.", style: TextStyle(color: Colors.white)),
            ],
          ),
        ),
        const SizedBox(height: 18),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisExtent: 230,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: menu.length,
          itemBuilder: (context, index) {
            final item = menu[index];
            return Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: Center(child: Text(item.emoji, style: const TextStyle(fontSize: 52)))),
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text("₱${item.price}", style: const TextStyle(color: Color(0xFFEF6C22), fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        OutlinedButton(onPressed: () => onAdd(item), child: const Text("Add")),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class CartPage extends StatelessWidget {
  final List<CartEntry> cart;
  final int total;
  final VoidCallback onQuantityChanged;
  final VoidCallback onCheckout;
  const CartPage({super.key, required this.cart, required this.total, required this.onQuantityChanged, required this.onCheckout});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text("Your cart", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        if (cart.isEmpty)
          const Card(child: Padding(padding: EdgeInsets.all(40), child: Center(child: Text("Your cart is empty"))))
        else
          ...cart.map((entry) => Card(
                child: ListTile(
                  leading: CircleAvatar(backgroundColor: const Color(0xFFFFF2E9), child: Text(entry.item.emoji)),
                  title: Text(entry.item.name),
                  subtitle: Text("₱${entry.item.price}"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(onPressed: () { entry.quantity--; if (entry.quantity == 0) cart.remove(entry); onQuantityChanged(); }, icon: const Icon(Icons.remove)),
                      Text("${entry.quantity}"),
                      IconButton(onPressed: () { entry.quantity++; onQuantityChanged(); }, icon: const Icon(Icons.add)),
                    ],
                  ),
                ),
              )),
        if (cart.isNotEmpty) ...[
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text("Total"), Text("₱$total", style: const TextStyle(fontSize: 22, color: Color(0xFFEF6C22), fontWeight: FontWeight.bold))]),
                  const SizedBox(height: 12),
                  FilledButton(onPressed: onCheckout, style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)), child: const Text("Checkout")),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  List<CampusOrder> orders = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final value = await DatabaseHelper.instance.getOrders();
    if (mounted) setState(() => orders = value);
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text("Active orders", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          if (orders.isEmpty)
            const Card(child: Padding(padding: EdgeInsets.all(40), child: Center(child: Text("No orders yet"))))
          else
            ...orders.map((order) => Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Text("CE-${order.id}", style: const TextStyle(color: Colors.grey)),
                          Text("₱${order.total}", style: const TextStyle(color: Color(0xFFEF6C22), fontWeight: FontWeight.bold)),
                        ]),
                        Text(order.customerName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        Text(order.items),
                        Text("Pickup: ${order.pickupLocation}"),
                        const SizedBox(height: 8),
                        DropdownButtonFormField(
                          initialValue: order.status,
                          items: const ["Preparing", "Ready", "Completed"]
                              .map((status) => DropdownMenuItem(value: status, child: Text(status))).toList(),
                          onChanged: (value) async {
                            await DatabaseHelper.instance.updateOrderStatus(order.id, value!);
                            _load();
                          },
                        ),
                      ],
                    ),
                  ),
                )),
        ],
      ),
    );
  }
}
