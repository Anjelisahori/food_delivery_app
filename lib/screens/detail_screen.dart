import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../models/food_item.dart';
import '../providers/food_provider.dart';

class DetailScreen extends StatefulWidget {
  final FoodItem food;

  const DetailScreen({super.key, required this.food});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  int quantity = 1;

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(locale: 'es_PE', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: Colors.pink.shade400,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                _buildHeader(context),
                Expanded(
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(32),
                        topRight: Radius.circular(32),
                      ),
                    ),
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildTitle(),
                            const SizedBox(height: 16),
                            _buildRatingInfo(),
                            const SizedBox(height: 24),
                            _buildQuantitySelector(),
                            const SizedBox(height: 24),
                            _buildIngredientsSection(),
                            const SizedBox(height: 100),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            _buildAddToCartButton(context, formatter),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      height: 300,
      child: Stack(
        children: [
          CachedNetworkImage(
            imageUrl: widget.food.strMealThumb,
            width: double.infinity,
            height: 300,
            fit: BoxFit.cover,
            placeholder: (context, url) => Container(
              color: Colors.grey.shade300,
              child: const Center(child: CircularProgressIndicator()),
            ),
            errorWidget: (context, url, error) => const Icon(Icons.error),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.3),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          Positioned(
            top: 16,
            left: 16,
            child: CircleAvatar(
              backgroundColor: Colors.white,
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.black87),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
          Positioned(
            top: 16,
            right: 16,
            child: Consumer<FoodProvider>(
              builder: (context, provider, child) {
                return CircleAvatar(
                  backgroundColor: Colors.white,
                  child: IconButton(
                    icon: Icon(
                      widget.food.isFavorite ? Icons.favorite : Icons.favorite_border,
                      // Corazón amarillo/ámbar en fondo blanco (según el arreglo anterior)
                      color: widget.food.isFavorite ? Colors.amber.shade700 : Colors.grey,
                    ),
                    onPressed: () {
                      provider.toggleFavorite(widget.food);
                      setState(() {});
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTitle() {
    final formatter = NumberFormat.currency(locale: 'es_PE', symbol: 'Rp ', decimalDigits: 0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.food.strMeal,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        if (widget.food.strCategory != null)
          Text(
            'de ${widget.food.strCategory}', // Traducido
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade600,
            ),
          ),
        const SizedBox(height: 16),
        Text(
          formatter.format(widget.food.price),
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.pink.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildRatingInfo() {
    return Row(
      children: [
        Icon(Icons.star, color: Colors.amber.shade600, size: 24),
        const SizedBox(width: 8),
        Text(
          '${widget.food.rating}',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(width: 24),
        Icon(Icons.access_time, color: Colors.grey.shade600, size: 24),
        const SizedBox(width: 8),
        Text(
          '${widget.food.preparationTime} min', // Traducido
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildQuantitySelector() {
    return Row(
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.pink.shade50,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              IconButton(
                icon: Icon(Icons.remove, color: Colors.pink.shade600),
                onPressed: () {
                  if (quantity > 1) {
                    setState(() {
                      quantity--;
                    });
                  }
                },
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  '$quantity',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                icon: Icon(Icons.add, color: Colors.pink.shade600),
                onPressed: () {
                  setState(() {
                    quantity++;
                  });
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildIngredientsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Instrucciones/Ingredientes:', // Traducido
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          widget.food.strInstructions ?? 'Comida deliciosa hecha con ingredientes frescos. ¡Perfecta para cualquier ocasión!', // Traducido
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey.shade700,
            height: 1.5,
          ),
        ),
        if (widget.food.strTags != null) ...[
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: widget.food.strTags!.split(',').map((tag) {
              return Chip(
                label: Text(tag.trim()),
                backgroundColor: Colors.pink.shade50,
                labelStyle: TextStyle(color: Colors.pink.shade700),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }

  Widget _buildAddToCartButton(BuildContext context, NumberFormat formatter) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade300,
              spreadRadius: 2,
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Precio Total', // Traducido
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                  Text(
                    formatter.format(widget.food.price * quantity),
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.pink.shade600,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ElevatedButton(
                // MODIFICADO: Añadido 'async' y 'await' para asegurar la actualización
                onPressed: () async {
                  // Esperamos a que la operación de añadir/actualizar el carrito y recargar los datos del provider finalice.
                  await Provider.of<FoodProvider>(context, listen: false)
                      .addToCart(widget.food, quantity);
                  
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Añadido $quantity ${widget.food.strMeal} al carrito'), // Traducido
                      duration: const Duration(seconds: 2),
                      backgroundColor: Colors.pink.shade600,
                      action: SnackBarAction(
                        label: 'VER', // Traducido
                        textColor: Colors.white,
                        onPressed: () {
                          // Navegamos de vuelta para ver la Home/Cart
                          Navigator.pop(context);
                        },
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pink.shade600,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Text(
                      'Añadir al carrito', // Traducido
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 8),
                    Icon(Icons.shopping_cart),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}