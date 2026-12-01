# Especificación 003: experiencia de cepillado

**Versión:** 0.1.0 · **Estado:** Borrador · **Requisitos:** RF-05 / RF-06 / RF-07

## Objetivo y actor

Guiar al niño o niña a través de una rutina visual de 120 segundos y registrar su resultado. El apoderado inicia y supervisa el flujo.

## Precondiciones y dependencias

- Apoderado autenticado.
- Perfil infantil disponible y elegido.
- Firebase Firestore disponible para guardar el resultado; cámara opcional conforme a la especificación 004.

## Flujo principal

1. El apoderado elige el perfil y toca “Comenzar”.
2. La pantalla inicia un temporizador basado en tiempo transcurrido, no en una cuenta de toques.
3. Una guía muestra la zona actual, movimiento de barrido desde encía hacia el borde del diente, y segundos restantes.
4. La guía cambia entre cuatro zonas: superior exterior, superior interior, inferior exterior e inferior interior; cada bloque dura aproximadamente 30 segundos.
5. El temporizador completa 120 segundos y la aplicación guarda una sesión `completada` asociada al perfil.
6. La aplicación impide que una segunda pulsación guarde otra sesión para el mismo flujo.

## Flujos alternativos y errores

- Si el apoderado termina antes de 120 segundos, se guarda como `incompleta` con la duración real.
- Si se pierde temporalmente el foco de la app, al volver se calcula tiempo transcurrido desde una marca temporal para que la duración no se reinicie.
- Si falla el guardado, mostrar que no se confirmó y ofrecer reintento controlado sin crear duplicados.

## Reglas de negocio

- Duración objetivo: 120 segundos.
- Guardar inicio, fin, duración en segundos, estado, `childId` y `apoderadoUid`.
- El estado es `completada` si alcanza 120 segundos; de otro modo `incompleta`.
- El botón de finalizar se bloquea al comenzar el guardado; cada sesión tiene ID único generado una sola vez.

## Criterios de aceptación

- AC-1: iniciar muestra temporizador descendente y una indicación por zona.
- AC-2: tras 120 segundos, el resultado queda guardado con duración cercana a 120 y estado completado.
- AC-3: finalizar antes guarda la duración real y estado incompleto.
- AC-4: los cambios de zona ocurren en los intervalos previstos.
- AC-5: una sola finalización no duplica el documento.

## Casos relacionados

P-06, P-09.
