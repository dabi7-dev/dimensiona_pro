# ConstruCalc 🏗️
**Calculadora de materiales para construcción — Flutter (sin Firebase)**

---

## 📁 Estructura del proyecto

```
lib/
├── main.dart
├── theme/
│   └── app_theme.dart
├── models/
│   └── models.dart              ← UserModel, MaterialModel, BudgetModel, CalculationItem
├── providers/
│   ├── auth_provider.dart       ← Login/Registro en memoria
│   ├── app_data_provider.dart   ← Materiales + Presupuestos en memoria
│   └── settings_provider.dart  ← Tema, idioma, moneda (SharedPreferences)
├── screens/
│   ├── auth/
│   │   ├── login_screen.dart
│   │   └── register_screen.dart
│   ├── dashboard/
│   │   └── dashboard_screen.dart
│   ├── calculator/
│   │   └── calculator_screen.dart
│   ├── materials/
│   │   └── materials_screen.dart
│   ├── history/
│   │   └── history_screen.dart  ← Incluye exportación a PDF
│   ├── catalog/
│   │   └── catalog_screen.dart
│   ├── profile/
│   │   └── profile_screen.dart
│   └── settings/
│       └── settings_screen.dart
└── l10n/
    ├── app_es.arb
    └── app_en.arb
```

---

## 🚀 Pasos para ejecutar

### 1. Instalar dependencias
```bash
flutter pub get
```

### 2. Generar archivos de localización
```bash
flutter gen-l10n
```
> Después de este paso, descomenta en `main.dart`:
> ```dart
> // import 'package:flutter_gen/gen_l10n/app_localizations.dart';
> // AppLocalizations.delegate,
> ```

### 3. Ejecutar la app
```bash
flutter run
```

---

## 🔐 Usuario de demo (precargado)
| Campo | Valor |
|---|---|
| Correo | demo@construcalc.com |
| Contraseña | 123456 |

---

## 📦 Dependencias principales

| Paquete | Uso |
|---|---|
| `provider` | Manejo de estado |
| `pdf` | Generación de PDF |
| `printing` | Vista previa e impresión de PDF |
| `share_plus` | Compartir el PDF generado |
| `path_provider` | Ruta temporal para guardar PDF |
| `shared_preferences` | Persistir configuración (tema, idioma, moneda) |
| `google_fonts` | Tipografía Poppins |
| `uuid` | Generación de IDs únicos |
| `flutter_localizations` | Soporte de idiomas ES / EN |

---

## 📱 Pantallas incluidas

| Pantalla | Descripción |
|---|---|
| **Login** | Email + contraseña, usuario demo incluido |
| **Registro** | Nuevo usuario con rol profesional |
| **Dashboard** | Resumen, accesos rápidos, últimos cálculos |
| **Calculadora** | Concreto, Mampostería, Pintura, Piso, Acero |
| **Materiales** | Vista de materiales por categoría |
| **Historial** | Lista de presupuestos guardados + exportar PDF |
| **Catálogo** | CRUD de materiales y precios |
| **Perfil** | Editar nombre y rol, cerrar sesión |
| **Configuración** | Tema, idioma (ES/EN), moneda |

---

## ⚠️ Importante — datos en memoria

Los datos (usuarios, cálculos, materiales agregados) **se pierden al cerrar la app**.
Esto es intencional. Si en el futuro quieres persistencia, puedes integrar:
- **SQLite** con el paquete `sqflite`
- **Hive** para almacenamiento clave-valor
- **Firebase** (ya tienes la estructura lista para conectarlo)

---

## 🔗 Conectar Firebase (opcional, futuro)

Si decides conectarlo más adelante:
1. Crea el proyecto en [console.firebase.google.com](https://console.firebase.google.com)
2. Agrega `google-services.json` (Android) y `GoogleService-Info.plist` (iOS)
3. Agrega en `pubspec.yaml`:
   ```yaml
   firebase_core: ^2.27.0
   firebase_auth: ^4.17.0
   cloud_firestore: ^4.15.0
   ```
4. Reemplaza `AuthProvider` y `AppDataProvider` con las versiones Firebase
   (los modelos de datos son 100% compatibles, no necesitan cambios)
