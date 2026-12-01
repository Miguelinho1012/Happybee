# Especificación 001: autenticación

**Versión:** 0.1.0 · **Estado:** Borrador · **Requisito:** RF-01 / RF-02

## Objetivo y actor

Permitir que un apoderado cree su cuenta, acceda y cierre sesión mediante Firebase Authentication con correo y contraseña.

## Precondiciones y dependencias

- Firebase inicializado para Android.
- Proveedor de correo/contraseña habilitado en Firebase Authentication.
- Conexión a Internet para operaciones de autenticación.

## Flujo principal

1. El apoderado abre la pantalla de acceso y elige registrarse.
2. Ingresa nombre, correo y contraseña válidos.
3. Firebase crea la cuenta y devuelve su UID.
4. La aplicación crea/actualiza `users/{uid}` y muestra el panel.
5. En una visita posterior, el apoderado ingresa correo y contraseña.
6. La aplicación observa el estado de Firebase Auth y muestra la pantalla autorizada.
7. Al elegir cerrar sesión, Firebase invalida la sesión local y se vuelve al acceso.

## Flujos alternativos y errores

- Correo mal formado, contraseña débil, cuenta duplicada, credenciales incorrectas o falta de Internet: mostrar un mensaje comprensible y mantener el formulario.
- Si falla la escritura del perfil de usuario tras crear Auth, permitir reintentar o informar el problema sin mostrar un panel inconsistente.
- Un usuario no autenticado no puede abrir pantallas de perfil, historial ni sesión.

## Reglas de negocio

- El único rol del MVP es `apoderado`.
- Las pantallas protegidas se deciden por el estado de Firebase Auth, no por un booleano local persistido.
- No almacenar contraseñas manualmente.

## Criterios de aceptación

- AC-1: registro válido crea una cuenta en Firebase Auth y documento propio `users/{uid}`.
- AC-2: inicio válido lleva al panel y al reiniciar la app se conserva la sesión según Firebase Auth.
- AC-3: credenciales inválidas no autorizan acceso y muestran un mensaje.
- AC-4: cerrar sesión vuelve a acceso y bloquea las pantallas protegidas.

## Casos relacionados

P-01, P-02, P-03, P-05.
