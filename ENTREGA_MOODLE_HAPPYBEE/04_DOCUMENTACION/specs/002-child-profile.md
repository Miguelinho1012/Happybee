# Especificación 002: perfil infantil

**Versión:** 0.1.0 · **Estado:** Borrador · **Requisito:** RF-03

## Objetivo y actor

El apoderado autenticado crea, consulta y edita el perfil de al menos un niño o niña bajo su cuidado.

## Precondiciones y dependencias

- Sesión Firebase Authentication vigente.
- Acceso a Firestore y reglas publicadas.

## Flujo principal

1. El apoderado abre Perfil y elige crear o editar.
2. Ingresa nombre ficticio, edad entre 7 y 12 años y avatar opcional.
3. La aplicación valida los campos y guarda el documento con `apoderadoUid` igual al UID autenticado.
4. La pantalla vuelve a leer el documento desde Firestore y presenta los valores guardados.

## Flujos alternativos y errores

- Nombre vacío o edad fuera del intervalo: no guardar; explicar el campo que debe corregirse.
- Sin Internet o error de Firestore: informar el error y permitir reintentar.
- UID distinto en una operación: las reglas deben denegarla, aunque se intente desde código cliente.

## Reglas de negocio

- La edad es un entero entre 7 y 12.
- El dueño se obtiene de `FirebaseAuth.instance.currentUser.uid`; la interfaz no permite elegirlo.
- El MVP no recopila apellido, fecha de nacimiento, colegio, dirección ni otros datos personales innecesarios.

## Criterios de aceptación

- AC-1: crear un perfil guarda documento persistente asociado al UID.
- AC-2: la app puede leer y mostrar el perfil al reiniciarse.
- AC-3: editar nombre, edad o avatar permitido actualiza el documento.
- AC-4: otro UID no puede leer, crear en nombre de, ni modificar ese perfil.

## Casos relacionados

P-04, P-05, P-10.
