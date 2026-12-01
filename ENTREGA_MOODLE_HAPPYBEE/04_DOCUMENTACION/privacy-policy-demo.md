# Política de privacidad · HappyBee (demo académica)

**Versión:** 1.0 · **Fecha:** 01-12-2026

HappyBee es un MVP académico en desarrollo. Esta política describe la demostración del proyecto; no es una política lista para un lanzamiento público. Antes de publicar la app, reemplaza los campos de contacto y confirma el tratamiento real de datos.

## Datos utilizados en la demostración
- Correo de la cuenta del apoderado, gestionado por Firebase Authentication. La app no guarda la contraseña en sus documentos de Firestore.
- Nombre ficticio y edad del perfil infantil.
- Fecha/hora, duración, estado de la sesión y perfil asociado.
- Una fotografía JPEG opcional si el apoderado acepta el aviso y el permiso de cámara durante una sesión activa.

## Para qué se usan
Los datos permiten iniciar sesión, mostrar perfiles, guiar la rutina y presentar el historial de sesiones. La foto es opcional y se usa como evidencia de demostración. No se deben ingresar datos reales ni fotografías de menores para las pruebas de clase.

## Almacenamiento y límites de la prueba
Authentication, Firestore y Storage se probaron con Firebase Local Emulator Suite en el equipo de desarrollo. El APK release usa la configuración Firebase del proyecto para la autenticación y el resto de servicios; la carga a Firebase Storage de producción no se verificó. Por eso esta demo no debe usarse para recopilar información real ni presentarse como un servicio de nube listo para público.

Los datos del emulador permanecen en los archivos locales de prueba hasta que el estudiante los elimine o reinicie el entorno. La conservación y eliminación en cualquier servicio de producción deben definirse antes de publicar.

## Acceso y seguridad
La cuenta del apoderado debe acceder únicamente a sus perfiles y sesiones, de acuerdo con las reglas de Firebase del proyecto. La prueba de acceso cruzado entre dos cuentas está pendiente de documentar; no se afirma aquí que haya sido validada.

## Contacto y solicitudes
Contacto del responsable del proyecto: **[completar correo de contacto]**. Para la demostración, el estudiante puede eliminar los datos de prueba del entorno local. Para una versión pública, se deberá indicar un canal válido y un procedimiento de eliminación de datos.

## Uso de esta política
Este documento es un borrador de clase. No distribuir la app ni recopilar datos reales basándose únicamente en esta política.
