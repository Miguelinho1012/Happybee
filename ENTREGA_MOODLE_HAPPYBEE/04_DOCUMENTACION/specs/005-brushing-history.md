# Especificación 005: panel e historial

**Versión:** 0.1.0 · **Estado:** Borrador · **Requisito:** RF-26

## Objetivo y actor

El apoderado revisa el perfil infantil y las sesiones asociadas para comprobar el seguimiento básico.

## Precondiciones y dependencias

- Apoderado autenticado.
- Perfil infantil y documentos de sesión en Firestore.

## Flujo principal

1. Al iniciar sesión, el panel carga los perfiles asociados al UID.
2. Seleccionar un perfil muestra sesiones en orden cronológico descendente.
3. Cada fila resume fecha/hora, duración, estado y presencia/ausencia de evidencia.

## Flujos alternativos y errores

- Sin perfil: mostrar instrucción para crear uno.
- Sin sesiones: mostrar mensaje inicial y acceso a iniciar una sesión.
- Error de red: indicar que no fue posible actualizar la información.

## Reglas de negocio

- Solo se consultan documentos del UID actual.
- El panel no muestra estadísticas avanzadas ni permite acceder a sesiones de otros apoderados.

## Criterios de aceptación

- AC-1: muestra al menos el perfil del apoderado autenticado.
- AC-2: muestra sesiones del perfil con sus campos principales.
- AC-3: al reiniciar, los datos se recuperan desde Firestore.
- AC-4: un usuario distinto no puede consultar los datos mediante cliente ni llamadas directas.

## Casos relacionados

P-05, P-10, P-11.
