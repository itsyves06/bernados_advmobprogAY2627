import 'profile_screen.dart';
import 'package:flutter/material.dart';
import 'product_screen.dart';
import 'cart_screen.dart';
import 'chat_screen.dart';

class HomeScreen extends StatefulWidget {
  final String username;
  const HomeScreen({super.key, required this.username});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;
  final PageController pageController = PageController();

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          elevation: 2,
          title: Align(
            alignment: Alignment.centerLeft,
            child: Image.asset(
              'assets/images/nubdexchange_logo.png',
              width: 100,
              height: 32,
              fit: BoxFit.contain,
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.settings, size: 24),
              onPressed: () => Navigator.pushNamed(context, '/settings'),
            ),
          ],
        ),
        body: PageView(
          physics: const NeverScrollableScrollPhysics(),
          controller: pageController,
          children: const [
            ProductScreen(),
            CartScreen(), //This is the cart screen that shows all the items in the cart.
            ProfileScreen(), //This is the profile screen that shows the user's profile information.
          ],
          onPageChanged: (page) {
            setState(() {
              selectedIndex = page;
            });
          },
        ),
       //Enhancement 2: Make the chat bottom navigation as FloatingActionButton. When in the cart_screen the FloatingActionButton must be hidden.
        floatingActionButton: selectedIndex == 1 //This sets the condition to show the FloatingActionButton only when the user is not in the cart_screen.
            ? null
            : Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: FloatingActionButton( 
                  backgroundColor: Colors.amber[400], // Fixed: moved background color property here
                  onPressed: () { 
                    Navigator.push(context, 
                    MaterialPageRoute(builder: 
                    (context) => const ChatScreen()));
                    // This is the onPressed function for the FloatingActionButton. 
                    // This is where to implement the chat logic.
                  },
                  child: const Icon(Icons.chat),
                ),
              ),
        bottomNavigationBar: BottomNavigationBar(
          showSelectedLabels: false,
          showUnselectedLabels: false,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.shop), label: 'Shop'),
            BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: 'Cart'), 
            BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
          ],
          currentIndex: selectedIndex,
          onTap: (value) {
            setState(() {
              selectedIndex = value;
              pageController.jumpToPage(value);
            });
          },
        ),
      ),
    );
  }
}