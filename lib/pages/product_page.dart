import 'package:flutter/material.dart';
import 'checkout_page.dart';
import '../models/product_model.dart';
import '../data/product_data.dart';
import '../widgets/product_card.dart';
import '../widgets/category_button.dart';

class ProductPage extends StatefulWidget {
  const ProductPage({super.key});

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  int selectedIndex = 0;
  int currentNavIndex = 0;

  Set<Product> favorites = {};
  List<Product> cart = [];

  List<Product> get filteredProducts {
    if (selectedIndex == 1) {
      return products.where((p) => p.category == "Jackets").toList();
    }

    if (selectedIndex == 2) {
      return products.where((p) => p.category == "Sneakers").toList();
    }

    return products;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Lomugdang E-Commerce Shop",
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: Colors.blue,
      ),

      body: currentNavIndex == 0
          ? buildHome()
          : currentNavIndex == 1
          ? buildFavorites()
          : buildCart(),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentNavIndex,
        selectedItemColor: Colors.red,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            currentNavIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: "Favorite",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart),
            label: "Cart",
          ),
        ],
      ),
    );
  }

  Widget buildHome() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            CategoryButton(
              title: "All",
              isSelected: selectedIndex == 0,
              onTap: () {
                setState(() {
                  selectedIndex = 0;
                });
              },
            ),
            CategoryButton(
              title: "Jackets",
              isSelected: selectedIndex == 1,
              onTap: () {
                setState(() {
                  selectedIndex = 1;
                });
              },
            ),
            CategoryButton(
              title: "Sneakers",
              isSelected: selectedIndex == 2,
              onTap: () {
                setState(() {
                  selectedIndex = 2;
                });
              },
            ),
          ],
        ),

        Expanded(
          child: GridView.builder(
            itemCount: filteredProducts.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisExtent: 260,
            ),
            itemBuilder: (context, index) {
              Product product = filteredProducts[index];

              return ProductCard(
                product: product,
                isFavorite: favorites.contains(product),
                isInCart: cart.contains(product),
                onFavorite: () {
                  setState(() {
                    if (favorites.contains(product)) {
                      favorites.remove(product);
                    } else {
                      favorites.add(product);
                    }
                  });
                },
                onAddToCart: () {
                  setState(() {
                    cart.add(product);
                  });
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget buildFavorites() {
    if (favorites.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.favorite_border, size: 60, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              "No favorites yet",
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }
    return GridView.builder(
      itemCount: favorites.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisExtent: 260,
      ),
      itemBuilder: (context, index) {
        Product product = favorites.elementAt(index);

        return ProductCard(
          product: product,
          isFavorite: true,
          isInCart: cart.contains(product),
          onFavorite: () {
            setState(() {
              favorites.remove(product);
            });
          },
          onAddToCart: () {
            setState(() {
              if (cart.contains(product)) {
                cart.remove(product);
              } else {
                cart.add(product);
              }
            });
          },
        );
      },
    );
  }

  Widget buildCart() {
    if (cart.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_cart_outlined, size: 60, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              "Cart is empty",
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    final uniqueCartItems = cart.toSet().toList();

    double totalPrice = cart.fold(
      0,
      (sum, item) => sum + double.parse(item.price.replaceAll(',', '')),
    );

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            itemCount: uniqueCartItems.length,
            itemBuilder: (context, index) {
              Product product = uniqueCartItems[index];
              int quantity = cart.where((item) => item == product).length;

              return CartProductCard(
                product: product,
                quantity: quantity,
                onIncrement: () => setState(() => cart.add(product)),
                onDecrement: () => setState(() => cart.remove(product)),
              );
            },
          ),
        ),

        Card(
          margin: const EdgeInsets.all(8),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Total: ₱${totalPrice.toStringAsFixed(2)}",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CheckoutPage(
                          cartItems: cart,
                          totalPrice: totalPrice,
                        ),
                      ),
                    ).then((_) {
                      // This runs AUTOMATICALLY when you return from CheckoutPage
                      setState(() {
                        cart.clear();
                      });
                    });
                  },
                  child: const Text("Checkout"),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
