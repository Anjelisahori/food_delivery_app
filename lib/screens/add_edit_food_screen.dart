import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/food_item.dart';
import '../providers/food_provider.dart';

class AddEditFoodScreen extends StatefulWidget {
  final FoodItem? foodToEdit;

  const AddEditFoodScreen({super.key, this.foodToEdit});

  @override
  State<AddEditFoodScreen> createState() => _AddEditFoodScreenState();
}

class _AddEditFoodScreenState extends State<AddEditFoodScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _strMeal;
  late String _strCategory;
  late String _strMealThumb;
  late double _price;
  late String _strInstructions;

  final TextEditingController _priceController = TextEditingController();

  // Definiciones de estilo de Input
  final InputDecoration _inputDecoration = InputDecoration(
    filled: true,
    fillColor: Colors.grey.shade50,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide.none,
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  );

  @override
  void initState() {
    super.initState();
    final food = widget.foodToEdit;
    _strMeal = food?.strMeal ?? '';
    _strCategory = food?.strCategory ?? 'Miscellaneous';
    _strMealThumb = food?.strMealThumb ?? 'https://www.themealdb.com/images/category/miscellaneous.png'; // Valor por defecto para evitar errores
    _price = food?.price ?? 50000.0;
    _strInstructions = food?.strInstructions ?? 'Hecho con ingredientes frescos y seleccionados.';
    
    _priceController.text = _formatPrice(_price);
  }
  
  String _formatPrice(double price) {
    // Formatea el precio para mostrarlo sin símbolos, asumiendo el formato base (ej: 50000)
    // Usamos .round() ya que los precios en este app son enteros.
    return NumberFormat.currency(locale: 'es_PE', symbol: '', decimalDigits: 0).format(price.round()).trim();
  }
  
  @override
  void dispose() {
    _priceController.dispose();
    super.dispose();
  }

  void _saveFood() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      // Crea el objeto FoodItem.
      final newFood = (widget.foodToEdit != null)
          ? widget.foodToEdit!.copyWith(
              strMeal: _strMeal,
              strCategory: _strCategory,
              strMealThumb: _strMealThumb,
              strInstructions: _strInstructions,
              price: _price,
              isCustom: true,
              // Mantener rating/reviews si no se editan
              rating: widget.foodToEdit!.rating,
              reviewCount: widget.foodToEdit!.reviewCount,
              preparationTime: widget.foodToEdit!.preparationTime,
            )
          : FoodItem(
              idMeal: '', // El ID se generará en el provider si es nuevo
              strMeal: _strMeal,
              strCategory: _strCategory,
              strInstructions: _strInstructions,
              strMealThumb: _strMealThumb,
              price: _price,
              isCustom: true,
              // Valores por defecto
              rating: 4.5,
              reviewCount: 1,
              preparationTime: 20,
            );

      final provider = Provider.of<FoodProvider>(context, listen: false);
      if (widget.foodToEdit != null) {
        provider.editCustomFood(newFood);
      } else {
        provider.addCustomFood(newFood);
      }

      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${widget.foodToEdit != null ? 'Platillo actualizado' : 'Platillo creado'} con éxito.'),
          backgroundColor: Colors.pink.shade600,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.foodToEdit != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Platillo' : 'Crear Nuevo Platillo', style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            tooltip: 'Guardar',
            onPressed: _saveFood,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text('Nombre del Platillo', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
              const SizedBox(height: 8),
              TextFormField(
                initialValue: _strMeal,
                decoration: _inputDecoration.copyWith(hintText: 'Ej: Hamburguesa de Pollo'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor, ingresa un nombre.';
                  }
                  return null;
                },
                onSaved: (value) => _strMeal = value!,
              ),
              const SizedBox(height: 16),

              const Text('Categoría', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
              const SizedBox(height: 8),
              TextFormField(
                initialValue: _strCategory,
                decoration: _inputDecoration.copyWith(hintText: 'Ej: Principal, Postre, Ensalada'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor, ingresa una categoría.';
                  }
                  return null;
                },
                onSaved: (value) => _strCategory = value ?? 'Miscellaneous',
              ),
              const SizedBox(height: 16),

              const Text('URL de la Imagen (Thumbnail)', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
              const SizedBox(height: 8),
              TextFormField(
                initialValue: _strMealThumb,
                decoration: _inputDecoration.copyWith(hintText: 'Ej: https://example.com/imagen.jpg'),
                validator: (value) {
                  if (value == null || value.isEmpty || !Uri.parse(value).isAbsolute) {
                    return 'Por favor, ingresa una URL de imagen válida.';
                  }
                  return null;
                },
                onSaved: (value) => _strMealThumb = value!,
              ),
              const SizedBox(height: 16),

              const Text('Precio (Rp)', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                decoration: _inputDecoration.copyWith(
                  hintText: 'Ej: 50000',
                  prefixText: 'Rp ',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor, ingresa un precio.';
                  }
                  // Validar que sea un número (ignorando símbolos de formato)
                  if (double.tryParse(value.replaceAll(RegExp(r'[^\d.]'), '')) == null) {
                    return 'Por favor, ingresa un número válido.';
                  }
                  return null;
                },
                onChanged: (value) {
                  // Actualizar el valor interno
                  final cleanValue = double.tryParse(value.replaceAll(RegExp(r'[^\d.]'), '')) ?? 0.0;
                  _price = cleanValue;
                },
                onSaved: (value) {
                  final cleanValue = value?.replaceAll(RegExp(r'[^\d.]'), '');
                  _price = double.tryParse(cleanValue ?? '0.0') ?? 0.0;
                },
              ),
              const SizedBox(height: 16),

              const Text('Instrucciones/Descripción', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
              const SizedBox(height: 8),
              TextFormField(
                initialValue: _strInstructions,
                decoration: _inputDecoration.copyWith(hintText: 'Breve descripción o receta'),
                maxLines: 4,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor, ingresa una descripción o instrucciones.';
                  }
                  return null;
                },
                onSaved: (value) => _strInstructions = value ?? 'Hecho con ingredientes frescos.',
              ),
              const SizedBox(height: 30),
              
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _saveFood,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pink.shade600,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: Icon(isEditing ? Icons.update : Icons.add),
                  label: Text(isEditing ? 'Actualizar Platillo' : 'Crear Platillo'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}