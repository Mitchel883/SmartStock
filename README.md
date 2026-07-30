# 📦 SmartStock

Sistema Inteligente de Inventario desarrollado como proyecto académico utilizando Flutter, PHP y MySQL.

---

# Descripción

SmartStock permite administrar el inventario de una tienda mediante una aplicación móvil desarrollada en Flutter y un backend construido en PHP.

El sistema cuenta con control de usuarios por roles, gestión de productos, movimientos de inventario, códigos QR, carga de imágenes y una simulación sencilla de compras para clientes.

---

# Tecnologías utilizadas

## Frontend

- Flutter
- Dart
- Material Design

## Backend

- PHP
- API REST

## Base de datos

- MySQL

## Herramientas

- XAMPP
- VS Code
- Git
- GitHub

---

# Funcionalidades

## Autenticación

- Inicio de sesión
- Registro de usuarios
- Control por roles

Roles disponibles:

- Administrador
- Empleado
- Cliente

---

# Administrador

Puede:

- Gestionar usuarios
- Agregar productos
- Editar productos
- Eliminar productos
- Registrar entradas y salidas
- Consultar historial
- Ver dashboard
- Ver reportes
- Escanear QR
- Subir imágenes

---

# Empleado

Puede:

- Agregar productos
- Editar productos
- Registrar movimientos
- Escanear QR
- Consultar inventario

No puede:

- Eliminar productos
- Administrar usuarios

---

# Cliente

Puede:

- Ver catálogo
- Consultar productos
- Simular compras

No tiene acceso a:

- Dashboard
- Inventario
- Usuarios
- Reportes
- Eliminación o edición de productos

---

# Funcionalidades implementadas

- CRUD de productos
- Inventario
- Dashboard
- Historial de movimientos
- Reportes
- Carga de imágenes
- Generación de QR
- Escaneo de QR
- Catálogo para clientes
- Compra simulada
- Control de permisos

---

# Estructura del proyecto

```
lib/

├── models/
├── screens/
├── services/
├── theme/
├── widgets/

```

Backend

```
smartstock_api/

conexion.php

login.php

registro.php

insert_producto.php

actualizar_producto.php

buscar_producto.php

registrar_movimiento.php

dashboard_stats.php

uploads/

```

---

# Base de datos

Tablas principales

- usuarios
- productos
- movimientos

---

# Requisitos

- Flutter SDK
- PHP 8+
- MySQL
- XAMPP

---

# Configuración

1. Clonar repositorio

```bash
git clone https://github.com/Mitchel883/SmartStock.git
```

2. Instalar dependencias

```bash
flutter pub get
```

3. Ejecutar la API PHP dentro de XAMPP.

4. Configurar la IP del servidor en:

```
lib/services/api_service.dart
```

5. Ejecutar

```bash
flutter run
```

---

# Capturas

Agregar aquí capturas de:

- Login
- Dashboard
- Productos
- Inventario
- Reportes
- Catálogo
- Compra
- Escaneo QR

---

# Autor

**Edwin Saucedo**

Proyecto desarrollado para fines académicos.

2026
