import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../providers/food_provider.dart';
import '../models/food_item.dart';
import 'add_edit_food_screen.dart';

class CustomFoodScreen extends StatefulWidget {
  const CustomFoodScreen({super.key});

  @override
  State<CustomFoodScreen> createState() => _CustomFoodScreenState();
}

class _CustomFoodScreenState extends State<CustomFoodScreen> {
  @override
  void initState() {
    super.initState();
    // Asegura que los platillos personalizados se carguen al entrar a la pantalla
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<FoodProvider>(context, listen: false).loadCustomFoods();
    });
  }

  void _navigateToAddEdit({FoodItem? food}) {
    // MODIFICADO: Añadida la recarga de la lista al volver
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditFoodScreen(foodToEdit: food),
      ),
    ).then((_) {
      // Recargar la lista al volver de la pantalla de adición/edición
      Provider.of<FoodProvider>(context, listen: false).loadCustomFoods();
    });
  }

  void _confirmDelete(BuildContext context, FoodItem food) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar Platillo'),
        content: Text('¿Estás seguro de que quieres eliminar "${food.strMeal}"?'),
        actions: <Widget>[
          TextButton(
            child: const Text('Cancelar'),
            onPressed: () {
              Navigator.of(ctx).pop();
            },
          ),
          TextButton(
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
            onPressed: () {
              Provider.of<FoodProvider>(context, listen: false)
                  .removeCustomFood(food.idMeal);
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${food.strMeal} eliminado.'),
                  backgroundColor: Colors.red.shade600,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Platillos', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_box_outlined),
            tooltip: 'Crear Platillo',
            onPressed: () => _navigateToAddEdit(),
          ),
        ],
      ),
      body: Consumer<FoodProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.customFoods.isEmpty) {
            // Diseño de estado vacío
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.restaurant_menu_outlined,
                      size: 100,
                      color: Colors.grey.shade300,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No has creado ningún platillo',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Usa el botón "+" para crear tu primer platillo o edita tus favoritos.',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade400,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _navigateToAddEdit(),
                        icon: const Icon(Icons.add),
                        label: const Text('Crear Nuevo Platillo'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.pink.shade600,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          // Diseño para mostrar la lista de platillos creados con opciones de Editar y Eliminar
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: provider.customFoods.length,
            itemBuilder: (context, index) {
              final food = provider.customFoods[index];
              return _buildCustomFoodItem(context, food);
            },
          );
        },
      ),
    );
  }
  
  Widget _buildCustomFoodItem(BuildContext context, FoodItem food) {
    final formatter = NumberFormat.currency(locale: 'es_PE', symbol: 'Rp ', decimalDigits: 0);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          children: [
            // Imagen del Platillo
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CachedNetworkImage(
                imageUrl: food.strMealThumb,
                width: 70,
                height: 70,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: Colors.grey.shade300,
                  child: const Center(child: CircularProgressIndicator()),
                ),
                errorWidget: (context, url, error) => const Icon(Icons.restaurant, size: 40, color: Colors.grey),
              ),
            ),
            const SizedBox(width: 12),
            
            // Información del Platillo
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    food.strMeal,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    food.strCategory ?? 'Categoría Desconocida',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatter.format(food.price),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.pink.shade600,
                    ),
                  ),
                ],
              ),
            ),
            
            // Botón Editar
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blue),
              onPressed: () => _navigateToAddEdit(food: food),
            ),
            
            // Botón Eliminar
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _confirmDelete(context, food),
            ),
          ],
        ),
      ),
    );
  }
}