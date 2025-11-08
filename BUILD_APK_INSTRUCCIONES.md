# Instrucciones para Generar APK con Keystore de Debug

## ✅ Keystore de Debug Generado

He generado un keystore de debug para ti con las siguientes características:

### Información del Keystore

- **Archivo**: `android/wappy-debug.jks`
- **Alias**: `wappy-debug`
- **Store Password**: `debug123`
- **Key Password**: `debug123`
- **Validez**: 10,000 días (~27 años)
- **Algoritmo**: RSA 2048 bits

### Archivo de Configuración

El archivo `android/key.properties` ya está configurado con las credenciales del keystore.

```properties
storeFile=wappy-debug.jks
storePassword=debug123
keyAlias=wappy-debug
keyPassword=debug123
```

---

## 🚀 Cómo Generar el APK

### Opción 1: Script Rápido (Recomendado)

En tu máquina local donde tienes Flutter instalado, ejecuta:

```bash
./scripts/quick-build-apk.sh
```

Este script hará:
1. Limpiar builds anteriores
2. Obtener dependencias
3. Generar APKs optimizados (split por ABI)
4. Mostrar los resultados

### Opción 2: Comando Manual

Si prefieres ejecutar los comandos manualmente:

```bash
# 1. Limpiar
flutter clean

# 2. Obtener dependencias
flutter pub get

# 3. Generar APK (split por ABI - recomendado)
flutter build apk --release --split-per-abi

# O generar un APK universal (más grande)
flutter build apk --release
```

### Opción 3: Usar el Script Original

```bash
./scripts/build-android.sh apk
```

---

## 📱 Ubicación de los APKs Generados

Los APKs se generarán en:

```
build/app/outputs/flutter-apk/
├── app-armeabi-v7a-release.apk  (Para dispositivos ARM 32-bit)
├── app-arm64-v8a-release.apk    (Para dispositivos ARM 64-bit) ⭐ Más común
├── app-x86_64-release.apk       (Para emuladores x86)
└── app-release.apk              (Si usaste build sin split)
```

### ¿Cuál APK Usar?

- **app-arm64-v8a-release.apk**: La mayoría de dispositivos Android modernos (2015+)
- **app-armeabi-v7a-release.apk**: Dispositivos Android más antiguos
- **app-x86_64-release.apk**: Emuladores

💡 **Recomendación**: Usa `app-arm64-v8a-release.apk` para la mayoría de dispositivos modernos.

---

## 📥 Instalar el APK en tu Dispositivo

### Método 1: ADB (Android Debug Bridge)

Si tienes ADB instalado y el dispositivo conectado:

```bash
# Instalar APK
adb install build/app/outputs/flutter-apk/app-arm64-v8a-release.apk

# Si ya está instalado, reinstalar
adb install -r build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
```

### Método 2: Transferencia Manual

1. Copia el APK a tu dispositivo (USB, email, Google Drive, etc.)
2. En el dispositivo, abre el archivo APK
3. Permite la instalación de fuentes desconocidas si es necesario
4. Instala la app

### Método 3: Usar el Script de Build con Instalación

```bash
# Construir e instalar automáticamente
flutter build apk --release --split-per-abi
adb install build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
```

---

## ⚠️ Importante: Keystore de Debug vs Producción

### Este Keystore es para TESTING/DEBUG

**NO usar este keystore para producción** porque:
- Las contraseñas son simples y conocidas
- No es seguro para una app publicada
- Google Play rechazará apps firmadas con keystores inseguros

### Para Producción

Cuando estés listo para publicar en Google Play:

1. Genera un keystore seguro:
   ```bash
   keytool -genkey -v -keystore ~/wappy-upload-keystore.jks \
     -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

2. Usa contraseñas fuertes y únicas

3. **GUARDA EL KEYSTORE Y LAS CONTRASEÑAS DE FORMA SEGURA**
   - Si pierdes el keystore, no podrás actualizar tu app en Google Play
   - Usa un gestor de contraseñas
   - Haz backup del archivo .jks

4. Actualiza `android/key.properties` con las nuevas credenciales

---

## 🔍 Verificar el APK

### Información del APK

```bash
# Ver información del APK
aapt dump badging build/app/outputs/flutter-apk/app-arm64-v8a-release.apk | grep -E "package|versionCode|versionName"

# Ver tamaño
du -h build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
```

### Verificar Firma

```bash
# Ver información de la firma
jarsigner -verify -verbose -certs build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
```

---

## 🐛 Solución de Problemas

### Error: "Flutter command not found"

Asegúrate de que Flutter está instalado y en tu PATH:

```bash
flutter doctor -v
```

### Error: "Keystore not found"

Verifica que los archivos existen:

```bash
ls -la android/wappy-debug.jks
ls -la android/key.properties
```

### Error al instalar: "App not installed"

1. Desinstala la versión anterior primero
2. O usa: `adb install -r` para reinstalar

### El APK es muy grande

Usa split por ABI para generar APKs más pequeños:

```bash
flutter build apk --release --split-per-abi
```

Esto genera APKs de ~15-30 MB en lugar de ~60 MB.

---

## 📊 Información del Build

### Configuración Actual

- **App ID**: `com.softvibeslab.wappy`
- **Min SDK**: 23 (Android 6.0)
- **Target SDK**: 35 (Android 15)
- **Versión**: 1.0.0+1

### Optimizaciones Activadas

✅ Minificación de código (ProGuard)
✅ Shrinking de recursos
✅ Optimización de código
✅ Split por ABI

---

## ✅ Checklist de Build

Antes de generar el APK:

- [ ] Has ejecutado `flutter clean`
- [ ] Has ejecutado `flutter pub get`
- [ ] No hay errores en `flutter analyze`
- [ ] Has probado la app en modo debug
- [ ] El keystore existe en `android/wappy-debug.jks`
- [ ] El archivo `android/key.properties` está configurado

Después de generar el APK:

- [ ] Verifica el tamaño del APK
- [ ] Instala y prueba en un dispositivo real
- [ ] Prueba los flujos principales de la app
- [ ] Verifica que las notificaciones funcionen
- [ ] Prueba la autenticación
- [ ] Verifica que los pagos funcionen (en modo test)

---

## 📞 Soporte

Si encuentras problemas:

1. Revisa los logs: `flutter logs`
2. Ejecuta: `flutter doctor`
3. Verifica la configuración de Firebase
4. Consulta `DEPLOYMENT.md` para más información

---

**Fecha**: 2025-11-07
**Keystore generado**: `android/wappy-debug.jks`
**Tipo**: Debug/Testing (NO para producción)
