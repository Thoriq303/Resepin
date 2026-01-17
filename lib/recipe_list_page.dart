import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RecipeListPage extends StatefulWidget {
  final String category;

  const RecipeListPage({super.key, required this.category});

  @override
  State<RecipeListPage> createState() => _RecipeListPageState();
}

class _RecipeListPageState extends State<RecipeListPage> {
  String searchQuery = "";
  String difficultyFilter = "Semua";
  final TextEditingController _searchController = TextEditingController();
  String? expandedDocId;

  final List<String> _difficulties = ["Semua", "Mudah", "Sedang", "Sulit"];

 void _toggleFavorite(Map<String, dynamic> recipe, String docId) async {
  // 1. Menentukan jalur (Jika belum ada, koleksi 'favorites' akan otomatis dibuat oleh Firebase)
  final favoriteRef = FirebaseFirestore.instance.collection('favorites').doc(docId);
  final doc = await favoriteRef.get();

  if (doc.exists) {
    // 2. Jika sudah ada, hapus (untuk membatalkan favorit)
    await favoriteRef.delete();
  } else {
    // 3. Jika belum ada, simpan data (ini yang akan memicu munculnya koleksi 'favorites')
    await favoriteRef.set({
      'name': recipe['name'],
      'category': recipe['category'],
      'description': recipe['description'],
      'difficulty': recipe['difficulty'],
      'addedAt': FieldValue.serverTimestamp(), // Sangat penting untuk pengurutan
    });
  }
}

  @override
  Widget build(BuildContext context) {
    final String categoryLower = widget.category.toLowerCase();
    final bool isFood = categoryLower == 'makanan';
    final Color primaryColor = isFood ? const Color(0xFFFF6B35) : const Color(0xFF4CAF50);
    final Color secondaryColor = isFood ? const Color(0xFFFFA726) : const Color(0xFF66BB6A);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [primaryColor, secondaryColor]),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Resep ${widget.category[0].toUpperCase()}${widget.category.substring(1)}",
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
      body: Column(
        children: [
          _buildSearchAndFilter(primaryColor),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('recipes').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) return Center(child: Text("Error: ${snapshot.error}"));
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                var filteredDocs = snapshot.data!.docs.where((doc) {
                  var data = doc.data() as Map<String, dynamic>;
                  bool matchesCategory = (data['category'] ?? '').toString().toLowerCase() == categoryLower;
                  bool matchesSearch = (data['name'] ?? '').toString().toLowerCase().contains(searchQuery);
                  bool matchesDifficulty = difficultyFilter == "Semua" || 
                                           (data['difficulty'] ?? '').toString() == difficultyFilter;
                  return matchesCategory && matchesSearch && matchesDifficulty;
                }).toList();

                if (filteredDocs.isEmpty) {
                  return const Center(child: Text("Tidak ada resep ditemukan"));
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filteredDocs.length,
                  itemBuilder: (context, index) {
                    var doc = filteredDocs[index];
                    var data = doc.data() as Map<String, dynamic>;
                    bool isExpanded = expandedDocId == doc.id;
                    return Column(
                      children: [
                        _buildRecipeCard(doc.id, data, primaryColor, secondaryColor, isExpanded),
                        if (isExpanded) _buildRecipeDetail(doc.id, data, primaryColor),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilter(Color primaryColor) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => searchQuery = value.toLowerCase()),
            decoration: InputDecoration(
              hintText: "Cari resep ${widget.category}...",
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 16),
          const Text("Filter Tingkat Kesulitan:", style: TextStyle(color: Colors.grey, fontSize: 13)),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _difficulties.map((level) {
                bool isSelected = difficultyFilter == level;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(level),
                    selected: isSelected,
                    onSelected: (selected) => setState(() => difficultyFilter = level),
                    selectedColor: primaryColor,
                    labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black, fontSize: 12),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecipeCard(String docId, Map<String, dynamic> data, Color startCol, Color endCol, bool isExpanded) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: InkWell(
        onTap: () => setState(() => expandedDocId = expandedDocId == docId ? null : docId),
        child: Row(
          children: [
            Container(
              width: 100, height: 110,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [startCol, endCol]),
                borderRadius: const BorderRadius.horizontal(left: Radius.circular(12)),
              ),
              child: Icon(widget.category.toLowerCase() == 'makanan' ? Icons.fastfood : Icons.local_drink, color: Colors.white, size: 40),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(data['name'] ?? 'Tanpa Nama', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 4),
                    Text(data['description'] ?? "", maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    const SizedBox(height: 8),
                    _buildDifficultyChip(data['difficulty']),
                  ],
                ),
              ),
            ),
            Icon(isExpanded ? Icons.expand_less : Icons.expand_more, color: Colors.grey),
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }

  // BAGIAN DETAIL DENGAN ANIMASI MEWAH
  Widget _buildRecipeDetail(String docId, Map<String, dynamic> recipe, Color primaryColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12, left: 4, right: 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white, 
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSectionTitle(Icons.local_dining, "Bahan-Bahan", primaryColor),
              
              // TOMBOL FAVORIT ANIMASI
              StreamBuilder<DocumentSnapshot>(
                stream: FirebaseFirestore.instance.collection('favorites').doc(docId).snapshots(),
                builder: (context, snapshot) {
                  bool isFavorited = snapshot.hasData && snapshot.data!.exists;
                  
                  return GestureDetector(
                    onTap: () => _toggleFavorite(recipe, docId),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: isFavorited ? Colors.red : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isFavorited ? Colors.red : Colors.grey.shade300,
                          width: 1.5,
                        ),
                        boxShadow: isFavorited ? [
                          BoxShadow(color: Colors.red.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))
                        ] : [],
                      ),
                      child: Row(
                        children: [
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
                            child: Icon(
                              isFavorited ? Icons.favorite : Icons.favorite_border,
                              key: ValueKey<bool>(isFavorited),
                              size: 18,
                              color: isFavorited ? Colors.white : Colors.grey,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            isFavorited ? "Favorit" : "Simpan",
                            style: TextStyle(
                              fontSize: 12, 
                              fontWeight: FontWeight.bold,
                              color: isFavorited ? Colors.white : Colors.grey.shade700
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildIngredientsList(recipe['ingredients']),
          const SizedBox(height: 20),
          _buildSectionTitle(Icons.restaurant, "Cara Membuat", Colors.green),
          _buildStepsList(recipe['steps']),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(IconData icon, String title, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildIngredientsList(dynamic ingredients) {
    if (ingredients == null || ingredients is! List) return const Text("Bahan tidak tersedia");
    return Column(
      children: ingredients.map((item) => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.check_circle, color: Colors.orange, size: 16),
        title: Text(item.toString(), style: const TextStyle(fontSize: 14)),
      )).toList(),
    );
  }

  Widget _buildStepsList(dynamic steps) {
    if (steps == null || steps is! List) return const Text("Langkah tidak tersedia");
    return Column(
      children: List.generate(steps.length, (index) => Padding(
        padding: const EdgeInsets.only(bottom: 8.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(radius: 10, backgroundColor: Colors.green, child: Text("${index + 1}", style: const TextStyle(color: Colors.white, fontSize: 10))),
            const SizedBox(width: 12),
            Expanded(child: Text(steps[index].toString())),
          ],
        ),
      )).toList(),
    );
  }

  Widget _buildDifficultyChip(String? difficulty) {
    String diff = difficulty ?? 'Mudah';
    return Chip(
      label: Text(diff, style: const TextStyle(fontSize: 10)),
      backgroundColor: diff == 'Sulit' ? Colors.red.shade100 : (diff == 'Sedang' ? Colors.orange.shade100 : Colors.green.shade100),
      visualDensity: VisualDensity.compact,
    );
  }
}