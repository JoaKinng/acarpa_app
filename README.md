# Acarpa App

Aplicación móvil desarrollada en Flutter para la venta de productos de camping, overlanding y vida outdoor.

El proyecto permite registrar usuarios, iniciar sesión, recuperar contraseña, visualizar productos, buscar por nombre o descripción, filtrar por categoría, revisar detalle de productos, agregar productos al carrito y realizar compras con validación de stock usando Firebase.

## Marca

Nombre de la app: Acarpa

Paleta oficial utilizada:

- Primario / CTA: #8B1537
- Fondo base: #FAF5F0
- Texto principal: #2D1B12
- Crema: #F5E1C9
- Café medio: #5B3924
- Blanco: #FFFFFF
- Bordes / separadores: #F1E0D4
- Éxito: #2E7D32
- Error: #B00020

## Tecnologías utilizadas

- Flutter
- Dart
- Firebase Authentication
- Cloud Firestore
- Firebase Functions
- Provider
- Firebase CLI
- FlutterFire CLI

## Funcionalidades principales

### Autenticación

- Registro de usuario con correo y contraseña.
- Inicio de sesión con Firebase Authentication.
- Recuperación de contraseña mediante correo.
- Cierre de sesión.

### Productos

- Lectura de productos desde Firestore.
- Listado de productos.
- Búsqueda por nombre o descripción.
- Filtro por categoría.
- Detalle de producto.
- Visualización de precio, descripción, categoría, imagen y stock.

### Carrito

- Agregar productos desde Home.
- Agregar productos desde Detalle.
- Ver contador del carrito.
- Aumentar cantidad.
- Disminuir cantidad.
- Eliminar productos.
- Vaciar carrito.
- Calcular total.

### Compra

- Validación de stock contra Firestore.
- Registro de compra en colección purchases.
- Rebaja automática de stock en colección products.
- Mensaje de confirmación de compra.
- Simulación de correo de confirmación.

## Estructura principal del proyecto

lib/
- app_routes.dart
- firebase_options.dart
- main.dart
- models/
  - cart_item_model.dart
  - product_model.dart
- pages/
  - cart_page.dart
  - forgot_password_page.dart
  - home_page.dart
  - login_page.dart
  - product_detail_page.dart
  - register_page.dart
- providers/
  - cart_provider.dart
- services/
  - auth_service.dart
  - product_service.dart
  - purchase_service.dart
- theme/
  - app_colors.dart
- widgets/
  - custom_button.dart
  - custom_text_field.dart
  - product_card.dart

## Colecciones de Firestore

### Colección products

Campos utilizados:

- name: string
- description: string
- category: string
- price: number
- stock: number
- imageUrl: string

### Colección purchases

Campos utilizados:

- userId: string
- userEmail: string
- total: number
- status: string
- createdAt: timestamp
- message: string
- items: array

## Firebase Functions

Se implementaron endpoints HTTP para administrar productos y compras desde servicios externos.

El despliegue en la nube requiere actualizar Firebase al plan Blaze. Para evitar costos, las funciones fueron probadas localmente mediante Firebase Emulator.

### Endpoints locales

Con el emulador activo:

firebase emulators:start --only functions

URLs locales:

- http://127.0.0.1:5001/acarpa-app/us-central1/productsApi
- http://127.0.0.1:5001/acarpa-app/us-central1/purchaseApi

### Products API

Listar productos:

GET /productsApi

Crear producto:

POST /productsApi

Body ejemplo:

{
  "name": "Linterna frontal recargable",
  "description": "Linterna frontal práctica para caminatas nocturnas, campamento y emergencias.",
  "category": "Iluminación",
  "price": 15990,
  "stock": 15,
  "imageUrl": "https://images.unsplash.com/photo-1500530855697-b586d89ba3ee"
}

Editar producto:

PUT /productsApi?id=ID_DEL_PRODUCTO

Eliminar producto:

DELETE /productsApi?id=ID_DEL_PRODUCTO

### Purchase API

Crear compra:

POST /purchaseApi

Body ejemplo:

{
  "userEmail": "testacarpa001@gmail.com",
  "items": [
    {
      "productId": "sMZjcRQw07i2YWOyAUGP",
      "quantity": 1
    },
    {
      "productId": "nuao5YZZdGgIFyItCUud",
      "quantity": 1
    }
  ]
}

La API valida stock, rebaja unidades y registra la compra en Firestore.

## Pruebas realizadas

- Registro de usuario en Firebase Authentication.
- Login con usuario registrado.
- Recuperación de contraseña.
- Lectura de productos desde Firestore.
- Búsqueda y filtros.
- Agregado al carrito desde Home y Detalle.
- Modificación de cantidades en carrito.
- Compra desde la app con rebaja de stock.
- Registro de compra en Firestore.
- CRUD de productos mediante endpoint local.
- Compra mediante endpoint local.

## Usuario de prueba

- Correo: testacarpa001@gmail.com
- Contraseña: 123456

## Ejecución del proyecto

Instalar dependencias:

flutter pub get

Ejecutar app:

flutter run

Ejecutar emulador de Functions:

firebase emulators:start --only functions

## Observación sobre Firebase Functions

El backend con Firebase Functions fue implementado y probado localmente. El despliegue público requiere que el proyecto Firebase esté en plan Blaze, por lo que para esta entrega se utilizaron endpoints locales mediante Firebase Emulator.