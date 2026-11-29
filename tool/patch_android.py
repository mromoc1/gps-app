"""Ajusta el proyecto Android generado por `flutter create`.

- Agrega el permiso de INTERNET al manifiesto principal (necesario en release).
- Pone el nombre visible de la app.
- Agrega la clave de Google Maps al manifiesto. El valor llega al compilar
  desde la variable de entorno GOOGLE_MAPS_API_KEY (secreto de GitHub).
- Declara que la app abre enlaces https (WhatsApp de soporte) en Android 11+.
- Configura la firma oficial: si existe la variable ANDROID_KEYSTORE_PATH al
  compilar, el APK se firma con la llave oficial; si no, con la de depuración.
"""
import re
from pathlib import Path

# ------------------------------------------------------------------ manifiesto
manifest = Path("android/app/src/main/AndroidManifest.xml")
text = manifest.read_text(encoding="utf-8")

perm = '<uses-permission android:name="android.permission.INTERNET"/>'
if perm not in text:
    start = text.index("<manifest")
    end = text.index(">", start) + 1
    text = text[:end] + "\n    " + perm + text[end:]

# Nombre visible en el celular. El paquete (cl.gpsapp.gps_app) no cambia:
# cambiarlo obligaría a desinstalar y rompería Google Maps y Firebase.
text = text.replace('android:label="gps_app"', 'android:label="RUMBO GPS"')

maps_meta = (
    '<meta-data android:name="com.google.android.geo.API_KEY" '
    'android:value="${MAPS_API_KEY}"/>'
)
if "com.google.android.geo.API_KEY" not in text:
    start = text.index("<application")
    end = text.index(">", start) + 1
    text = text[:end] + "\n        " + maps_meta + text[end:]

# Android 11+: declarar que la app abre enlaces https (WhatsApp de soporte).
queries = (
    '<queries>\n'
    '        <intent>\n'
    '            <action android:name="android.intent.action.VIEW"/>\n'
    '            <data android:scheme="https"/>\n'
    '        </intent>\n'
    '    </queries>'
)
if 'android:scheme="https"' not in text:
    if "<queries>" in text:
        text = text.replace("<queries>", queries.rsplit("</queries>", 1)[0], 1)
    else:
        text = text.replace("</manifest>", "    " + queries + "\n</manifest>", 1)

manifest.write_text(text, encoding="utf-8")
print("Manifiesto listo")

# --------------------------------------------------------------------- gradle
gradle = Path("android/app/build.gradle.kts")
if not gradle.exists():
    raise SystemExit("No se encontró android/app/build.gradle.kts")
g = gradle.read_text(encoding="utf-8")

# Firma
SIGNING_BLOCK = """    signingConfigs {
        create("release") {
            val storePath = System.getenv("ANDROID_KEYSTORE_PATH")
            if (storePath != null) {
                storeFile = file(storePath)
                storePassword = System.getenv("ANDROID_KEYSTORE_PASSWORD")
                keyAlias = System.getenv("ANDROID_KEY_ALIAS") ?: "gpsapp"
                keyPassword = System.getenv("ANDROID_KEYSTORE_PASSWORD")
            }
        }
    }

"""
OLD_SIGN = 'signingConfig = signingConfigs.getByName("debug")'
NEW_SIGN = (
    'signingConfig = if (System.getenv("ANDROID_KEYSTORE_PATH") != null) '
    'signingConfigs.getByName("release") else signingConfigs.getByName("debug")'
)
if 'create("release")' not in g:
    if OLD_SIGN not in g or "    buildTypes {" not in g:
        print(g)
        raise SystemExit(
            "La plantilla de Gradle cambió: no se pudo configurar la firma. "
            "Revisar tool/patch_android.py"
        )
    g = g.replace("    buildTypes {", SIGNING_BLOCK + "    buildTypes {", 1)
    g = g.replace(OLD_SIGN, NEW_SIGN)
print("Firma configurada")

# Clave de Google Maps (placeholder del manifiesto)
if "MAPS_API_KEY" not in g:
    if "    defaultConfig {" not in g:
        print(g)
        raise SystemExit("No se encontró defaultConfig en build.gradle.kts")
    g = g.replace(
        "    defaultConfig {",
        "    defaultConfig {\n"
        '        manifestPlaceholders["MAPS_API_KEY"] = '
        'System.getenv("GOOGLE_MAPS_API_KEY") ?: ""',
        1,
    )
print("Clave de Google Maps configurada")

# Lint de release: falla internamente al analizar google_maps_flutter_android
# (NoSuchMethodError en JavaDocParser). No aporta al prototipo; se desactiva.
if "checkReleaseBuilds" not in g:
    if "    buildTypes {" not in g:
        raise SystemExit("No se encontró buildTypes en build.gradle.kts")
    g = g.replace(
        "    buildTypes {",
        "    lint {\n        checkReleaseBuilds = false\n    }\n\n    buildTypes {",
        1,
    )
print("Lint de release desactivado")

# firebase_messaging necesita Android 7.0 (API 24) o superior.
g = re.sub(r"minSdk\s*=\s*flutter\.minSdkVersion", "minSdk = 24", g)
if "minSdk = 24" not in g:
    raise SystemExit("No se pudo fijar minSdk = 24")

gradle.write_text(g, encoding="utf-8")
