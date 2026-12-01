# Requisitos de HappyBee

**Versión:** 0.1.0  
**Estado:** Borrador de trabajo para MVP académico  
**Fecha:** 28-11-2026

## 1. Propósito

HappyBee apoya a niños de 7 a 12 años a practicar una rutina de higiene bucal de aproximadamente dos minutos. Un apoderado administra el perfil y revisa las sesiones guardadas.

## 2. Actores

- **Apoderado:** se registra, inicia/cierra sesión, crea y actualiza el perfil infantil, inicia una sesión y consulta su historial.
- **Niño o niña:** participa en la guía de cepillado bajo supervisión del apoderado. No inicia sesión ni es titular de la cuenta.
- **Firebase:** autentica al apoderado y almacena datos y evidencia con acceso restringido.

## 3. Alcance incluido

| ID | Requisito | Resultado mínimo verificable |
|---|---|---|
| RF-01 / RF-02 | Registro, inicio y cierre de sesión | Firebase Authentication con correo y contraseña; solo rol apoderado. |
| RF-03 | Perfil infantil | Crear, consultar y actualizar al menos un perfil asociado al UID autenticado. |
| RF-05 | Registro de cepillado | Guardar fecha/hora, duración real, estado, perfil y estado de evidencia. |
| RF-06 | Guía interactiva | Sesión guiada con duración objetivo de 120 segundos. |
| RF-07 | Técnica de cepillado | Indicaciones visuales de movimiento de barrido y orientación por zonas. |
| RF-08 | Evidencia mediante cámara | Una captura aleatoria, opcional y consentida mediante la cámara durante sesión activa. |
| RF-26 | Panel del apoderado | Mostrar perfil, sesiones recientes y datos básicos de seguimiento. |

## 4. Requisitos no funcionales y restricciones

- Aplicación Android en Flutter/Dart; Firebase Authentication, Cloud Firestore y Firebase Storage reales.
- La persistencia debe seguir disponible después de cerrar y volver a abrir la app.
- Firestore y Storage deben denegar acceso a datos de otro apoderado mediante Security Rules.
- Si se deniega el permiso o falla la cámara, se debe poder terminar y guardar la sesión sin evidencia.
- Una acción de finalizar no puede crear sesiones duplicadas.
- Usar datos ficticios. No capturar ni almacenar datos o fotografías reales de menores para las pruebas de clase.
- Publicar el código en GitHub con cambios graduales; excluir credenciales privadas, secretos y keystore.
- Entrega preparada para APK release instalable y AAB release firmado. No se requiere publicación pagada en Google Play.

## 5. Fuera de alcance

Escaneo de alimentos, nutrición, colaciones, citas, servicios profesionales, pagos, suscripciones, integración con CERN, notificaciones push, sincronización offline avanzada, analítica avanzada, web e iOS.

## 6. Supuestos y decisiones iniciales

- Solo existe el rol de apoderado.
- Se modelará un apoderado con una o más subcolecciones de perfiles infantiles; la interfaz MVP permitirá gestionar al menos un perfil.
- La sesión dura 120 segundos. Sus indicaciones se distribuyen en cuatro zonas de 30 segundos para mantener la explicación sencilla y comprobable.
- La evidencia es opcional y se solicita con un aviso claro antes de abrir la cámara. La hora de captura se elige al azar dentro de la sesión; solo se toma una fotografía por sesión.
- La guía permite finalizar anticipadamente y guarda la duración transcurrida y el estado `incompleta`; al completar 120 segundos guarda `completada`.
- Se requiere teléfono Android físico para comprobar la cámara real durante la defensa. El emulador sirve para interfaz y flujo general.

## 7. Trazabilidad

| Requisito | Especificación | Pruebas / evidencia |
|---|---|---|
| RF-01, RF-02 | `specs/001-authentication.md` | P-01, P-02, P-03 |
| RF-03 | `specs/002-child-profile.md` | P-04, P-05, P-10 |
| RF-05, RF-06, RF-07 | `specs/003-brushing-experience.md` | P-06, P-09 |
| RF-08 | `specs/004-camera-evidence.md` | P-07, P-08 |
| RF-26 | `specs/005-brushing-history.md` | P-11 |
| Distribución | `tasks/implementation-plan.md` | P-12 y evidencia de APK/AAB |
