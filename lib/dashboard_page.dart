import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'recipe_list_page.dart';
import 'favorites_page.dart';
import 'recipe_detail_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  String? expandedDocId;
  List<QueryDocumentSnapshot>? _cachedTrending;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(duration: const Duration(milliseconds: 800), vsync: this);
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut));
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFFFF6B35), Color(0xFFFFA726)]),
          ),
        ),
        title: const Text("Resepin", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        actions: [
          IconButton(onPressed: () => _showSettingsMenu(context), icon: const Icon(Icons.more_vert, color: Colors.white)),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWelcomeSection(),
              const SizedBox(height: 25),
              _buildQuickActions(),
              const SizedBox(height: 30),
              _buildTrendingSection(),
              const SizedBox(height: 30),
              _buildRecommendationsSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text("Selamat Datang! 👋", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)]),
              child: const Icon(Icons.waving_hand, color: Color(0xFFFF6B35)),
            ),
          ],
        ),
        const Text("Jelajahi resep masakan Indonesia favoritmu", style: TextStyle(color: Colors.grey)),
      ],
    );
  }

  Widget _buildQuickActions() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.4,
      children: [
        _buildActionCard("Scan Makanan", "Ambil foto & resep", Icons.camera_alt, const Color(0xFFFF6B35), () => _navigateToScan()),
        _buildActionCard("Resep Makanan", "Koleksi Lezat", Icons.fastfood, const Color(0xFF4CAF50), () => _navigateToRecipes('makanan')),
        _buildActionCard("Resep Minuman", "Segar & Nikmat", Icons.local_drink, const Color(0xFF42A5F5), () => _navigateToRecipes('minuman')),
        _buildActionCard("Favorit", "Disukai", Icons.favorite, const Color(0xFFEC407A), () => _navigateToFavorites()),
      ],
    );
  }

  Widget _buildActionCard(String title, String sub, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: color.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))]),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 28),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
            Text(sub, style: const TextStyle(color: Colors.white70, fontSize: 11)),
          ],
        ),
      ),
    );
  }

  Widget _buildTrendingSection() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Row(
              children: [
                Icon(Icons.trending_up, color: Color(0xFFFF6B35)),
                SizedBox(width: 12),
                Text("Daftar Resep Saat Ini", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 15),
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('recipes').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Text("Belum ada data resep.");
                
                _cachedTrending = snapshot.data!.docs;
                return Column(
                  children: _cachedTrending!.map((doc) {
                    var data = doc.data() as Map<String, dynamic>;
                    bool isExpanded = expandedDocId == doc.id;
                    return _buildExpandableCard(doc.id, data, isExpanded);
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpandableCard(String id, Map<String, dynamic> data, bool isExpanded) {
    // Memastikan kategori tidak sensitif huruf besar
    String category = (data['category'] ?? '').toString().toLowerCase();
    
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          ListTile(
            leading: CircleAvatar(
              backgroundColor: category == 'makanan' ? Colors.orange : Colors.blue,
              child: Icon(category == 'makanan' ? Icons.fastfood : Icons.local_drink, color: Colors.white, size: 18),
            ),
            title: Text(data['name'] ?? 'Tanpa Nama', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            trailing: Icon(isExpanded ? Icons.expand_less : Icons.expand_more),
            onTap: () => setState(() => expandedDocId = isExpanded ? null : id),
          ),
          if (isExpanded) _buildRecipeDetailSnippet(data),
        ],
      ),
    );
  }

  Widget _buildRecipeDetailSnippet(Map<String, dynamic> data) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.grey.shade50,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(data['description'] ?? 'Tidak ada deskripsi.', style: const TextStyle(fontSize: 13, color: Colors.black87)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _miniNutrisi("Waktu", data['cookTime'] ?? '-'),
              _miniNutrisi("Level", data['difficulty'] ?? '-'),
              _miniNutrisi("Dilihat", "${data['searchCount'] ?? 0}"),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _navigateToRecipeDetail(data),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF6B35), foregroundColor: Colors.white),
              child: const Text("Lihat Detail Lengkap"),
            ),
          )
        ],
      ),
    );
  }

  Widget _miniNutrisi(String label, String value) {
    return Column(
      children: [
        Text(value.toString(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFFFF6B35))),
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
      ],
    );
  }

  Widget _buildRecommendationsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text("Rekomendasi Hari Ini 🍽️", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            TextButton(onPressed: () => _navigateToRecipes('all'), child: const Text("Lihat Semua", style: TextStyle(color: Color(0xFFFF6B35)))),
          ],
        ),
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('recipes').limit(3).snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const SizedBox();
            return Column(
              children: snapshot.data!.docs.map((doc) {
                return _buildSimpleRecipeCard(doc.data() as Map<String, dynamic>);
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSimpleRecipeCard(Map<String, dynamic> data) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(10),
        leading: Container(
          width: 60, height: 60,
          decoration: BoxDecoration(color: const Color(0xFFFF6B35).withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
          child: const Icon(Icons.restaurant, color: Color(0xFFFF6B35)),
        ),
        title: Text(data['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(data['difficulty'] ?? 'Mudah', style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 14),
        onTap: () => _navigateToRecipeDetail(data),
      ),
    );
  }

  void _navigateToScan() => Navigator.push(context, MaterialPageRoute(builder: (context) => const RecipeListPage(category: 'scan')));
  void _navigateToRecipes(String category) => Navigator.push(context, MaterialPageRoute(builder: (context) => RecipeListPage(category: category)));
  void _navigateToFavorites() {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => const FavoritesPage()),
  );
}
  void _navigateToRecipeDetail(Map<String, dynamic> data) => Navigator.push(context, MaterialPageRoute(builder: (context) => RecipeDetailPage(recipe: data)));

  void _showSettingsMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(leading: const Icon(Icons.settings), title: const Text("Pengaturan"), onTap: () {}),
            ListTile(leading: const Icon(Icons.logout, color: Colors.red), title: const Text("Keluar"), onTap: () {}),
          ],
        ),
      ),
    );
  }
}