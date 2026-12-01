# Modelo de datos de HappyBee

**Versión:** 1.0.0 · **Estado:** Implementado; pendiente cerrar evidencia de pruebas.

## Cloud Firestore

Los datos infantiles y sus sesiones se organizan bajo el UID del apoderado autenticado.

```text
users/{uid}/children/{childId}
  apoderadoUid: string (= uid)
  name: string
  age: integer (7..12)
  avatarId: string
  createdAt: Timestamp
  updatedAt: Timestamp

users/{uid}/children/{childId}/sessions/{sessionId}
  apoderadoUid: string (= uid)
  childId: string
  startedAt: Timestamp
  endedAt: Timestamp
  durationSeconds: integer (0..120)
  status: "completada" | "incompleta"
  estadoEvidencia: "pendiente" | "disponible" | "sin_evidencia" | "fallida"
  evidenciaPath: string
  createdAt: Timestamp
```

`sessionId` se reserva al iniciar la sesión y se reutiliza al finalizar. Así un doble toque no crea dos documentos para la misma rutina. El historial consulta la subcolección `sessions`, ordenada desde la más reciente.

## Cloud Storage

```text
users/{uid}/children/{childId}/sessions/{sessionId}/evidence.jpg
```

La aplicación sube el archivo como `image/jpeg`, con límite de 5 MB. Las reglas exigen que el usuario autenticado coincida con el UID de la ruta. Firestore guarda `evidenciaPath`, no una URL pública.

En el proyecto local se configuró Storage Emulator. Su interfaz permite elegir el bucket `happybee-de09e.firebasestorage.app`, que es el valor indicado por `lib/firebase_options.dart`. Los archivos vistos en Emulator Suite son locales al emulador; no implican que se hayan subido al servicio de producción.

## Reglas de propiedad

- Firestore permite leer y modificar únicamente perfiles y sesiones dentro de `users/{uid}` del usuario autenticado.
- Los perfiles validan edad, nombre, UID propietario y campos permitidos.
- Las sesiones validan UID, perfil, duración, estado y campos permitidos.
- Storage restringe operaciones a la carpeta del UID autenticado, acepta JPEG y aplica el límite de tamaño.
- Las reglas ejecutables están en `firestore.rules` y `storage.rules`.

