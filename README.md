# Lista controlada por voz

Aplicación Flutter para añadir, borrar y leer elementos de una lista con
órdenes de voz. Las mismas acciones están disponibles mediante los botones
**Añadir**, **Borrar** y **Leer**.

## Ejecutar y probar

```shell
flutter pub get
flutter run
flutter test
```

La app usa `speech_to_text` para reconocimiento y `flutter_tts` para las
respuestas habladas en español. Android solicita permiso para usar el
micrófono. Si no hay permiso o servicio de reconocimiento, se informa en
pantalla y siguen disponibles los botones.

Órdenes reconocidas:

- Añadir: `añadir`, `añade`, `nuevo`, `crear`.
- Borrar: `borrar`, `borra`, `eliminar`, `quitar`.
- Leer: `leer`, `lee`, `cuántos`, `lista`.
- Ayuda: `ayuda`, `comandos`.

## Reflexión

### Privacidad y modo avión

La app utiliza el servicio de reconocimiento del sistema mediante
`speech_to_text` y no fuerza el reconocimiento local en el dispositivo. Por
tanto, si el audio se procesa localmente o se envía al proveedor del servicio
depende del móvil, de la aplicación de reconocimiento configurada y de los
paquetes de idioma instalados.

**La prueba en modo avión queda pendiente**: en este entorno Flutter solo
detecta Windows y Edge, no un móvil Android. Para comprobarlo, hay que probar
la app en el móvil con el modo avión activado. Si reconoce órdenes, el servicio
dispone de reconocimiento sin conexión para ese idioma; si no, probablemente
necesita red. El resultado depende del servicio y de su configuración, por lo
que no se afirma aquí un resultado que no se haya medido.

### Coste, latencia y plataforma

| Criterio | Consideración |
| --- | --- |
| Privacidad | El servicio del sistema puede procesar audio en el dispositivo o enviarlo a su proveedor; la app no selecciona ni controla ese tratamiento. |
| Coste | La app no integra una API de pago. Si el servicio usa internet, puede consumir datos móviles, cuyo coste depende del plan del usuario. |
| Latencia | El reconocimiento local evita depender de la conexión; el servicio en red puede añadir latencia variable. |
| Plataforma | La práctica está dirigida a Android y depende del servicio de voz instalado, de sus permisos y de la disponibilidad del idioma español. |

### Alternativa a la voz

La voz puede no ser una opción en un lugar ruidoso o cuando la persona no puede
hablar (por ejemplo, por una discapacidad del habla o una afonía). En ambos
casos se pueden realizar las mismas operaciones con los botones **Añadir**,
**Borrar** y **Leer**. Si falta el permiso del micrófono o el servicio de voz,
la app lo explica y mantiene estos controles táctiles disponibles.

## Entrega pendiente

La actividad pide una captura de la app funcionando en un móvil o emulador.
Queda pendiente porque no hay un dispositivo Android conectado a este entorno.
