# HU 4 — Recuperación de contraseña

## Flujo implementado

- `/forgot-password` valida y recorta el correo. La confirmación es neutral para cuentas existentes e inexistentes. Los fallos de red/servicio y límites permiten reintentar.
- `resetPasswordForEmail` recibe `redirectTo: window.location.origin + '/reset-password'`.
- Los correos nuevos se solicitan con un cliente de recuperación sin PKCE, sin persistencia ni inicio de sesión. Permite solicitar desde VS Code y abrir el correo en Chrome, sin compartir cookies o verificador entre navegadores. El inicio de sesión normal de la aplicación conserva PKCE.
- `/reset-password` valida los tokens del fragmento `type=recovery` mediante `setSession` y `getUser` de Supabase. Luego elimina las credenciales de la URL. No basta agregar `type=recovery` ni tener una sesión normal para habilitar el formulario.
- Se mantienen los enlaces PKCE anteriores: el cliente habitual los intercambia automáticamente una sola vez. Estos enlaces antiguos sí necesitan el navegador de origen. No hay un callback que duplique el intercambio.
- El aviso `PASSWORD_RECOVERY` se observa al crear el cliente, antes del montaje de React. Se corrigió una carrera reproducida en navegador: el código se intercambiaba correctamente, pero la página montada después perdía el evento y mostraba enlace inválido.
- La misma pestaña puede reanudar el formulario durante un máximo de 15 minutos, limitado además por la expiración de sesión observada. El contexto de interfaz en `sessionStorage` solo guarda usuario y vencimiento, nunca tokens: no es autorización ni prueba criptográfica. La sesión sigue gestionada por el SDK. Supabase valida la sesión y la actualización; se consulta `getUser` también antes de guardar.
- La contraseña exige al menos ocho caracteres, contenido distinto de espacios y confirmación idéntica. La política remota puede exigir más; sus rechazos se muestran sin dar éxito.
- Tras actualizar se limpian los campos y el contexto, y se ejecuta `signOut({ scope: 'local' })`. Si falla, se puede reintentar el cierre sin repetir el cambio de contraseña. El enlace a login solo se ofrece tras cerrar correctamente y hace una navegación completa para leer las cookies actuales.
- El middleware existente deja públicas ambas rutas y mantiene el filtro de login para usuarios autenticados. No fue necesario modificarlo.

## Configuración requerida en Supabase (no aplicada desde esta tarea)

En Authentication / URL Configuration:

| Entorno | Site URL | Redirect URL permitida |
| --- | --- | --- |
| Desarrollo por defecto | `http://localhost:3000` | `http://localhost:3000/reset-password` |
| Producción | `https://<dominio-real>` | `https://<dominio-real>/reset-password` |
| Preview u otro puerto | Origen concreto del entorno | `<origen-concreto>/reset-password` |

Los valores con `<...>` son ejemplos para sustituir, no URLs utilizables. Autorizar cada origen usado; `127.0.0.1` y `localhost` son distintos. Los correos nuevos permiten cambiar de navegador, pero el enlace debe apuntar a la instancia del proyecto que se está ejecutando. No cambiar la plantilla a un flujo `token_hash` sin adaptar y probar la aplicación. La plantilla estándar con ConfirmationURL es compatible; no hace falta una migración SQL.

Revisar la plantilla **Reset Password** y su enlace de confirmación, SMTP/remitente, entrega y spam, límites de envío, caducidad del enlace y política de contraseña. Los 15 minutos de contexto local no configuran la caducidad del token en Supabase.

## Verificación local

Ejecutar desde la raíz:

```text
node scripts/validar-recuperacion.cjs
npx tsc --noEmit
npm run lint
npm run build
```

El script ejecuta los componentes reales transpilados con TypeScript usando hooks y Auth simulados, sin red ni dependencias nuevas. Sus 19 casos comprueban formularios, respuestas neutrales, errores, recuperación anterior al montaje, rechazo de códigos no intercambiados, cierre, reintentos y concurrencia de envío.

El 18/11/2026 se probó además en Edge con React y el SDK de Supabase reales, interceptando únicamente las respuestas HTTP de Auth con cuentas ficticias. Primero se reprodujo el rechazo de un enlace PKCE ya intercambiado antes del montaje. Después pasaron: correo nuevo solicitado en un contexto y abierto en otro sin cookies/verificador, compatibilidad PKCE, StrictMode, recarga sin consumir el código dos veces, actualización única y cierre de sesión. Las herramientas auxiliares están en TEMP; no se instalaron dependencias en el proyecto ni se enviaron correos desde estas pruebas.

## Pruebas manuales pendientes

1. Solicitar correo de una cuenta de prueba y uno no registrado; comparar respuesta neutral y comprobar entrega real.
2. Solicitar un enlace nuevo desde VS Code y abrirlo en Chrome: esperar validación, cambiar contraseña y comprobar que solo después del cierre aparece login. Los correos enviados antes de esta corrección siguen ligados al navegador que los solicitó.
3. Iniciar sesión con la nueva contraseña; comprobar que la anterior falla. Confirmar que login no redirige prematuramente por cookies de recuperación.
4. Abrir enlace vencido, alterado y reutilizado, con y sin otra sesión abierta; no habilitar el formulario por una sesión normal. No registrar tokens ni enlaces completos en evidencias.
5. Probar un enlace PKCE antiguo sin su verificador: debe pedir otro enlace. Los correos nuevos deben funcionar en otro navegador. Probar recarga en la misma pestaña y contexto vencido.
6. Simular red caída al solicitar, actualizar y cerrar sesión; no confundir contraseña ya guardada con cierre pendiente. Tras pérdida de respuesta al actualizar, el resultado remoto puede ser incierto: comprobar con la cuenta de prueba.
7. Verificar diseño móvil/escritorio, teclado, lector de pantalla y navegador con almacenamiento restringido. Sin almacenamiento, el flujo actual funciona, pero recargar requiere otro enlace.

**Estado:** corregido y probado en navegador con SDK real y servidor Auth simulado; falta la confirmación del usuario con un correo nuevo de su Supabase. No hay migraciones ni cambios de configuración remota.

Referencia del formato de recuperación y actualización: https://supabase.com/docs/guides/auth/passwords
