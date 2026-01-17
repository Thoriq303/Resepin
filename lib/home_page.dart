import 'package:flutter/material.dart';
import 'dashboard_page.dart';
import 'recipe_list_page.dart';
import 'favorites_page.dart'; 
import 'history_page.dart';  
import 'camera_scanner_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  int _selectedIndex = 0; 

  // Fungsi untuk menentukan konten Body
  Widget _getBody() {
    switch (_selectedIndex) {
      case 0: 
        return const DashboardPage();
      case 1: 
        // Halaman Resep dengan TabController internal
        return DefaultTabController(
          length: 2,
          child: Scaffold(
            appBar: AppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              title: const Text("Kategori Resep", style: TextStyle(color: Colors.black)),
              bottom: const TabBar(
                labelColor: Color(0xFFFF6B35),
                unselectedLabelColor: Colors.grey,
                indicatorColor: Color(0xFFFF6B35),
                tabs: [
                  Tab(text: "Makanan", icon: Icon(Icons.restaurant)),
                  Tab(text: "Minuman", icon: Icon(Icons.local_drink)),
                ],
              ),
            ),
            body: const TabBarView(
              children: [
                RecipeListPage(category: 'makanan'),
                RecipeListPage(category: 'minuman'),
              ],
            ),
          ),
        );
      case 2: 
        return const CameraScannerPage(); 
      case 3: 
        return const FavoritesPage(); 
      case 4: 
        return const HistoryPage();
      default: 
        return const DashboardPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _getBody(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFFFF6B35),
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Beranda'),
          BottomNavigationBarItem(icon: Icon(Icons.restaurant_menu), label: 'Resep'),
          BottomNavigationBarItem(icon: Icon(Icons.camera_alt), label: 'Scan'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'Favorit'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'Riwayat'),
        ],
      ),
    );
  }
}