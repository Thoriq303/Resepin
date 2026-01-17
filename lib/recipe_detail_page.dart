import 'package:flutter/material.dart';

class RecipeDetailPage extends StatelessWidget {
  final Map<String, dynamic> recipe; // Data resep yang dikirim dari halaman sebelumnya

  const RecipeDetailPage({super.key, required this.recipe});

  @override
  Widget build(BuildContext context) {
    final bool isFood = recipe['category'] == 'makanan';
    final Color primaryColor = isFood ? const Color(0xFFFF6B35) : const Color(0xFF4CAF50);
    final Color secondaryColor = isFood ? const Color(0xFFFFA726) : const Color(0xFF66BB6A);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: CustomScrollView(
        slivers: [
          // AppBar yang bisa menyusut dengan Gradasi
          SliverAppBar(
            expandedHeight: 250.0,
            floating: false,
            pinned: true,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.favorite_border, color: Colors.white),
                onPressed: () {
                  // Fungsi Toggle Favorite
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              title: Text(recipe['name'], 
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [primaryColor, secondaryColor],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Icon(
                  isFood ? Icons.fastfood : Icons.local_drink,
                  size: 100,
                  color: Colors.white.withOpacity(0.5),
                ),
              ),
            ),
          ),

          // Konten Utama
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Deskripsi & Info Chips
                  _buildHeaderCard(recipe),
                  const SizedBox(height: 20),

                  // 2. Nutrisi (Jika ada)
                  if (recipe['nutrition'] != null) ...[
                    _buildNutritionSection(recipe['nutrition'], primaryColor),
                    const SizedBox(height: 20),
                  ],

                  // 3. Bahan-Bahan
                  _buildSectionTitle(Icons.local_dining, "Bahan-Bahan", primaryColor),
                  _buildIngredientsList(recipe['ingredients']),
                  const SizedBox(height: 20),

                  // 4. Cara Membuat
                  _buildSectionTitle(Icons.restaurant, "Cara Membuat", Colors.green),
                  _buildStepsList(recipe['steps']),
                  const SizedBox(height: 80), // Space untuk FAB
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: primaryColor,
        onPressed: () {},
        child: const Icon(Icons.favorite_border),
      ),
    );
  }

  // --- WIDGET HELPER ---

  Widget _buildHeaderCard(Map<String, dynamic> recipe) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(recipe['description'] ?? "", 
              style: const TextStyle(fontSize: 14, color: Colors.black87)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(label: Text(recipe['difficulty']), backgroundColor: Colors.orange.shade100),
                Chip(avatar: const Icon(Icons.access_time, size: 16), label: Text(recipe['cookTime'])),
                Chip(avatar: const Icon(Icons.restaurant, size: 16), label: Text("${recipe['servings']} porsi")),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNutritionSection(Map<String, dynamic> nutrition, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _nutritionItem("Kalori", nutrition['calories'], color),
        _nutritionItem("Protein", nutrition['protein'], color),
        _nutritionItem("Karbo", nutrition['carbs'], color),
        _nutritionItem("Lemak", nutrition['fat'], color),
      ],
    );
  }

  Widget _nutritionItem(String label, String value, Color color) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: color)),
            Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(IconData icon, String title, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 8),
          Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildIngredientsList(List ingredients) {
    return Card(
      elevation: 0,
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: ingredients.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          return ListTile(
            leading: const CircleAvatar(radius: 4, backgroundColor: Colors.orange),
            title: Text(ingredients[index], style: const TextStyle(fontSize: 14)),
          );
        },
      ),
    );
  }

  Widget _buildStepsList(List steps) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: steps.length,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: Colors.green,
                child: Text("${index + 1}", style: const TextStyle(color: Colors.white, fontSize: 12)),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(steps[index], style: const TextStyle(height: 1.5))),
            ],
          ),
        );
      },
    );
  }
}