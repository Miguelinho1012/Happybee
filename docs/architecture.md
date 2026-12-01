# Arquitectura de HappyBee

**Versión:** 0.1.0 · **Estado:** Diseño inicial

## Resumen

Aplicación Android en Flutter con presentación Material 3 y servicios administrados por Firebase. El cliente solo accede a documentos y archivos propios; la autorización se aplica en Firebase Security Rules además de proteger las rutas de la interfaz.

## Capas

1. **Presentación:** pantallas de acceso, panel, perfil, guía de cepillado e historial. Widgets muestran estado de carga, datos, errores y validación.
2. **Estado y casos de uso:** coordinan sesión activa, temporizador, zona actual y cierre idempotente. Mantener estado mínimo y explicable para la defensa.
3. **Repositorios/servicios:** encapsulan Firebase Auth, Firestore, Storage y cámara para que la UI no construya rutas de base de datos directamente.
4. **Plataforma:** Android, permisos y cámara física.

## Estructura Flutter propuesta

```text
lib/
  main.dart
  firebase_options.dart       # generado por FlutterFire
  app.dart
  core/
    theme/
    widgets/
  features/
    auth/
      auth_service.dart
      auth_gate.dart
      login_screen.dart
      register_screen.dart
    child_profile/
      child_model.dart
      child_repository.dart
      child_profile_screen.dart
    brushing/
      brushing_session_model.dart
      brushing_repository.dart
      brushing_controller.dart
      brushing_screen.dart
      camera_evidence_service.dart
    history/
      dashboard_screen.dart
      history_screen.dart
```

## Flujo de navegación

`main.dart` inicializa Firebase → `AuthGate` observa Firebase Auth → acceso/registro si no hay usuario → panel si está autenticado → perfil / cepillado / historial.

## Decisiones

- Firebase Auth es la fuente del estado de acceso.
- Firestore es persistencia para perfil y sesiones.
- Storage guarda archivos; Firestore almacena solo la ruta privada y estado de evidencia.
- La captura es un servicio opcional acoplado a una sesión activa; el guardado de sesión no depende del éxito de cámara.
- Generar un ID de documento de sesión al comenzar y escribir el resultado en ese mismo documento al finalizar, para evitar duplicación por doble toque.
- La pantalla calcula tiempo desde `startedAt` con `Stopwatch` o marcas temporales, no contando solo las veces que se ejecuta un `Timer.periodic`.
- Se mantiene únicamente alcance Android. Las funciones excluidas en `requirements.md` no se implementan para esta entrega.

## Seguridad y privacidad

- UID autenticado se compara con el UID dueño del perfil/sesión en reglas.
- Storage usa rutas con UID como primer segmento y deniega acceso a otra persona.
- Nunca incluir service-account JSON, token, contraseña o keystore en Git.
- Usar nombres y fotografías ficticias/demostrativas.

## Riesgos principales

| Riesgo | Mitigación |
|---|---|
| SDK Android/Flutter aún no instalado | Instalar primero, ejecutar `flutter doctor -v` y resolver lo requerido para Android. |
| Cámara del emulador no demuestra cámara real | Probar cámara en teléfono físico por USB; usar emulador para UI. |
| Reglas Firebase abiertas o incompletas | Publicar reglas restrictivas y demostrar acceso autorizado/no autorizado. |
| La entrega es tres días después del inicio disponible, frente a un plan de 15 días | Priorizar auth, perfil, sesión, persistencia, reglas y paquete Android; dejar evidencia explícita de lo no alcanzado. |
| Consentimiento/uso de imagen de menor | Datos ficticios, aviso explícito, captura opcional y mínima, evitar fotos identificables. |
