# Guía de Deployment - Wappy

Esta guía te ayudará a preparar y desplegar la aplicación Wappy en producción para Android, iOS y Web.

## 📋 Tabla de Contenidos

1. [Prerequisitos](#prerequisitos)
2. [Configuración de Firebase](#configuración-de-firebase)
3. [Deployment Android](#deployment-android)
4. [Deployment iOS](#deployment-ios)
5. [Deployment Web](#deployment-web)
6. [Scripts de Build](#scripts-de-build)
7. [Checklist Pre-Deploy](#checklist-pre-deploy)

---

## Prerequisitos

### Software Requerido

- **Flutter SDK** >= 3.0.0
- **Dart** >= 3.0.0
- **Android Studio** (para builds de Android)
- **Xcode** >= 14.0 (para builds de iOS, solo en macOS)
- **Firebase CLI** instalado globalmente: `npm install -g firebase-tools`
- **CocoaPods** (para iOS): `sudo gem install cocoapods`

### Verificar Instalación

```bash
flutter doctor -v
firebase --version
```

---

## Configuración de Firebase

### 1. Iniciar Sesión en Firebase

```bash
firebase login
```

### 2. Seleccionar Proyecto

```bash
cd firebase
firebase use --add
# Selecciona tu proyecto de Firebase
```

### 3. Desplegar Reglas de Seguridad

**IMPORTANTE**: Antes de cualquier deploy, actualiza las reglas de seguridad:

```bash
# Desplegar reglas de Firestore
firebase deploy --only firestore:rules

# Desplegar reglas de Storage
firebase deploy --only storage:rules

# Desplegar índices de Firestore
firebase deploy --only firestore:indexes
```

### 4. Desplegar Cloud Functions

```bash
cd firebase/functions
npm install
cd ..
firebase deploy --only functions
```

---

## Deployment Android

### 1. Generar Keystore (Primera vez solamente)

Si aún no tienes un keystore, genera uno:

```bash
keytool -genkey -v -keystore ~/wappy-upload-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

**Guarda las contraseñas de forma segura!**

### 2. Configurar key.properties

Copia el archivo de ejemplo:

```bash
cp android/key.properties.example android/key.properties
```

Edita `android/key.properties` con tus valores:

```properties
storeFile=/ruta/completa/a/wappy-upload-keystore.jks
storePassword=tu-password-del-store
keyAlias=upload
keyPassword=tu-password-de-la-key
```

### 3. Verificar google-services.json

Asegúrate de que `android/app/google-services.json` está presente y es el archivo correcto para producción.

### 4. Build Release

#### App Bundle (Recomendado para Google Play)

```bash
flutter build appbundle --release
```

El archivo estará en: `build/app/outputs/bundle/release/app-release.aab`

#### APK

```bash
flutter build apk --release --split-per-abi
```

Los archivos estarán en: `build/app/outputs/flutter-apk/`

### 5. Subir a Google Play Console

1. Ve a [Google Play Console](https://play.google.com/console)
2. Selecciona tu app
3. Ve a "Producción" > "Crear nuevo release"
4. Sube el archivo `.aab`
5. Completa la información del release
6. Revisa y lanza

---

## Deployment iOS

### 1. Prerequisitos iOS

- **Apple Developer Account** (cuenta de pago, $99/año)
- **Xcode** instalado y actualizado
- **Certificados y Provisioning Profiles** configurados

### 2. Instalar Dependencias de CocoaPods

```bash
cd ios
pod install
pod update
cd ..
```

### 3. Verificar GoogleService-Info.plist

Asegúrate de que `ios/Runner/GoogleService-Info.plist` está presente y es el archivo correcto para producción.

### 4. Configurar Signing en Xcode

1. Abre el workspace en Xcode:
   ```bash
   open ios/Runner.xcworkspace
   ```

2. En el navegador de proyectos, selecciona "Runner"
3. Ve a la pestaña "Signing & Capabilities"
4. Selecciona tu Team
5. Asegúrate de que "Automatically manage signing" está activado
6. Configura también el target "ImageNotification"

### 5. Build Release

```bash
flutter build ios --release
```

### 6. Archive y Upload desde Xcode

1. En Xcode, selecciona el esquema "Runner"
2. Product > Archive
3. Una vez completado, haz clic en "Distribute App"
4. Selecciona "App Store Connect"
5. Sigue los pasos del asistente

### 7. Publicar en App Store Connect

1. Ve a [App Store Connect](https://appstoreconnect.apple.com)
2. Selecciona tu app
3. Crea una nueva versión
4. Completa toda la información requerida
5. Envía para revisión

---

## Deployment Web

### 1. Build Web Production

```bash
flutter build web --release --web-renderer html
```

El build estará en: `build/web/`

### 2. Deploy a Firebase Hosting

```bash
firebase deploy --only hosting
```

### 3. Otras Opciones de Hosting

#### Netlify

```bash
cd build/web
# Arrastra la carpeta a netlify.com/drop
```

#### Vercel

```bash
npm i -g vercel
cd build/web
vercel --prod
```

#### AWS S3 + CloudFront

```bash
aws s3 sync build/web/ s3://tu-bucket-name/ --delete
aws cloudfront create-invalidation --distribution-id TU_DIST_ID --paths "/*"
```

---

## Scripts de Build

Puedes usar los scripts en la carpeta `scripts/` para automatizar el proceso:

### Android

```bash
./scripts/build-android.sh
```

### iOS

```bash
./scripts/build-ios.sh
```

### Web

```bash
./scripts/build-web.sh
```

### Deploy Completo

```bash
./scripts/deploy-all.sh
```

---

## Checklist Pre-Deploy

### General

- [ ] Actualizar versión en `pubspec.yaml`
- [ ] Ejecutar `flutter pub get`
- [ ] Ejecutar `flutter clean`
- [ ] Ejecutar tests: `flutter test`
- [ ] Verificar que no hay errores: `flutter analyze`

### Firebase

- [ ] Reglas de Firestore desplegadas
- [ ] Reglas de Storage desplegadas
- [ ] Índices de Firestore desplegados
- [ ] Cloud Functions desplegadas y funcionando
- [ ] Variables de entorno configuradas en Firebase Functions

### Android

- [ ] google-services.json actualizado
- [ ] key.properties configurado
- [ ] Versión incrementada en pubspec.yaml
- [ ] Icono de la app actualizado
- [ ] Probar build release en un dispositivo real
- [ ] Verificar permisos en AndroidManifest.xml

### iOS

- [ ] GoogleService-Info.plist actualizado
- [ ] Certificados válidos y no expirados
- [ ] Provisioning profiles configurados
- [ ] Versión incrementada en pubspec.yaml
- [ ] Icono de la app actualizado
- [ ] Push notifications configuradas
- [ ] Probar build release en un dispositivo real

### Web

- [ ] Firebase Hosting configurado
- [ ] Meta tags para SEO actualizados en index.html
- [ ] Favicon configurado
- [ ] Probar en diferentes navegadores
- [ ] Verificar responsive design

### Seguridad

- [ ] No hay API keys hardcodeadas en el código
- [ ] .gitignore configurado correctamente
- [ ] key.properties NO está en el repositorio
- [ ] Secretos en Firebase Functions configurados correctamente
- [ ] Reglas de seguridad revisadas

### Testing

- [ ] Probar flujo de autenticación
- [ ] Probar proceso de reservas completo
- [ ] Probar pagos (en modo test primero)
- [ ] Probar chat y notificaciones
- [ ] Probar en dispositivos Android y iOS reales
- [ ] Probar en diferentes resoluciones de pantalla

---

## Notas Importantes

### Versioning

El proyecto usa semantic versioning (MAJOR.MINOR.PATCH+BUILD):

```yaml
# En pubspec.yaml
version: 1.0.0+1
```

- **MAJOR**: Cambios incompatibles
- **MINOR**: Nuevas funcionalidades compatibles
- **PATCH**: Bug fixes
- **BUILD**: Número de build (incrementa cada vez)

### Actualizaciones de Dependencias

Antes de cada deploy mayor:

```bash
flutter pub outdated
flutter pub upgrade
```

### Monitoreo Post-Deploy

Después del deploy, monitorea:

1. **Firebase Crashlytics** - Para crashes
2. **Firebase Analytics** - Para uso de la app
3. **Firebase Performance** - Para problemas de rendimiento
4. **Cloud Functions Logs** - Para errores del backend

```bash
# Ver logs de Cloud Functions
firebase functions:log
```

### Rollback

Si necesitas hacer rollback:

**Android**: Promociona una versión anterior en Google Play Console

**iOS**: Remueve la versión actual de la venta en App Store Connect

**Web**:
```bash
firebase hosting:channel:deploy previous
```

---

## Contacto y Soporte

Para problemas durante el deployment:

- Revisa la documentación de Firebase: https://firebase.google.com/docs
- Revisa la documentación de Flutter: https://flutter.dev/docs
- Consulta los logs de Firebase: `firebase functions:log`

---

**Última actualización**: 2025-11-07

**Versión de este documento**: 1.0.0
