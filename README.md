# Notas con gesto

Aplicación Flutter de notas. Las notas se pueden eliminar deslizando o con el
icono de papelera. La última nota borrada se recupera con la acción **Deshacer**
o agitando el dispositivo.

## Ejecutar y probar

```shell
flutter pub get
flutter run
flutter test
```

La app usa `sensors_plus` y no necesita permisos de Android para leer el
acelerómetro. El gesto se puede desactivar con el interruptor **Agitar para
deshacer**. El detector usa un umbral inicial de 15 m/s² y una pausa de un
segundo entre sacudidas.

## Reflexión

### Umbrales de 10, 15 y 25 m/s²

Elijo **15 m/s² como umbral inicial** porque busca un equilibrio entre detectar
una sacudida deliberada y evitar activaciones por movimientos pequeños. A 10
m/s² se espera mayor sensibilidad y más riesgo de activaciones involuntarias; a
25 m/s² haría falta un movimiento más fuerte y podrían no detectarse algunas
sacudidas.

**La comparación caminando con el móvil no se ha medido todavía en un dispositivo
Android**: en este entorno Flutter solo detecta Windows y Edge. Estos son los
resultados que faltan completar después de probarlo con el móvil:

| Umbral | Resultado observado al caminar |
| --- | --- |
| 10 m/s² | Pendiente de probar |
| 15 m/s² | Pendiente de probar |
| 25 m/s² | Pendiente de probar |

### `userAccelerometerEventStream`

Se usa `userAccelerometerEventStream` porque entrega la aceleración con la
gravedad eliminada. En reposo sus valores deberían aproximarse a cero. En
cambio, `accelerometerEventStream` incluye la gravedad: en reposo el modulo es
aproximadamente 9,8 m/s², lo que puede provocar detecciones falsas con umbrales
bajos y hace menos directa la detección de una sacudida.

### WCAG 2.5.4: Activación mediante movimiento

La app contempla estas dos condiciones:

1. La acción de deshacer también está disponible mediante el botón **Deshacer**
   del mensaje, sin necesidad de agitar el dispositivo.
2. El gesto se puede desactivar en cualquier momento con el interruptor
   **Agitar para deshacer**.

## Entrega pendiente

La actividad también pide una captura de la app funcionando en un móvil o
emulador. No se incluye todavia porque no hay ningun dispositivo Android
conectado a este entorno.
