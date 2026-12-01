# Plan de implementación

**Versión:** 0.1.0 · **Estado:** Plan acelerado para entrega 01-12-2026

El documento de evaluación distribuye los hitos en 15 días; la fecha de entrega indicada es 01-12-2026. Por ello este orden prioriza un MVP demostrable y conserva evidencias de lo que quede pendiente.

| Orden | Trabajo | Criterios relacionados | Evidencia/commit sugerido |
|---|---|---|---|
| 1 | Instalar Flutter/Android, crear proyecto, inicializar Git y aplicar `.gitignore`. | Arranque Android, seguridad | `chore: crear proyecto Flutter HappyBee` |
| 2 | Completar requisitos, specs, arquitectura, datos y marca inicial. | Hito 1 / SDD | `docs: especificar MVP y arquitectura` |
| 3 | Crear Firebase, configurar FlutterFire, auth gate, registro/login/logout. | RF-01/02 | `feat: implementar autenticacion Firebase` |
| 4 | CRUD del perfil infantil en Firestore; reglas por UID. | RF-03 | `feat: crear perfil infantil con Firestore` |
| 5 | Guía de 120 s, cuatro zonas, técnica de barrido y registro sin duplicados. | RF-05/06/07 | `feat: implementar guia de cepillado` |
| 6 | Aviso/consentimiento, permiso, cámara física, captura aleatoria opcional y Storage; guardar resultado ante error. | RF-08 | `feat: integrar evidencia de camara` |
| 7 | Panel, historial, reglas Firestore/Storage y persistencia. | RF-26 / P-05/10/11 | `feat: mostrar panel e historial` |
| 8 | Ejecutar la matriz de verificación, corregir fallos, README/manual/evidencias. | P-01..P-12 | `docs: cerrar evidencias del MVP` |
| 9 | APK release, instalación y AAB firmado; etiqueta y release GitHub. | Distribución | `build: preparar entrega Android` |
| 10 | Completar identidad, capturas reales y ficha comercial. | Google Play assets / marca | `docs: completar marca y ficha comercial` |

## Ritmo de commits

Crear commits pequeños después de cada bloque terminado. No guardar contraseñas, tokens, service accounts ni keystore. No crear un único commit final.

## Defensa

Preparar una explicación breve de: flujo Auth, ownership por UID, modelo de datos, temporizador desde tiempo transcurrido, captura opcional y manejo de denegación, y commits que implementan cada requisito.
