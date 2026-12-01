# Especificación 004: evidencia con cámara

**Versión:** 0.1.0 · **Estado:** Borrador · **Requisito:** RF-08

## Objetivo y actor

Permitir al apoderado autorizar una captura real, única y opcional durante una sesión activa, guardar el archivo en Firebase Storage y guardar su referencia en el registro de sesión.

## Precondiciones y dependencias

- Sesión de cepillado activa y perfil seleccionado.
- Android físico con cámara disponible para evidencia de la defensa.
- Plugin `camera`, permiso de sistema y Firebase Storage configurados.
- Aviso visible y consentimiento del apoderado antes de solicitar el permiso.

## Flujo principal

1. Antes de la sesión, la app informa para qué sirve la fotografía y que se guardará en Firebase; el apoderado acepta o continúa sin evidencia.
2. Solo tras aceptar, se solicita el permiso del sistema si hace falta.
3. La app elige un instante aleatorio dentro del intervalo activo, abre la cámara y toma como máximo una foto.
4. La imagen se carga a una ruta privada bajo el UID, perfil y sesión.
5. Firestore recibe `evidenciaPath` y `estadoEvidencia: disponible`.
6. La cámara se cierra y la guía de cepillado continúa.

## Flujos alternativos y errores

- El apoderado no acepta: no se pide permiso; se sigue sin evidencia.
- Permiso denegado, cámara no disponible, captura cancelada o error de Storage: registrar estado de evidencia `sin_evidencia` o `fallida`, continuar y permitir finalizar la sesión.
- Se termina la sesión antes del instante aleatorio: no tomar fotografía; guardar sin evidencia.
- La foto tomada se debe borrar de almacenamiento temporal local tras terminar la carga, cuando aplique.

## Reglas de negocio y privacidad

- Nunca abrir la cámara fuera de una sesión activa.
- Captura única y aleatoria por sesión, después del aviso y permiso.
- El uso de datos ficticios es obligatorio para las pruebas; no recopilar imágenes reales de menores.
- La ruta de Storage debe comprobar el UID autenticado y pertenencia al perfil/sesión.
- Firestore guarda una ruta de Storage (`evidenciaPath`), no una URL pública permanente.

## Criterios de aceptación

- AC-1: la cámara real del Android toma la imagen durante una sesión activa tras autorización.
- AC-2: el archivo se encuentra en Storage bajo la ruta privada esperada.
- AC-3: Firestore conserva la referencia y el estado de la evidencia.
- AC-4: denegar permiso o fallar la cámara no bloquea finalizar ni guardar la sesión.
- AC-5: fuera de sesión no existe captura ni apertura de cámara.

## Casos relacionados

P-07, P-08.
