# Wappy - Plataforma de Servicios de Belleza

[![Flutter](https://img.shields.io/badge/Flutter-3.0+-02569B?logo=flutter)](https://flutter.dev)
[![Firebase](https://img.shields.io/badge/Firebase-enabled-FFCA28?logo=firebase)](https://firebase.google.com)
[![License](https://img.shields.io/badge/License-Proprietary-red.svg)]()

**Wappy** es una aplicación multiplataforma (Android, iOS, Web) que conecta usuarios con servicios de belleza y salones, permitiendo reservas, pagos, chat en tiempo real y mucho más.

## 🚀 Características Principales

### Para Clientes
- 🔍 Búsqueda y descubrimiento de salones
- 📅 Sistema de reservas con selección de horarios
- 💳 Múltiples métodos de pago (Stripe, Razorpay, Braintree)
- 💬 Chat en tiempo real con salones
- ⭐ Sistema de reseñas y calificaciones
- ❤️ Favoritos y historial de reservas
- 🔔 Notificaciones push

### Para Salones (Hosts)
- 🏪 Gestión de perfil del salón
- 📋 Catálogo de servicios
- 👥 Gestión de equipo
- 📊 Panel de reservas
- 💬 Comunicación con clientes
- 📈 Analytics y métricas

### Características Técnicas
- 🔐 Autenticación múltiple (Email, Google, Apple, GitHub, Anónimo)
- 🌐 Soporte multiidioma (Español, Inglés)
- 🎨 Tema claro/oscuro
- 🤖 Integración con IA (OpenAI, Gemini, Claude)
- 📱 Diseño responsivo y adaptativo
- ⚡ Rendimiento optimizado

## 📋 Prerequisitos

- **Flutter SDK** >= 3.0.0
- **Dart** >= 3.0.0
- **Firebase CLI** para deployment
- **Android Studio** (para Android)
- **Xcode** >= 14.0 (para iOS, solo macOS)
- **Node.js** >= 20 (para Cloud Functions)

## 🛠️ Instalación

### 1. Clonar el repositorio

```bash
git clone https://github.com/softvibeslab/wappy.git
cd wappy
```

### 2. Instalar dependencias

```bash
flutter pub get
```

### 3. Configurar Firebase

#### Android
- Coloca `google-services.json` en `android/app/`

#### iOS
- Coloca `GoogleService-Info.plist` en `ios/Runner/`

#### Web
- La configuración web está en `web/index.html`

### 4. Instalar dependencias de Cloud Functions

```bash
cd firebase/functions
npm install
cd ../..
```

### 5. Ejecutar la aplicación

```bash
# Debug
flutter run

# Web
flutter run -d chrome

# Dispositivo específico
flutter devices
flutter run -d <device-id>
```

## 📱 Build para Producción

El proyecto incluye scripts automatizados para facilitar el proceso de build y deployment.

### Android

```bash
# App Bundle (recomendado para Google Play)
./scripts/build-android.sh appbundle

# APK
./scripts/build-android.sh apk
```

**Nota**: Necesitas configurar `android/key.properties` para builds de producción. Usa `android/key.properties.example` como template.

### iOS (Solo macOS)

```bash
./scripts/build-ios.sh
```

**Nota**: Requiere certificados de Apple Developer configurados en Xcode.

### Web

```bash
./scripts/build-web.sh
```

### Deploy Completo

```bash
./scripts/deploy-all.sh
```

Este script interactivo te guiará por todo el proceso de deployment.

## 🔥 Firebase Deployment

### Desplegar todo

```bash
./scripts/deploy-firebase.sh all
```

### Desplegar componentes específicos

```bash
# Solo reglas de seguridad
./scripts/deploy-firebase.sh rules

# Solo Cloud Functions
./scripts/deploy-firebase.sh functions

# Solo Hosting
./scripts/deploy-firebase.sh hosting
```

## 📁 Estructura del Proyecto

```
wappy/
├── lib/                        # Código fuente de la app
│   ├── auth/                   # Autenticación
│   ├── backend/                # Integración con Firebase
│   │   ├── firebase/           # Configuración de Firebase
│   │   ├── schema/             # Modelos de datos
│   │   └── cloud_functions/    # Llamadas a Functions
│   ├── components/             # Componentes reutilizables
│   ├── flutter_flow/           # Utilidades de FlutterFlow
│   ├── main_pages/             # Páginas principales
│   ├── host_side/              # UI para hosts/salones
│   ├── bookingsteps/           # Flujo de reservas
│   └── main.dart               # Punto de entrada
├── android/                    # Proyecto Android
├── ios/                        # Proyecto iOS
├── web/                        # Proyecto Web
├── firebase/                   # Configuración de Firebase
│   ├── functions/              # Cloud Functions
│   ├── firestore.rules         # Reglas de Firestore
│   ├── storage.rules           # Reglas de Storage
│   └── firestore.indexes.json # Índices de Firestore
├── scripts/                    # Scripts de automatización
│   ├── build-android.sh
│   ├── build-ios.sh
│   ├── build-web.sh
│   ├── deploy-firebase.sh
│   └── deploy-all.sh
├── assets/                     # Recursos estáticos
├── DEPLOYMENT.md               # Guía de deployment
├── ANALISIS_PROYECTO.md        # Análisis técnico
└── pubspec.yaml                # Dependencias

```

## 🔐 Seguridad

El proyecto implementa múltiples capas de seguridad:

- ✅ Reglas de Firestore basadas en autenticación y roles
- ✅ Reglas de Storage con validación de usuarios
- ✅ Validación de datos en Cloud Functions
- ✅ Protección de archivos sensibles (.gitignore)
- ✅ Signing apropiado para producción

Para más detalles, consulta `firebase/firestore.rules` y `firebase/storage.rules`.

## 📚 Documentación

- **[DEPLOYMENT.md](DEPLOYMENT.md)** - Guía completa de deployment
- **[ANALISIS_PROYECTO.md](ANALISIS_PROYECTO.md)** - Análisis técnico del proyecto

## 🧪 Testing

```bash
# Ejecutar todos los tests
flutter test

# Análisis de código
flutter analyze

# Formatear código
flutter format .
```

## 🛠️ Tecnologías

### Frontend
- Flutter 3.0+
- Provider (State Management)
- Go Router (Navegación)
- Cached Network Image
- Lottie & Rive (Animaciones)

### Backend
- Firebase Firestore (Base de datos)
- Firebase Authentication
- Firebase Cloud Functions (Node.js)
- Firebase Storage
- Firebase Cloud Messaging (Push)
- Firebase Crashlytics
- Firebase Performance

### Integraciones
- Stripe, Razorpay, Braintree (Pagos)
- OneSignal (Notificaciones)
- LangChain (IA)
- OpenAI, Google Gemini, Anthropic Claude

## 🚀 Roadmap

- [ ] Implementar CI/CD con GitHub Actions
- [ ] Agregar más tests unitarios y de integración
- [ ] Implementar Firebase App Check
- [ ] Sistema de fidelización para usuarios
- [ ] Programa de afiliados para salones
- [ ] Dashboard analytics avanzado

## 🐛 Problemas Conocidos

Ninguno actualmente. Reporta issues en el repositorio.

## 📄 Licencia

Copyright © 2025 SoftVibesLab. Todos los derechos reservados.

Este proyecto es software propietario. No está permitida la reproducción, distribución o modificación sin autorización explícita.

## 👥 Equipo

Desarrollado con ❤️ por **SoftVibesLab**

---

**Versión**: 1.0.0+1
**Última actualización**: 2025-11-07
