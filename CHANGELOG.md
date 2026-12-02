# Cambios

El número de versión sigue el formato `MAYOR.MENOR.PARCHE`
(versionado semántico). Se cambia a mano en `pubspec.yaml`:

- **MAYOR**: cambios grandes o incompatibles (por ejemplo, pasar del prototipo al backend propio).
- **MENOR**: funciones nuevas.
- **PARCHE**: correcciones.

El **número de compilación** lo pone GitHub Actions solo (`github.run_number`)
y sube en cada compilación. Cada APK publicado se etiqueta como
`v<versión>-b<compilación>`, por ejemplo `v0.2.1-b4`.

Cada versión necesita su sección `## X.Y.Z` en este archivo: sin ella la
compilación falla. El texto de la sección aparece como "Novedades" en el release.

## 0.16.0 – 2026-12-02

- **Compartir ubicación** (WhatsApp u otra app): botón en el panel del
  vehículo, junto al de alerta. Opciones:
  - Enlace en vivo por 1, 8 o 24 horas: Traccar crea un acceso temporal de
    solo lectura que muestra solo ese vehículo, sin comandos ni informes, y
    vence solo (`POST /api/share/device`).
  - Solo la ubicación actual: enlace de Google Maps al punto.
- Las notificaciones push llegan en español (atributo `language = es` del
  servidor de Traccar, cambiado el 2-dic-2026).

## 0.15.0 – 2026-12-01

- **Botón para volver al vehículo**: botón azul sobre el botón desplegable que
  centra el mapa en el último vehículo abierto (o en el único, si hay uno
  solo; si hay varios y no se abrió ninguno, muestra todos).

- **Marcador del auto con el logo**: en el mapa, cada vehículo se ve como el
  pin de RUTA GPS, anclado por la punta en su posición. Estados:
  - En línea: logo a color.
  - Motor encendido: punto verde arriba a la derecha.
  - En movimiento: flechita azul abajo a la derecha que indica el rumbo.
  - Desconectado: logo en gris.
  - Comprometido: halo rojo y signo de exclamación.

## 0.14.1 – 2026-12-01

- **Colores unificados**: botones, textos destacados, marcadores y demás
  elementos azules usan el mismo azul oscuro de los menús (#1E3A8A), en vez
  de un azul más brillante. El celeste de acento pasa a ser el del ícono
  (#0AAFCE).

## 0.14.0 – 2026-11-29

- **Ícono de la app con fondo transparente**: se ve solo el pin (con un borde
  blanco fino para que destaque sobre fondos de pantalla oscuros), sin el
  cuadro blanco. Algunos celulares igual le ponen su propio fondo.
- **Pantalla de carga nueva**: el ícono grande (75 % del ancho) en gris plomo
  semitransparente sobre blanco, con el nombre debajo.
- **Nuevo nombre: RUTA GPS** (Rastreo, Ubicación y Telecontrol Automotriz;
  antes SIRV GPS). El significado aparece como bajada en la pantalla de
  carga, el inicio de sesión y Perfil.
- Nombre visible cambiado: bajo el ícono, inicio de
  sesión, Perfil, mensaje de soporte, pantalla de carga y releases. El
  paquete (`cl.gpsapp.gps_app`) no cambia: se actualiza encima sin
  desinstalar.

## 0.13.0 – 2026-11-29

- **Sin parpadeo de "desconectado"**: la red móvil corta la conexión del GPS
  entre 15 y 25 veces al día y el equipo vuelve solo en 3 a 5 minutos. Ahora
  el vehículo se sigue mostrando "En línea" hasta 15 minutos después de su
  último dato, y en Eventos y Alertas se ocultan los pares "Equipo
  desconectado" / "Equipo en línea" de esos cortes cortos. Si el equipo pasa
  más de 15 minutos sin volver, se muestra como antes.

## 0.12.3 – 2026-11-29

- **Historial sin viajes**: mensaje discreto en el panel ("Sin viajes este
  día: el vehículo estuvo detenido." o "No hay registros del vehículo este
  día.").
- **Mapa menos pegado**: si todos los puntos están en el mismo lugar (auto
  detenido), el mapa se centra con un acercamiento normal en vez del máximo.
  Aplica al historial y a los demás mapas que centran varios puntos.

## 0.12.2 – 2026-11-29

- **Corrección del aviso de señal**: la medición pedía la respuesta
  comprimida y el servidor comprimía también la respuesta vacía; la app no la
  podía leer y la contaba como sin respuesta, así que mostraba "Señal débil" o
  "Sin conexión" aunque hubiera buena señal. Ahora pide la respuesta sin
  comprimir.

## 0.12.1 – 2026-11-29

- **Menús en azul más oscuro** (#1E3A8A): barra superior, barra inferior y
  botón desplegable.
- **Botón desplegable justificado**: Ver todos, Zonas y Soporte tienen el mismo
  ancho, con el texto a la izquierda y el ícono a la derecha.

## 0.12.0 – 2026-11-29

- **Ícono nuevo**: pin de ubicación (azul oscuro y celeste) con un auto y
  ondas de señal, sobre fondo blanco. Es una réplica en vector del diseño que
  entregó Marcelo, para que se vea nítido en cualquier tamaño. También se usa
  como logo dentro de la app. Fuente en `assets/fuente/icono_pin_auto.svg`.
- **Aviso de mala señal del celular** en el panel superior izquierdo (bajo el
  nombre). Cada 20 segundos la app mide cuánto tarda el servidor en responder
  una consulta sin contenido (casi no gasta datos):
  - **Señal débil** (ámbar, ícono de una barra): respuesta típica de más de
    1,5 s o alguna consulta reciente sin respuesta.
  - **Sin conexión** (rojo claro): dos consultas seguidas sin respuesta y sin
    conexión en vivo.
  - Si no, se mantiene "En vivo" o "Reconectando…" como antes.

## 0.11.1 – 2026-11-27

- **Menús en azul más oscuro** (#1E40AF): barra superior del mapa, barra de
  menú inferior y botón desplegable.
- **Botón desplegable en azul**: las opciones (Ver todos, Zonas, Soporte) van
  en azul oscuro con texto blanco. El botón es azul oscuro cerrado y se pone
  blanco al abrirlo.

## 0.11.0 – 2026-11-27

- **Ícono nuevo de SIRV GPS**: la S dibujada como camino (blanco con línea
  central azul) que termina en un escudo celeste con check, sobre azul
  profundo. Ícono adaptativo de Android con la figura dentro de la zona
  segura, para que no se corte en celulares que lo recortan en círculo.
- El logo dentro de la app (inicio de sesión, barra superior del mapa,
  Perfil y pantalla de carga) usa el mismo dibujo.
- Los dibujos originales quedan en `assets/fuente/` (SVG).

## 0.10.2 – 2026-11-27

- **Barras azules**: la barra superior del mapa (nombre y conexión) y la barra
  de menú inferior pasan al azul de la marca (#1D4ED8), el mismo del botón
  desplegable. Texto e íconos en blanco; lo no elegido en celeste. El logo de
  la barra superior va sobre un cuadrado blanco.

## 0.10.1 – 2026-11-26

- **Nuevo nombre: SIRV GPS.** Cambia el nombre que se ve bajo el ícono del
  celular, en la pantalla de inicio de sesión, en Perfil, en el mensaje de
  soporte por WhatsApp y en los releases de GitHub. El identificador interno
  (`cl.gpsapp.gps_app`) se mantiene, así que se actualiza encima sin
  desinstalar y siguen funcionando Google Maps y las notificaciones.

## 0.10.0 – 2026-11-26

- **Soporte**: nueva opción en el botón desplegable del mapa que abre WhatsApp
  con un mensaje ya escrito para soporte (incluye el nombre o correo de la
  cuenta). El número y el nombre de la persona de soporte se leen del servidor
  de Traccar (atributos `soporteWhatsapp` y `soporteNombre`), así que se pueden
  cambiar sin publicar otra versión.
- Android: se declara que la app abre enlaces https (necesario en Android 11+).

## 0.9.1 – 2026-11-24

- **Nueva paleta azul**: azul intenso (#1D4ED8) en botones, íconos, barra de
  menú, interruptores y vehículos en el mapa; celeste (#0EA5E9) en los
  detalles, como las zonas y sus esquinas. Reemplaza al azul marino y al
  naranjo.
- **Logo e ícono de la app** con degradado azul y punto celeste. El ícono
  adaptativo de Android usa el mismo degradado de fondo.
- Los colores de aviso no cambian: verde (motor encendido), naranjo
  (reconectando, vence pronto) y rojo (comprometido, corte de motor).

## 0.9.0 – 2026-11-22

- **Vehículo comprometido**: en el panel del vehículo hay un botón con ícono
  de alerta a la derecha del nombre. Al tocarlo pregunta si se quiere marcar
  como vehículo comprometido (por ejemplo, robado). Marcado, el auto aparece
  en rojo en el mapa (encima de los demás), con la etiqueta "Comprometido" en
  la lista de Vehículos (primero en la lista) y un aviso en el panel con la
  fecha y quién lo marcó. El mismo botón ofrece "Marcar como recuperado".
- La marca se guarda en Traccar (atributos `comprometido`,
  `comprometidoDesde` y `comprometidoPor` del dispositivo), así que se ve en
  todos los celulares; la app revisa los vehículos cada minuto.

## 0.8.1 – 2026-11-22

- Al abrir el panel de un vehículo, el auto queda centrado en la parte del
  mapa que se ve sobre el panel (antes quedaba tapado por él).

## 0.8.0 – 2026-11-22

- **Panel del vehículo con alto fijo**: ya no se despliega a pantalla
  completa. El nombre, el estado y los botones Detalles, Eventos e Historial
  quedan siempre visibles arriba, y el corte de motor siempre visible abajo;
  solo se desplaza la sección del medio.
- **Eventos dentro del panel**: el botón Eventos muestra los eventos de los
  últimos 7 días en el mismo panel, sin cambiar de pantalla. Los nuevos
  aparecen en vivo.

## 0.7.0 – 2026-11-22

- **Todo el detalle del vehículo en un solo panel**: al tocar un vehículo en
  el mapa sube un panel; arrastrándolo hacia arriba muestra todos los datos,
  Historial, Eventos y el corte de motor. Ya no se abre otra pantalla.
- Con el panel abierto, el mapa principal se centra en el vehículo y lo va
  siguiendo; tocar el mapa cierra el panel.
- Elegir un vehículo en el panel Vehículos abre ese mismo panel sobre el mapa.

## 0.6.0 – 2026-11-22

- **Nombre de la persona** en la barra superior del mapa, junto al estado
  de conexión (en vez de "GPS App").
- **Botón desplegable** abajo a la derecha, sobre la barra de menú, con
  "Ver todos" y "Zonas". Se quitaron los botones sueltos de arriba.
- **Vehículos y Alertas** ahora suben como panel sobre el mapa, igual que al
  tocar un vehículo, en vez de abrir una página aparte.
- **Historial por viajes**: el día se separa en cada recorrido con su hora de
  salida y llegada, kilómetros, duración y velocidad máxima. Al tocar un
  viaje se ve solo esa ruta; "Todo el día" muestra el recorrido completo.
- Se quitó la sección "Construida con" del Perfil.

## 0.5.0 – 2026-11-22

- **Google Maps normal en todos los mapas** (mapa general, detalle del
  vehículo e historial). Se quitó la pantalla Probar mapas y OpenStreetMap.
- **Notificaciones push** con Firebase: llegan aunque la app esté cerrada.
  Nueva pantalla Perfil → Notificaciones para elegir cada alerta (alarmas,
  encendido y apagado, exceso de velocidad, zonas, movimiento, conexión) y
  enviar una prueba.
- **Zonas (geocercas)**: crear, editar y borrar círculos o polígonos
  tocando el mapa, y elegir qué vehículos vigila cada una. Se ven en el mapa.
- **Recuperar la clave por correo** desde "¿Olvidaste tu clave?".
- **Verificación en dos pasos** con Google Authenticator u otra app similar
  (código QR y clave manual).
- **Estado de la cuenta** en Perfil: activa, vence pronto o vencida.
- **Grupos de vehículos**: filtros en Vehículos, solo si hay varios vehículos
  agrupados.
- Requiere Android 7.0 o superior.

## 0.4.0 – 2026-11-22

- **Google Maps** en Probar mapas, con cinco vistas: Normal, Satélite,
  Híbrido, Relieve y Tráfico en vivo, todas con los vehículos encima.
- La clave de Google Maps se agrega al compilar desde el secreto
  `GOOGLE_MAPS_API_KEY`; está restringida a esta app y solo al mapa de Android.

## 0.3.0 – 2026-11-21

- Nueva pantalla **Probar mapas** (Perfil → Aplicación → Probar mapas):
  cada proveedor a pantalla completa con tus vehículos, con flechas para pasar
  de uno a otro y una ficha con sus condiciones de uso.
- Sin clave: OpenStreetMap, OpenTopoMap, CARTO (Voyager, Claro, Oscuro) y
  Esri (Satélite, Satélite con nombres, Calles).
- Con clave, que se ingresa dentro de la app: MapTiler (Calles, Satélite
  híbrido, Oscuro), Mapbox (Calles, Satélite con calles) y Stadia Maps
  (Alidade Smooth y Oscuro).
- Google Maps aparece listado; se probará en una versión aparte porque usa
  otra librería.

## 0.2.2 – 2026-11-21

- Diseño: botones, tarjetas, barra de navegación, menús, diálogos y paneles
  con esquinas semicurvas (antes algunos eran completamente redondos).
- Los botones del mapa pasan de círculos a cuadrados con esquinas suaves.
- Los avisos aparecen flotando sobre la barra inferior.

## 0.2.1 – 2026-11-21

- Publicación oficial: cada versión queda en Releases con notas de cambios,
  checksum SHA-256 y huella de la firma.
- Enlace fijo que siempre descarga la última versión:
  `https://github.com/mromoc1/gps-app/releases/latest/download/gps-app.apk`
- Firma oficial de la app: desde esta versión las actualizaciones se instalan
  encima de la anterior. Hay que desinstalar una última vez la 0.2.0.
- Revisión automática en ramas y pull requests, sin publicar.
- Plantillas para reportar fallas y sugerir mejoras.

## 0.2.0 – 2026-11-21

- Nombre de la app: **GPS App** (antes Alerto GPS). Nuevo identificador
  `cl.gpsapp.gps_app`: hay que desinstalar la versión anterior.
- Mapa a pantalla completa con barra de navegación flotante:
  Mapa, Vehículos, Alertas y Perfil.
- Al tocar un vehículo en el mapa se abre un resumen con acceso al detalle
  y al historial.
- Detalle del vehículo con mapa completo y panel deslizable.
- Nueva pestaña Alertas con los eventos de todos los vehículos de los
  últimos 3 días y los que llegan en vivo.
- Nueva pestaña Perfil: cuenta, conexión, versión y compilación,
  licencias y tecnologías con que está construida.
- Versionado automático en las compilaciones.

## 0.1.x – 2026-11-21

- Primer prototipo (Alerto GPS): login con token, mapa en vivo, detalle,
  historial, eventos y corte de motor con doble confirmación.
