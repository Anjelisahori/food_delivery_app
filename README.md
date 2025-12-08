# 🍔 Food Delivery App (App de Entrega de Comida)

Una aplicación móvil (Android, iOS) y de escritorio (Windows, Linux, macOS) construida con Flutter, diseñada para simular la navegación, búsqueda y pedido de comida, incluyendo la gestión de un carrito, favoritos y la capacidad de crear platos personalizados mediante operaciones CRUD locales.

## ✨ Características Principales

Esta aplicación ofrece una experiencia completa, integrando datos dinámicos de una API externa con funcionalidades persistentes almacenadas localmente.

| Módulo | Funcionalidad | Detalles Técnicos |
| :--- | :--- | :--- |
| **Inicio y Categorías** | Explora menús y platos populares. | Obtención de categorías y comidas por categoría usando `ApiService` (TheMealDB). |
| **Búsqueda** | Búsqueda de platos en tiempo real. | Búsqueda en la API e inclusión de platos personalizados creados localmente. |
| **Detalle de Producto** | Información ampliada y selección de cantidad. | Visualización de detalles, manejo de cantidad y cálculo de precio total antes de añadir al carrito. |
| **Carrito de Compras** | Gestión de pedidos activos. | Funcionalidad CRUD completa en la base de datos local (`sqflite`) para añadir, incrementar/decrementar, eliminar y vaciar el carrito. |
| **Platillos Personalizados** | Crea, edita y elimina tus propios platos. | Implementa un **CRUD completo** (Create, Read, Update, Delete) en la base de datos local (`custom_foods` table). |
| **Favoritos** | Almacenamiento local de platos preferidos. | Almacenamiento persistente de favoritos en la base de datos local. |
| **Manejo de Estado** | Uso de la arquitectura `Provider`. | Gestión centralizada de datos (comidas, carrito, favoritos, custom foods) usando `ChangeNotifierProvider`. |

## 🚀 Tecnologías y Dependencias

El proyecto está desarrollado con **Flutter** y **Dart**, e implementa las siguientes librerías clave:

| Librería | Propósito |
| :--- | :--- |
| **`provider`** | Gestión del estado de la aplicación. |
| **`http`** | Realizar peticiones HTTP a la API TheMealDB. |
| **`sqflite`** y **`path`** | Base de datos local SQLite para almacenamiento persistente de Carrito, Favoritos y Platos Personalizados. |
| **`sqflite_common_ffi`** | Habilitar el uso de `sqflite` en plataformas de escritorio (Windows, Linux, macOS). |
| **`cached_network_image`** | Manejo eficiente de la caché y visualización de imágenes de red. |
| **`intl`** | Formateo de precios y números para la moneda local (Rp). |
| **`uuid`** | Generación de IDs únicos para los platos personalizados. |

## 📂 Estructura del Proyecto

Los archivos principales de la lógica y la UI son:
```
lib/
├── models/
│   ├── category.dart              # Definición del modelo Category.
│   └── food_item.dart              # Definición del modelo FoodItem.
├── providers/
│   └── food_provider.dart          # Centraliza la lógica de negocio, API y DB (Manejo de estado).
├── screens/
│   ├── add_edit_food_screen.dart   # Formulario para el CRUD de platos.
│   ├── cart_screen.dart            # Interfaz del carrito y checkout.
│   ├── custom_food_screen.dart     # Listado y gestión de platos personalizados.
│   ├── detail_screen.dart          # Vista de detalles del plato.
│   ├── home_screen.dart            # Pantalla principal con categorías y populares.
│   └── search_screen.dart          # Pantalla de búsqueda.
├── services/
│   ├── api_service.dart            # Conexión con la API externa (TheMealDB).
│   └── database_helper.dart        # Lógica de conexión y operaciones CRUD con SQLite.
└── widgets/
    └── ...                         # Componentes reutilizables (tarjetas, chips).
```

## ⚙️ Configuración y Ejecución

Sigue estos pasos para levantar el proyecto localmente.

### 1. Requisitos

* **Flutter SDK** (`>=3.0.0`)
* Un IDE (VS Code o Android Studio)

### 2. Clonar el Repositorio (Opcional)

Si aún no lo has hecho, clona el repositorio (si aplica).
```bash
git clone https://github.com/Anjelisahori/food_delivery_app.git
cd food_delivery_app
```

### 3. Instalar Dependencias

Ejecuta el siguiente comando para descargar todos los paquetes necesarios.
```bash
flutter pub get
```

### 4. Ejecutar la Aplicación

Debido a la integración de la base de datos local (sqflite), si ejecutas en una plataforma de escritorio (Windows, Linux, macOS), ya está configurado para inicializarse correctamente:

**Para Móvil (Android/iOS):**
```bash
flutter run
```

**Para Escritorio (Windows/Linux/macOS):**
```bash
flutter run -d windows 
# o -d macos, o -d linux
```

⚠️ **Nota:** Si encuentras errores de dependencias después de añadir o actualizar paquetes, recuerda ejecutar primero `flutter clean` y luego `flutter pub get`.

## 📱 Capturas de Pantalla

_(Opcional: Añade aquí capturas de pantalla de tu aplicación)_

## 🤝 Contribuciones

Las contribuciones son bienvenidas. Si deseas mejorar este proyecto:

1. Haz un fork del repositorio
2. Crea una rama para tu característica (`git checkout -b feature/nueva-caracteristica`)
3. Realiza tus cambios y haz commit (`git commit -m 'Añadir nueva característica'`)
4. Sube los cambios a tu rama (`git push origin feature/nueva-caracteristica`)
5. Abre un Pull Request


