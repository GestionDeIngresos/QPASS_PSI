# Manual Técnico de QPass

QPass — Gestión de ingresos y accesos a eventos. Manual técnico. Fecha de corte: 23/11/2026.

Documento de entrega del sistema publicado en https://qpass-psi.vercel.app. Copia editable: docs/Manual_Tecnico_QPass.docx. El contenido del manual se incorpora al README del repositorio. Código de aplicación integrado en Main: commit 07bcd9b. El enlace público del video se añadirá cuando el equipo lo publique en YouTube.

## Integrantes - Roles

Alan Gael Herbas Robles — Team Leader.

Cristhian Rafael Bullain Giovani — BD Master.

Cesar Antonio Aliaga Luizaga — Git Master.

Jhonatan Antonio Aguilar Zambrana — QA.

Estas son responsabilidades del equipo de desarrollo y no equivalen a los permisos de las cuentas del sistema.

## Introducción:

Este manual describe la estructura, instalación, operación técnica y mantenimiento de QPass. La aplicación integra autenticación, venta de entradas, identificación mediante QR, control de acceso y gestión de puntos en eventos. Está orientado al equipo de desarrollo y a la evaluación académica.

La entrega utiliza un sitio web desplegado y servicios administrados; el usuario final accede mediante navegador. Las pruebas automáticas realizadas se distinguen del ensayo manual integral de la defensa, aún pendiente por decisión del equipo.

## Descripción / objetivo del proyecto:

Objetivo general: centralizar los procesos de compra, acceso y consumo de un evento, con permisos diferenciados y trazabilidad de operaciones.

Objetivos específicos: publicar y clasificar eventos; emitir entradas digitales y manillas; controlar cupos; administrar solicitudes de eventos; registrar recargas, consumos y devoluciones de puntos; ofrecer historiales, reportes y paneles según el rol.

Alcance actual: ocho roles operativos. Solo cliente compra entradas y consulta Mis Compras. Organizador solicita y administra sus eventos. Admin configura usuarios y eventos. Recargador, supervisor, devolución, negocio y ayudante operan en sus paneles y dentro de las asignaciones autorizadas.

Límites de la demostración: la validación de un comprobante de pago compara información del documento con el destinatario y el importe esperado; no consulta una API bancaria ni confirma la liquidación. Las devoluciones registran operaciones y evidencias; no ejecutan transferencias automáticas. No se usan fotos de perfil ni identificación pública de propietarios por QR.

## Link al Video ilustrativo en YouTube (de 2 a 5 minutos máximo)

Video ilustrativo: VIDEO_DEMOSTRACION_QPASS.mp4, guardado en la carpeta local de contexto para su publicación por el equipo. [PENDIENTE: enlace público de YouTube].

Video MP4 de 4 minutos y 28 segundos, resolución 1600 × 900, con rótulos explicativos en español y sin narración. El recorrido muestra inicio de sesión y los ocho roles; incluye una entrada gratuita, una recarga de un punto de demostración y una venta de cinco puntos. No constituye una grabación de aceptación exhaustiva de las 63 historias de usuario ni una prueba de transferencia bancaria. El archivo y su guía de escenas se entregan separados del repositorio.

## Listado de los Requisitos Funcionales del Sistema

HU 1: Como visitante, quiero ver la Landing principal (quiénes somos, carrusel de eventos, FAQ) para conocer la plataforma. – Prioridad Alta

HU 2: Como visitante, quiero registrarme con nombre, correo y contraseña para poder comprar entradas. – Prioridad Alta

HU 3: Como usuario, quiero iniciar sesión con mis credenciales para acceder a mi cuenta. - Prioridad Alta

HU 4: Como usuario, quiero recuperar mi contraseña mediante un enlace al correo. - Prioridad Media

HU 5: Como usuario, quiero editar mi perfil y cerrar sesión. - Prioridad Media

HU 6: Como cliente, quiero buscar eventos por nombre, clasificación o fecha. - Prioridad Alta

HU 7: Como cliente, quiero ver el detalle de un evento (descripción, fecha, ubicación, tickets disponibles). – Prioridad Alta

HU 8: Como cliente, quiero comprar una entrada para mí eligiendo tipo y cantidad de tickets. - Prioridad Alta

HU 9: Como cliente, quiero comprar una entrada para otra persona ingresando su correo. - Prioridad Media

HU 10: Como cliente, quiero ver el resumen de costos (subtotal, cargos, total) antes de pagar. - Prioridad Alta

HU 11: Como cliente, quiero recibir confirmación de mi compra con comprobante. - Prioridad Alta

HU 12: Como cliente, quiero ver mis compras (próximas/historial) y el QR de cada entrada. – Prioridad Alta

HU 13: Como cliente, quiero descargar mi entrada (QR) en PDF. - Prioridad Media

HU 14: Como cliente, quiero reportar un problema con una entrada comprada. - Prioridad Media

HU 15: Como cliente, quiero escanear un código QR de un ticket físico extraviado para identificar a qué usuario pertenece. – Prioridad Baja

HU 16: Como cliente, quiero ver mi saldo de puntos restante por cada evento en el que participé. – Prioridad Media

HU 17: Como cliente, quiero solicitar el reclamo de mi saldo de puntos no utilizado subiendo el QR de mi cuenta bancaria, dentro del plazo permitido tras finalizar el evento. – Prioridad Media

HU 18: Como cliente, quiero solicitar permiso para crear un evento. - Prioridad Media

HU 19: Como cliente, quiero ver el estado de mis solicitudes (en revisión/aprobada). - Prioridad Media

HU 20: Como cliente con solicitud aprobada, quiero crear/editar mi evento (título, foto, ubicación, fecha, descripción). – Prioridad Media

HU 21: Como cliente organizador, quiero ver y gestionar mi lista de eventos. – Prioridad Baja

HU 22: Como cliente organizador, quiero definir los tipos de ticket de mi evento (nombre, precio, cantidad disponible, límite por usuario, descripción) y elegir el tipo de acceso del evento (QR Digital o QR Físico/Manilla), dentro del mismo flujo de creación. – Prioridad Media

HU 23: Como cliente organizador, quiero ver un mini-dashboard de mi evento (usuarios registrados, entradas vendidas, ingresos totales) para monitorear su desempeño. – Prioridad Baja

HU 24: Como admin, quiero ver un dashboard global (ventas, ingresos, usuarios, eventos activos, historial). – Prioridad Alta

HU 25: Como admin, quiero elegir qué eventos aparecen en el carrusel público y editar su información completa. - Prioridad Alta

HU 26: Como admin, quiero gestionar usuarios (ver, editar rol, eliminar). - Prioridad Alta

HU 27: Como admin, quiero crear/modificar categorías de tickets por evento (precio, cupo, límite por usuario). - Prioridad Alta

HU 28: Como admin, quiero subir y asociar el mapa del lugar a un evento. - Prioridad Media

HU 29: Como admin, quiero revisar y solucionar reportes enviados por usuarios. - Prioridad Media

HU 30: Como admin, quiero revisar las solicitudes de creación de evento entrantes y aceptarlas o denegarlas. – Prioridad Alta

HU 31: Como admin, quiero completar la configuración de un evento solicitado y aprobado (información, ubicación, tickets con su tipo de acceso, cronograma) antes de publicarlo. – Prioridad Alta

HU 32: Como admin, quiero generar e imprimir códigos QR en lote para entradas físicas (manillas), para eventos que lo requieran. – Prioridad Media

HU 33: Como admin, quiero vincular un QR físico impreso con el carnet de identidad de un usuario, mediante escaneo o foto. – Prioridad Media

HU 34: Como admin, quiero asignar un evento específico a cada usuario de staff (recargador, supervisor, devolución, ayudante, negocio) al crear o editar su cuenta. – Prioridad Alta

HU 35: Como admin, quiero crear y gestionar categorías de eventos (nombre, descripción, estado), para clasificar los eventos de la plataforma. – Prioridad Media

HU 36: Como recargador, quiero escanear el QR de un asistente para identificarlo. - Prioridad Alta

HU 37: Como recargador, quiero registrar una recarga de saldo a un usuario. - Prioridad Alta

HU 38: Como recargador, quiero ver mi historial de recargas. - Prioridad Alta

HU 39: Como recargador, quiero editar o reportar un error en una recarga. - Prioridad Media

HU 40: Como recargador, quiero ver estado de mis reportes (pendiente/solucionado). – Prioridad Media

HU 41: Como supervisor, quiero escanear el QR de un asistente para verificar su entrada. – Prioridad Alta

HU 42: Como supervisor, quiero confirmar o denegar el acceso del asistente (con foto del momento). - Prioridad Alta

HU 43: Como supervisor, quiero ver el historial de accesos otorgados/negados. - Prioridad Alta

HU 44: Como supervisor, quiero editar o eliminar un registro de acceso erróneo. – Prioridad Media

HU 45: Como supervisor, quiero reportar un error en un registro de acceso para que el admin lo revise. – Prioridad Media

HU 46: Como encargado de devoluciones, quiero escanear el QR del cliente para validar su identidad. - Prioridad Alta

HU 47: Como encargado de devoluciones, quiero ver el saldo de puntos disponible del cliente antes de procesar la devolución. - Prioridad Alta

HU 48: Como encargado de devoluciones, quiero registrar la devolución subiendo comprobante y foto del usuario. - Prioridad Alta

HU 49: Como encargado de devoluciones, quiero ver el historial de devoluciones procesadas. - Prioridad Media

HU 50: Como encargado de devoluciones, quiero ver las solicitudes de devolución virtual de puntos generadas por clientes tras finalizar un evento. – Prioridad Media

HU 51: Como encargado de devoluciones, quiero ver el QR bancario del solicitante y aceptar la solicitud para procesar la devolución de sus puntos. – Prioridad Media

HU 52: Como usuario de negocio, quiero ver un dashboard con mis negocios, productos, ayudantes y ventas del mes. – Prioridad Alta

HU 53: Como usuario de negocio, quiero crear uno o varios negocios. – Prioridad Alta

HU 54: Como usuario de negocio, quiero gestionar (editar/eliminar) mis negocios. - Prioridad Media

HU 55: Como usuario de negocio, quiero agregar productos a un negocio. - Prioridad Alta

HU 56: Como usuario de negocio, quiero gestionar el catálogo de productos. - Prioridad Media

HU 57: Como usuario de negocio, quiero registrar ayudantes y asignarlos a un negocio. - Prioridad Alta

HU 58: Como usuario de negocio, quiero gestionar (editar/desactivar) mis ayudantes. - Prioridad Media

HU 59: Como ayudante, quiero ver mi dashboard de ventas del día y del mes. - Prioridad Media

HU 60: Como ayudante, quiero seleccionar productos y armar un carrito de venta. – Prioridad Alta

HU 61: Como ayudante, quiero escanear el QR del cliente para cobrar desde su saldo. - Prioridad Alta

HU 62: Como ayudante, quiero ver la confirmación/comprobante de la venta. – Prioridad Alta

HU 63: Como ayudante, quiero consultar mi historial de ventas. - Prioridad Media

Ajustes acordados respecto del backlog original: HU 15 se restringe al organizador, que identifica nombre completo y correo del propietario de un QR exclusivamente dentro de sus propios eventos. La cuenta de organizador se solicita por correo al administrador, quien asigna el rol; las solicitudes internas son para crear eventos. admin@qpass.app es una dirección ilustrativa sin buzón creado. Los perfiles no incluyen fotografía.

## Arquitectura del software: Explicación de la estructura y organización del software, incluyendo los componentes principales, las interacciones entre ellos y los patrones de diseño utilizados.

Arquitectura: aplicación web modular de Next.js con App Router. El navegador renderiza interfaces React y ejecuta captura QR, selección de archivos y acciones interactivas. Los Server Components consultan datos y sesión; las Server Actions validan mutaciones. Supabase proporciona Auth, PostgreSQL, RPC, políticas RLS y Storage. Vercel ejecuta la aplicación y sus funciones Node.js por HTTPS.

Estructura: app/ contiene rutas, layouts, actions y Route Handlers; components/ reúne interfaz por módulo; lib/auth/ centraliza sesión y permisos; lib/supabase/ crea clientes de navegador, servidor y administración; lib/eventos/, compras/, saldos/, pagos/, archivos/ y organizador/ agrupan la lógica; types/ contiene contratos TypeScript; supabase/ contiene el historial de scripts; database/ contiene la instalación consolidada actual y ejemplos; scripts/ contiene verificaciones.

Interacción principal: navegador → servidor Next.js → Supabase Auth y API/RPC PostgreSQL → respuesta validada → revalidación de vistas. Las operaciones de saldo y stock se resuelven en transacciones PostgreSQL con controles de concurrencia y claves de idempotencia; el navegador no decide precios ni actor autorizado.

Patrones utilizados: separación de interfaz y lógica de dominio; adaptadores de acceso a Supabase; DTO para respuestas sin datos innecesarios; validación de permisos en servidor y base de datos; composición de componentes; caché de sesión limitada a la petición mediante React cache; operaciones idempotentes para reintentos.

Los archivos privados se cargan mediante permisos de subida firmados. El servidor comprueba ruta, propietario, tipo, tamaño y hash antes de utilizarlos. El OCR de comprobantes usa Tesseract en español; PDF.js y canvas permiten leer y rasterizar PDFs. No hay un servidor Express ni una API independiente que deba desplegarse por separado.

middleware.ts filtra rutas y renueva cookies. Antes de redirigir desde login comprueba el usuario en Auth, además de la firma del JWT, para evitar aceptar una sesión revocada. Los layouts y acciones vuelven a verificar rol y cuenta activa.

## Base de datos

Motor real: PostgreSQL 17.11 administrado por Supabase. El esquema public contiene 32 tablas, 91 funciones y 68 relaciones de clave foránea. Se conservan 48 políticas entre public y Storage. Auth y Storage son esquemas administrados adicionales; no se sustituyen por una tabla local de contraseñas.

Núcleos: usuarios, eventos, tipos_ticket, compras y entradas; asignaciones_staff y solicitudes_organizador; lotes_qr_fisico y vinculos_qr_fisico; saldos_puntos, recargas, devoluciones, solicitudes_devolucion y devb_movimientos; negocios, productos, ayudantes, ventas y venta_items; tablas de reportes, auditoría y reservas de pago.

Restricciones relevantes: un evento asignado por usuario de staff; un ayudante puede tener varios negocios del mismo evento; puntos reservados no se pueden consumir; la devolución virtual exige evento finalizado, saldo y plazo configurado; las acciones requieren cuenta activa y rol autorizado.

## Diagrama completo y actual

Diagrama completo del esquema actual: docs/diagramas/base-datos.svg (vectorial ampliable), base-datos.png y base-datos.mmd. Incluye las 32 tablas, todos sus campos y las 68 claves foráneas declaradas. Las flechas van de la tabla dependiente a la referida. Los esquemas internos de Auth y Storage se administran en Supabase.

![Diagrama de base de datos](docs/diagramas/base-datos.svg)

## En el GIT una carpeta con la base de datos con script de generación e inserción de datos de ejemplo utilizados

database/01_esquema_actual.sql: crea tablas, enums, secuencias, restricciones, índices, funciones, triggers, RLS, permisos y cinco buckets en un proyecto Supabase nuevo. Rechaza bases con tablas públicas existentes.

database/02_datos_ejemplo.sql.template: datos ficticios usados para la demostración, con identificadores parametrizados. No ejecutar sin preparación. database/preparar-ejemplos.cjs crea ocho cuentas confirmadas en una réplica vacía, sube quince archivos de ejemplo y genera database/.local/02_datos_ejemplo.sql para ejecutar en el SQL Editor de esa réplica.

El preparador rechaza el proyecto publicado y cualquier Auth o tabla de negocio ya poblados. No contiene claves privadas ni hashes. Los ejemplos incluyen fotos reales de ambiente, 13 eventos, cuatro negocios, veinte productos y movimientos legibles; no acreditan transferencias bancarias.

Los scripts históricos de supabase/ se mantienen como registro de evolución. En una instalación nueva se utiliza el consolidado; no ejecutar después todas las migraciones históricas, porque duplicaría objetos.

## Script simple (copiado y pegado en este documento)

Consulta simple de comprobación (solo lectura):

SELECT u.rol, count(*) AS cuentas FROM public.usuarios u GROUP BY u.rol ORDER BY u.rol;

SELECT e.id, e.titulo, e.estado, count(t.id) AS tipos_ticket FROM public.eventos e LEFT JOIN public.tipos_ticket t ON t.evento_id=e.id GROUP BY e.id,e.titulo,e.estado ORDER BY e.id;

SELECT clave, valor FROM public.devc_parametros WHERE clave='plazo_devolucion_horas';

El resultado esperado tras instalar los ejemplos es una cuenta por rol y un plazo de devolución de 48 horas. El script completo de generación e inserción se entrega en database/, para evitar truncarlo dentro del documento.

## Listado de Roles más sus credenciales de todos los Admin / Users del sistema

QPASS - CUENTAS Y DATOS PRECARGADOS
Actualizado: 2026-11-23T16:17:05.907Z
Sitio: https://qpass-psi.vercel.app

Todas las cuentas usan la contraseña: 12345678
admin: admin1@gmail.com — Andrés Gabriel Molina Rojas
cliente: cliente1@gmail.com — Valeria Camila Rojas Méndez
organizador: organizador1@gmail.com — Diego Fernando Arce Salinas
recargador: recargador1@gmail.com — Lucía Fernanda Vargas Ríos
supervisor: supervisor1@gmail.com — Gabriel Andrés Quispe Torres
devolucion: devolucion1@gmail.com — Mariana Belén Vega Rojas
negocio: negocio1@gmail.com — Sebastián Alejandro Mendoza Paz
ayudante: ayudante1@gmail.com — Nicolás Daniel Flores Roca

Son credenciales académicas de demostración, no accesos de propietario a Vercel, Supabase o PostgreSQL. Las claves administrativas se suministran al responsable por un canal privado y nunca se incorporan a Git, README o este manual.

## Requisitos del sistema:

Los siguientes valores son una referencia de uso y desarrollo, no mínimos certificados por una prueba de carga exhaustiva. Las cámaras y el acceso a internet son necesarios para los flujos que los utilizan.

## Requerimientos de Hardware (mínimo): (cliente)

Cliente recomendado: procesador de dos núcleos, 4 GB de RAM y pantalla de 360 px de ancho o superior. Cámara para escanear QR y tomar evidencias; almacenamiento local suficiente para archivos e impresión/descarga de PDF. Un lector de QR externo que escriba texto puede utilizarse donde exista entrada manual.

## Requerimientos de Software: (cliente)

Navegador actualizado Chrome, Edge, Firefox o Safari con JavaScript, cookies y almacenamiento de sesión habilitados. Acceso HTTPS y permisos de cámara. Un visor de PDF y una aplicación bancaria externa para las pruebas de pago reales. No requiere instalar Node.js en el dispositivo del usuario.

## Requerimientos de Hardware (server/ hosting/BD)

Producción administrada en Vercel y Supabase; no hay un servidor físico propio ni acceso root del proyecto. El equipo de compilación observado en Vercel utiliza 2 vCPU y 8 GB de RAM; este dato describe la compilación, no la memoria garantizada de cada petición. Para desarrollo: 8 GB de RAM, dos o más núcleos y varios GB libres para dependencias; OCR/PDF puede requerir más recursos.

## Requerimientos de Software (server/ hosting/BD)

Desarrollo/servidor: Node.js 24.x y npm; Git; Next.js 16.4.6 y React 19.2.8. Supabase administrado con PostgreSQL 17.11, Auth, Data API/RPC y Storage. El entorno de OCR requiere compatibilidad con módulos nativos Linux al desplegar. La solución actual no necesita Docker.

## Instalación y configuración: Instrucciones detalladas sobre cómo instalar el software, configurar los componentes necesarios y establecer la conexión con otros sistemas o bases de datos +credenciales de acceso al host si es requerido

1. Clonar: git clone https://github.com/GestionDeIngresos/QPASS_PSI.git

2. Entrar en QPASS_PSI y seleccionar la rama: git switch Main. Instalar Node.js 24.x; comprobar node --version y npm --version.

3. Instalar dependencias exactamente desde el lockfile: npm ci.

4. Copiar .env.example a .env.local y sustituir la URL del proyecto, la clave publishable y la clave secret. En Windows PowerShell puede usarse Copy-Item .env.example .env.local. No cambiar los nombres de las variables por el tipo nuevo de clave: el código mantiene ANON_KEY y SERVICE_ROLE_KEY por compatibilidad.

5. Configurar NEXT_PUBLIC_SUPABASE_URL, NEXT_PUBLIC_SUPABASE_ANON_KEY, SUPABASE_SERVICE_ROLE_KEY, QPASS_COMERCIO_REAL=true y NEXT_PUBLIC_USE_MOCK_COMPRAS=false. La clave secret solo se lee en servidor; no debe tener prefijo NEXT_PUBLIC_.

6. Para usar la base publicada, el propietario facilita las variables por un canal privado. No ejecutar scripts de instalación sobre esa base. Para una réplica nueva, seguir los pasos de base de datos del apartado de hosting.

7. Configurar Auth: Site URL y Redirect URLs deben incluir el origen correcto y /reset-password; conservar http://localhost:3000/reset-password para desarrollo. La plantilla de correo debe conservar el enlace de confirmación compatible con Supabase.

8. Ejecutar npm run dev y abrir http://localhost:3000. Para producción local: npm run build y después npm run start. Detener el proceso con Ctrl+C.

9. Verificar node node_modules/typescript/bin/tsc --noEmit y npm run lint. Los scripts de scripts/ incluyen pruebas aisladas; algunos requieren una configuración adicional y pueden consultar una base remota: revisar su encabezado antes de ejecutarlos.

## PROCEDIMIENTO DE HOSTEADO / HOSTING (configuración)

El alojamiento vigente conserva la misma URL entre despliegues. Subir código a Git y publicar en Vercel son operaciones distintas: la instalación actual se publicó mediante CLI; el despliegue automático por push no está configurado.

## Sitio Web.

Sitio: https://qpass-psi.vercel.app. Proveedor: Vercel, plan Hobby. Framework Next.js; directorio raíz del repositorio; instalación npm ci; compilación npm run build; Node 24.x. vercel.json registra la configuración del proyecto.

El repositorio no se exporta como HTML estático: hay sesión, Server Actions, rutas de servidor y OCR que requieren ejecución Node.js.

## B.D.

Supabase mantiene PostgreSQL, Auth y Storage. Hay cinco buckets: eventos (público), accesos, devoluciones, devb-evidencias y comprobantes-pago (privados). Las evidencias se consultan con URL firmada y permisos de rol. No se incluyen en Git objetos de usuarios anteriores ni copias privadas de la base.

## API / servicios Web

La API de negocio se implementa mediante Server Actions autenticadas y funciones RPC PostgreSQL. /api/pagos/qr devuelve la imagen bancaria solo al cliente activo y verifica su vigencia. Supabase Data API/RPC y Storage se consumen con el SDK oficial; Auth verifica correo/contraseña y emite sesiones. No se despliega una API Express adicional.

## Otros (firebase, etc.)

Firebase no se utiliza. El correo de recuperación lo envía Supabase según la configuración del proyecto. El enlace mailto de solicitud de organizador abre el programa de correo del usuario. Tesseract, PDF.js, canvas y sharp son bibliotecas ejecutadas por la aplicación, no proveedores externos de reconocimiento.

## Listado DETALLADO paso a paso de la puesta en marcha en hosting, tanto para el sitio Web, API, B.D., etc.etc. (incluir scripts BD, Credenciales de acceso server, root BD, Admin, users clientes etc.)

A. INSTALACIÓN DE UNA RÉPLICA DE BASE DE DATOS

1. Crear un proyecto Supabase nuevo desde la cuenta responsable. Guardar la contraseña PostgreSQL y las claves en un gestor privado. No compartir root, token CLI ni claves secret en la entrega pública.

2. Abrir SQL Editor como propietario y ejecutar database/01_esquema_actual.sql completo. Este paso presupone los esquemas administrados auth y storage de Supabase y exige una base public vacía.

3. Copiar .env.example a un archivo local de la réplica y completar sus claves. El archivo debe quedar ignorado por Git. Ejecutar node database/preparar-ejemplos.cjs .env.demo.local. El script rechaza el host publicado; leer su mensaje si una ejecución parcial exige retirar cuentas temporales de la réplica.

4. En SQL Editor del mismo proyecto nuevo, ejecutar database/.local/02_datos_ejemplo.sql generado. Es una transacción con comprobaciones; no ejecutar el archivo .template. Las cuentas ya creadas se enlazan por sus UUID reales.

5. Ejecutar las consultas simples del manual; comprobar ocho usuarios, 13 eventos, 20 productos y cinco buckets. Revisar el diagrama y los permisos con cuentas de distintos roles.

B. PUBLICACIÓN DE WEB Y API EN VERCEL

6. Iniciar sesión en Vercel con la cuenta autorizada. Instalar/usarla CLI: npx vercel login. Ejecutar npx vercel desde la raíz y vincular el proyecto qpass-psi si se publica sobre el sitio existente; para una réplica, crear otro proyecto deliberadamente.

7. En Settings → Environment Variables registrar las cinco variables indicadas, separadas por Production y Preview. Las variables públicas se incorporan al build; redeplegar si cambian. No subir .env.local.

8. Comprobar .vercelignore: excluye contexto, credenciales locales, .git, dependencias, salidas de build y archivos ajenos al despliegue. docs/, database/ y los SQL de supabase/ son documentación e instalación, no datos que el runtime deba cargar.

9. Publicar con npx vercel --prod. Esperar estado Ready y comprobar que el alias https://qpass-psi.vercel.app apunta al nuevo despliegue. En una réplica usar su dominio real.

10. En Supabase → Authentication → URL Configuration establecer Site URL con el dominio publicado y añadir su /reset-password a Redirect URLs. Mantener los orígenes locales utilizados y verificar correo real.

11. Ensayar login, recarga de página con sesión, separación por roles, fotos, compra gratuita, archivos privados, QR y recuperación desde otro navegador. Permitir cámara en HTTPS. Consultar logs de Vercel y Supabase ante errores; no registrar tokens ni comprobantes completos.

12. Actualizaciones: git pull origin Main; npm ci si cambió el lockfile; aplicar únicamente migraciones nuevas revisadas si cambió la base; desplegar de nuevo en el mismo proyecto Vercel. Conservar respaldo previo a cambios destructivos. No reinicializar ni recargar los ejemplos para actualizar código.

C. DATOS DE ENSAYO Y TIEMPOS

13. Supervisor, recargador, negocio y ayudante están asignados al evento 8, que termina el 24/11/2026 a las 00:12 de Bolivia. Devolución está asignada al evento 10, con plazo hasta el 25/11/2026 a las 10:12. Ajustar fechas autorizadamente si se practica otro día; el reloj del servidor decide vigencias.

14. El QR bancario de prueba vence el 25/11/2026 a las 00:00 de Bolivia. Para usarlo después, sustituir assets/pagos/qr-bancario.jpeg por un QR vigente y actualizar titular, banco, cuenta y vencimiento en lib/pagos/config.ts. Volver a desplegar y comprobar importe/destinatario. No simular una confirmación bancaria.

15. Estado de comprobaciones: esquema y carga de ejemplos reconstruidos en PostgreSQL local en memoria; ocho accesos y 23 vistas comprobados sobre el host; archivos públicos y privados verificados; prueba de sesión revocada y cinco recorridos de navegación superados. La aceptación manual completa, cámara real y ensayo de defensa quedan pendientes del equipo.

## GIT :

Repositorio: https://github.com/GestionDeIngresos/QPASS_PSI. Rama principal real: Main (M mayúscula). Las órdenes deben respetar ese nombre.

## Versión final entregada del proyecto, integrada en la RAMA MAIN

La versión integrada de la aplicación está en Main e incorpora las entregas del equipo, pagos QR con comprobante, permisos, interfaz y hosting. El commit 07bcd9b identifica la integración funcional y los commits posteriores mantienen las correcciones y documentación de entrega.

## Entrega compilados ejecutables

QPass es una aplicación web, por lo que no se entrega un .exe o APK. La salida compilada se genera con npm run build en .next y se ejecuta con npm run start; en Vercel se distribuye como despliegue web. El código y el lockfile permiten reproducir el build. node_modules y .next se excluyen de Git.

## Ramas Actualizada por cada Developer

Las entregas de desarrollo se integraron en Main. El Git Master coordina la sincronización de las ramas personales; al preparar este manual se verifica la rama principal contra origin/Main. Las ramas personales no se cambian ni se sincronizan automáticamente como parte de la documentación.

## Dockerizado Del Backend y FrontEnd, Base de Datos

No se implementó Docker. La solución elegida y utilizada para la entrega es Next.js alojado en Vercel y Supabase administrado para PostgreSQL, autenticación y archivos. La rúbrica permite esta modalidad de alojamiento.

## Proceso de dokerizado, Configuración

No aplica un proceso de dockerizado en la entrega actual. No se distribuyen Dockerfile, archivo compose ni imágenes propias. La configuración reproducible se encuentra en package-lock.json, .env.example, vercel.json y database/. No es necesario instalar Docker para acceder al sitio ni para ejecutar el desarrollo conectado a Supabase.

## Como hacer Correr, Acceso credenciales:

Puesta en marcha: npm ci → configurar .env.local → npm run build → npm run start. En producción basta abrir https://qpass-psi.vercel.app. Las cuentas de aplicación se indican en el apartado de roles y credenciales; las claves de infraestructura se configuran de forma privada.

## base datos

La base de datos no se dockeriza: se utiliza PostgreSQL 17.11 de Supabase, junto con sus servicios de Auth y Storage. Para otra instalación se crea un proyecto Supabase nuevo y se aplican database/01_esquema_actual.sql y los ejemplos parametrizados según el procedimiento del manual.

## Roles Admin, User, etc

En cualquier instalación, las cuentas de aplicación se obtienen del apartado de roles; para el host actual todas las cuentas de prueba usan 12345678. Los secretos del proveedor y la contraseña PostgreSQL son accesos técnicos distintos y permanecen privados.

## Base de datos con datos válidos y legibles.

El host contiene personas, negocios, eventos y movimientos ficticios comprensibles, y fotografías reales de ambiente. Hay una cuenta por cada uno de los ocho roles. Las pruebas de regalo de entradas requieren un segundo cliente, que puede registrarse desde la aplicación. No se atribuyen operaciones de demostración a personas reales.

## Personalización y configuración: Información sobre cómo personalizar y configurar el software según las necesidades del usuario, incluyendo opciones de configuración, parámetros y variables.

Identidad visual: app/globals.css define colores, fondo, tipografía y utilidades; components/ agrupa elementos compartidos y módulos. Se usa Poppins y una gama oscura con acentos rosa/cian. Las confirmaciones son modales propios de la interfaz.

Operación: Admin gestiona usuarios/roles/estado, categorías, tickets, mapas, solicitudes y visibilidad del carrusel. Organizador configura eventos propios. Las asignaciones de staff y pertenencia de ayudantes limitan los paneles; no basta ocultar un enlace.

Parámetros: devc_parametros.plazo_devolucion_horas=48; devb_conversion define equivalencia por evento (ejemplos: 1 Bs por punto). El flag QPASS_COMERCIO_REAL activa persistencia de comercio en base de datos y no equivale a una integración bancaria. NEXT_PUBLIC_USE_MOCK_COMPRAS=false conserva el flujo real de reservas y comprobantes.

Archivos: comprobantes hasta 5 MiB (imagen o PDF), QR de devolución hasta 5 MiB en PNG/JPEG/WEBP; otras evidencias conservan los límites de su formulario. Las fotos de eventos permitidas se optimizan con next/image para el bucket público configurado.

Vigencias: eventos, reservas, URLs firmadas, enlaces de recuperación y QR bancario tienen vencimientos propios. Una devolución deshabilitada debe indicar si hay solicitud pendiente, evento en curso, falta de saldo o plazo vencido.

## Seguridad: Consideraciones de seguridad y recomendaciones para proteger el software y los datos, incluyendo permisos de acceso, autenticación y prácticas de seguridad recomendadas.

Auth utiliza sesiones Supabase y cookies; los guards de servidor verifican usuario, rol y activo. Las políticas RLS limitan lectura/escritura por actor y evento, y las funciones RPC vuelven a validar permisos.

Las claves publishable pueden usarse en el navegador bajo RLS; la clave secret o service_role queda solo en servidor. Nunca incluir secretos, JWT, enlaces firmados privados, contraseñas de proveedor ni hashes de Auth en Git, manuales, capturas o logs.

Las transacciones protegen saldos, reservas, cupos y stock. Se utilizan claves de idempotencia para reintentar sin duplicar cobros, recargas o devoluciones. La interfaz conserva intentos de resultado incierto y evita acreditar éxito sin respuesta confirmada.

Se validan importe, destinatario, tamaño, tipo de archivo, hash y rutas de propiedad. El OCR puede fallar y un comprobante puede falsificarse; no sustituye confirmación del banco. Antes de un lanzamiento público se necesita un proveedor con conciliación o validación bancaria y credenciales de producción.

El organizador solo puede identificar QR de sus eventos, con nombre completo y correo; no se expone esa consulta al público. Las evidencias privadas usan URLs firmadas temporales.

Las contraseñas comunes de demostración se usan para evaluación. Para un uso público hay que sustituir cuentas, fortalecer contraseñas, revisar envío de correo, retención de evidencias, copias de seguridad y permisos de colaboración. El respaldo previo de la base se conserva localmente fuera de Git y Vercel.

## Glosario de términos: Un glosario que incluya definiciones de términos técnicos y conceptos utilizados en el manual.

App Router: sistema de rutas y layouts de Next.js basado en carpetas de app/.

SSR / Server Component: renderizado o componente ejecutado en servidor para construir una vista con datos.

Server Action: función de servidor invocada desde la interfaz para una operación autorizada.

RPC: llamada a una función PostgreSQL publicada a través de Supabase.

RLS: reglas de acceso a filas aplicadas por PostgreSQL según el usuario y sus permisos.

JWT: token firmado que representa credenciales y claims; su firma válida no basta para certificar que una sesión continúa activa.

QR digital / físico: identificador escaneable de una entrada; el físico puede vincular una manilla y una entrada comprada a un usuario.

Idempotencia: repetir un intento conserva una única operación en lugar de duplicar sus efectos.

OCR: reconocimiento de texto en imágenes; se utiliza para leer comprobantes.

Bucket / URL firmada: contenedor de objetos y enlace temporal autorizado para un archivo.

Cupo / puntos reservados: unidades temporalmente retenidas que no pueden venderse o consumirse en otra operación.

Migración / seed: cambio versionado del esquema / carga controlada de datos de ejemplo.

CI / CD: automatización de comprobaciones e instalación de nuevas versiones. El despliegue vigente se realiza con CLI.

## Referencias y recursos adicionales: Enlaces o referencias a otros recursos útiles, como documentación técnica relacionada, tutoriales o foros de soporte.

Código fuente: https://github.com/GestionDeIngresos/QPASS_PSI

Sitio publicado: https://qpass-psi.vercel.app

Documentación de Next.js instalada: node_modules/next/dist/docs/. Es la referencia para las APIs exactas de Next.js 16.4.6 de este proyecto.

Next.js, despliegue: https://nextjs.org/docs/app/getting-started/deploying

Supabase, clientes de servidor: https://supabase.com/docs/guides/auth/server-side/creating-a-client

Vercel, despliegues: https://vercel.com/docs/deployments

PostgreSQL, documentación: https://www.postgresql.org/docs/17/

Las fuentes de fotografías se registran en database/ejemplos/FUENTES.json; licencia consultada: https://unsplash.com/license.

## Herramientas de Implementación:

Herramientas verificadas mediante package.json, lockfile, código y configuración del despliegue.

## Lenguajes de programación:

TypeScript y TSX para lógica e interfaz; SQL/PLpgSQL para estructura, políticas y funciones transaccionales; JavaScript para scripts; CSS para presentación.

## Frameworks:

Next.js 16.4.6; React y React DOM 19.2.8; Tailwind CSS 4; TypeScript 5 y ESLint 9. Node.js 24.x como runtime. npm y package-lock.json controlan instalación reproducible.

## APIs de terceros, etc.

Supabase JavaScript 2.117.2 y SSR 0.12.7; @zxing/browser para lectura QR; qrcode y qrcode.react para generación; jsPDF para documentos; Tesseract.js 7 y datos de español; PDF.js 6.5 y @napi-rs/canvas para lectura/rasterización; sharp para imágenes; Vercel CLI para despliegue. No hay una API bancaria de cobro o reembolso contratada.

## Bibliografía

Equipo QPass. Gestión de Ingresos — BACKLOG, documento de planificación de los sprints, versión disponible al 23/11/2026.

Equipo QPass. Mockup QPass — Vista de computadora.svg, referencia visual del proyecto.

Vercel. Next.js: documentación de App Router y despliegue, v16.4.6. Consulta: 23/11/2026. https://nextjs.org/docs/app

Supabase. Auth Server-Side, PostgreSQL, Row Level Security y Storage. Consulta: 23/11/2026. https://supabase.com/docs

Vercel. Deployments y CLI. Consulta: 23/11/2026. https://vercel.com/docs

PostgreSQL Global Development Group. PostgreSQL 17 Documentation. https://www.postgresql.org/docs/17/

Unsplash. License y fotografías de ambiente referenciadas en database/ejemplos/FUENTES.json. https://unsplash.com/license

## Anexo A — Diccionario de datos

### asignaciones_staff

id [integer; obligatorio]; usuario_id [uuid; obligatorio]; evento_id [integer; obligatorio]; rol_staff [rol_usuario; obligatorio]; asignado_en [timestamp with time zone; obligatorio].

asignaciones_staff_pkey: PRIMARY KEY (id)

asignaciones_staff_usuario_id_evento_id_rol_staff_key: UNIQUE (usuario_id, evento_id, rol_staff)

asignaciones_staff_usuario_id_fkey: FOREIGN KEY (usuario_id) REFERENCES usuarios(id)

asignaciones_staff_evento_id_fkey: FOREIGN KEY (evento_id) REFERENCES eventos(id)

### auditoria_accesos

id [bigint; obligatorio; identidad]; registro_id [integer; obligatorio]; actor_id [uuid; obligatorio]; motivo [text; obligatorio]; antes [jsonb; obligatorio]; despues [jsonb; obligatorio]; creado_en [timestamp with time zone; obligatorio].

auditoria_accesos_pkey: PRIMARY KEY (id)

auditoria_accesos_registro_id_fkey: FOREIGN KEY (registro_id) REFERENCES registros_acceso(id)

auditoria_accesos_actor_id_fkey: FOREIGN KEY (actor_id) REFERENCES usuarios(id)

### ayudantes

id [integer; obligatorio]; negocio_id [integer; obligatorio]; usuario_id [uuid; obligatorio]; activo [boolean; obligatorio].

ayudantes_usuario_id_fkey: FOREIGN KEY (usuario_id) REFERENCES usuarios(id)

ayudantes_pkey: PRIMARY KEY (id)

ayudantes_negocio_id_usuario_id_key: UNIQUE (negocio_id, usuario_id)

ayudantes_negocio_id_fkey: FOREIGN KEY (negocio_id) REFERENCES negocios(id) ON DELETE CASCADE

### ayudantes_altas_autorizadas

usuario_id [uuid; obligatorio]; dueno_id [uuid; obligatorio].

ayudantes_altas_autorizadas_pkey: PRIMARY KEY (usuario_id)

ayudantes_altas_autorizadas_usuario_id_fkey: FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE

ayudantes_altas_autorizadas_dueno_id_fkey: FOREIGN KEY (dueno_id) REFERENCES usuarios(id) ON DELETE CASCADE

### categorias_evento

id [integer; obligatorio]; nombre [character varying(80); obligatorio]; descripcion [text; admite NULL]; estado [boolean; obligatorio].

categorias_evento_pkey: PRIMARY KEY (id)

### compras

id [integer; obligatorio]; comprador_id [uuid; obligatorio]; subtotal [numeric(10,2); obligatorio]; cargos_servicio [numeric(10,2); obligatorio]; total [numeric(10,2); obligatorio]; estado_pago [estado_pago; obligatorio]; comprobante_url [text; admite NULL]; creado_en [timestamp with time zone; obligatorio]; metodo_pago [text; obligatorio].

compras_pkey: PRIMARY KEY (id)

compras_comprador_id_fkey: FOREIGN KEY (comprador_id) REFERENCES usuarios(id)

### devb_conversion

evento_id [integer; obligatorio]; bs_por_punto [numeric(16,6); obligatorio]; acuerdo [text; obligatorio]; actualizado_en [timestamp with time zone; obligatorio].

devb_conversion_pkey: PRIMARY KEY (evento_id)

devb_conversion_evento_id_fkey: FOREIGN KEY (evento_id) REFERENCES eventos(id)

### devb_movimientos

id [bigint; obligatorio; identidad]; actor_id [uuid; obligatorio]; usuario_id [uuid; obligatorio]; evento_id [integer; obligatorio]; tipo [text; obligatorio]; solicitud [uuid; obligatorio]; payload [jsonb; obligatorio]; respuesta [jsonb; obligatorio]; delta [numeric(10,2); obligatorio]; saldo_antes [numeric(10,2); obligatorio]; saldo_despues [numeric(10,2); obligatorio]; recarga_id [integer; admite NULL]; devolucion_id [integer; admite NULL]; creado_en [timestamp with time zone; obligatorio].

devb_movimientos_pkey: PRIMARY KEY (id)

devb_movimientos_actor_id_solicitud_key: UNIQUE (actor_id, solicitud)

devb_movimientos_actor_id_fkey: FOREIGN KEY (actor_id) REFERENCES usuarios(id)

devb_movimientos_usuario_id_fkey: FOREIGN KEY (usuario_id) REFERENCES usuarios(id)

devb_movimientos_evento_id_fkey: FOREIGN KEY (evento_id) REFERENCES eventos(id)

devb_movimientos_recarga_id_fkey: FOREIGN KEY (recarga_id) REFERENCES recargas(id)

devb_movimientos_devolucion_id_fkey: FOREIGN KEY (devolucion_id) REFERENCES devoluciones(id)

### devc_parametros

clave [text; obligatorio]; valor [integer; obligatorio]; actualizado_en [timestamp with time zone; obligatorio].

devc_parametros_pkey: PRIMARY KEY (clave)

### devoluciones

id [integer; obligatorio]; solicitud_id [integer; admite NULL]; usuario_id [uuid; obligatorio]; encargado_id [uuid; obligatorio]; monto [numeric(10,2); obligatorio]; comprobante_url [text; admite NULL]; foto_usuario_url [text; admite NULL]; procesado_en [timestamp with time zone; obligatorio]; evento_id [integer; admite NULL]; importe_simulado [numeric(10,2); admite NULL]; tasa [numeric(16,6); admite NULL].

devoluciones_pkey: PRIMARY KEY (id)

devoluciones_solicitud_id_fkey: FOREIGN KEY (solicitud_id) REFERENCES solicitudes_devolucion(id)

devoluciones_usuario_id_fkey: FOREIGN KEY (usuario_id) REFERENCES usuarios(id)

devoluciones_encargado_id_fkey: FOREIGN KEY (encargado_id) REFERENCES usuarios(id)

devoluciones_evento_id_fkey: FOREIGN KEY (evento_id) REFERENCES eventos(id)

### entradas

id [integer; obligatorio]; compra_id [integer; obligatorio]; tipo_ticket_id [integer; obligatorio]; usuario_destino_id [uuid; obligatorio]; codigo_qr [character varying(255); obligatorio]; estado [estado_entrada; obligatorio]; creado_en [timestamp with time zone; obligatorio].

entradas_pkey: PRIMARY KEY (id)

entradas_codigo_qr_key: UNIQUE (codigo_qr)

entradas_compra_id_fkey: FOREIGN KEY (compra_id) REFERENCES compras(id) ON DELETE CASCADE

entradas_tipo_ticket_id_fkey: FOREIGN KEY (tipo_ticket_id) REFERENCES tipos_ticket(id)

entradas_usuario_destino_id_fkey: FOREIGN KEY (usuario_destino_id) REFERENCES usuarios(id)

### eventos

id [integer; obligatorio]; organizador_id [uuid; obligatorio]; categoria_id [integer; admite NULL]; titulo [character varying(160); obligatorio]; descripcion [text; admite NULL]; foto_url [text; admite NULL]; ubicacion [character varying(255); admite NULL]; mapa_url [text; admite NULL]; fecha_evento [timestamp with time zone; obligatorio]; tipo_acceso [tipo_acceso_evento; obligatorio]; estado [estado_evento; obligatorio]; destacado_carrusel [boolean; obligatorio]; creado_en [timestamp with time zone; obligatorio]; fecha_fin [timestamp with time zone; admite NULL]; visible_landing [boolean; obligatorio]; version_edicion [bigint; obligatorio].

eventos_pkey: PRIMARY KEY (id)

eventos_organizador_id_fkey: FOREIGN KEY (organizador_id) REFERENCES usuarios(id)

eventos_categoria_id_fkey: FOREIGN KEY (categoria_id) REFERENCES categorias_evento(id)

### intentos_compra_prueba

usuario_id [uuid; obligatorio]; solicitud_id [uuid; obligatorio]; seleccion [jsonb; obligatorio]; respuesta [jsonb; obligatorio]; creado_en [timestamp with time zone; obligatorio].

intentos_compra_prueba_pkey: PRIMARY KEY (usuario_id, solicitud_id)

intentos_compra_prueba_usuario_id_fkey: FOREIGN KEY (usuario_id) REFERENCES usuarios(id)

### lotes_qr_fisico

id [integer; obligatorio]; evento_id [integer; obligatorio]; cantidad [integer; obligatorio]; generado_por [uuid; obligatorio]; generado_en [timestamp with time zone; obligatorio]; solicitud_id [uuid; admite NULL].

lotes_qr_fisico_pkey: PRIMARY KEY (id)

lotes_qr_fisico_evento_id_fkey: FOREIGN KEY (evento_id) REFERENCES eventos(id)

lotes_qr_fisico_generado_por_fkey: FOREIGN KEY (generado_por) REFERENCES usuarios(id)

### negocios

id [integer; obligatorio]; dueno_id [uuid; obligatorio]; nombre [character varying(120); obligatorio]; descripcion [text; admite NULL]; estado [boolean; obligatorio]; creado_en [timestamp with time zone; obligatorio].

negocios_pkey: PRIMARY KEY (id)

negocios_dueno_id_fkey: FOREIGN KEY (dueno_id) REFERENCES usuarios(id)

### negocios_eventos

negocio_id [integer; obligatorio]; evento_id [integer; obligatorio]; activo [boolean; obligatorio]; contrato [text; obligatorio].

negocios_eventos_pkey: PRIMARY KEY (negocio_id, evento_id)

negocios_eventos_negocio_id_fkey: FOREIGN KEY (negocio_id) REFERENCES negocios(id)

negocios_eventos_evento_id_fkey: FOREIGN KEY (evento_id) REFERENCES eventos(id)

### pagos_entrada_qr

id [uuid; obligatorio]; comprador_id [uuid; obligatorio]; destino_id [uuid; obligatorio]; evento_id [integer; admite NULL]; seleccion [jsonb; obligatorio]; subtotal [numeric(10,2); obligatorio]; cargos [numeric(10,2); obligatorio]; total [numeric(10,2); obligatorio]; estado [text; obligatorio]; creado_en [timestamp with time zone; obligatorio]; vence_en [timestamp with time zone; obligatorio]; compra_id [integer; admite NULL]; comprobante_ruta [text; admite NULL]; comprobante_sha256 [text; admite NULL]; referencia [text; admite NULL].

pagos_entrada_qr_pkey: PRIMARY KEY (id)

pagos_entrada_qr_compra_id_key: UNIQUE (compra_id)

pagos_entrada_qr_comprador_id_fkey: FOREIGN KEY (comprador_id) REFERENCES usuarios(id)

pagos_entrada_qr_destino_id_fkey: FOREIGN KEY (destino_id) REFERENCES usuarios(id)

pagos_entrada_qr_evento_id_fkey: FOREIGN KEY (evento_id) REFERENCES eventos(id) ON DELETE SET NULL

pagos_entrada_qr_compra_id_fkey: FOREIGN KEY (compra_id) REFERENCES compras(id)

### pagos_entrada_qr_lineas

id [bigint; obligatorio; identidad]; pago_id [uuid; obligatorio]; ticket_id [integer; admite NULL]; ticket_ref [integer; obligatorio]; nombre [text; obligatorio]; precio [numeric(10,2); obligatorio]; cantidad [integer; obligatorio]; limite [integer; admite NULL].

pagos_entrada_qr_lineas_pkey: PRIMARY KEY (id)

pagos_entrada_qr_lineas_pago_id_ticket_ref_key: UNIQUE (pago_id, ticket_ref)

pagos_entrada_qr_lineas_pago_id_fkey: FOREIGN KEY (pago_id) REFERENCES pagos_entrada_qr(id) ON DELETE CASCADE

pagos_entrada_qr_lineas_ticket_id_fkey: FOREIGN KEY (ticket_id) REFERENCES tipos_ticket(id) ON DELETE SET NULL

### productos

id [integer; obligatorio]; negocio_id [integer; obligatorio]; nombre [character varying(120); obligatorio]; descripcion [text; admite NULL]; precio [numeric(10,2); obligatorio]; disponible [boolean; obligatorio].

productos_pkey: PRIMARY KEY (id)

productos_negocio_id_fkey: FOREIGN KEY (negocio_id) REFERENCES negocios(id) ON DELETE CASCADE

### recargas

id [integer; obligatorio]; recargador_id [uuid; obligatorio]; usuario_id [uuid; obligatorio]; evento_id [integer; obligatorio]; monto [numeric(10,2); obligatorio]; creado_en [timestamp with time zone; obligatorio]; puntos [numeric(10,2); admite NULL]; tasa [numeric(16,6); admite NULL].

recargas_pkey: PRIMARY KEY (id)

recargas_recargador_id_fkey: FOREIGN KEY (recargador_id) REFERENCES usuarios(id)

recargas_usuario_id_fkey: FOREIGN KEY (usuario_id) REFERENCES usuarios(id)

recargas_evento_id_fkey: FOREIGN KEY (evento_id) REFERENCES eventos(id)

### registros_acceso

id [integer; obligatorio]; supervisor_id [uuid; obligatorio]; entrada_id [integer; obligatorio]; resultado [resultado_acceso; obligatorio]; foto_url [text; admite NULL]; registrado_en [timestamp with time zone; obligatorio]; solicitud_id [uuid; admite NULL]; codigo_leido [text; admite NULL]; observacion [text; obligatorio]; eliminado [boolean; obligatorio]; version [integer; obligatorio].

registros_acceso_pkey: PRIMARY KEY (id)

registros_acceso_supervisor_id_fkey: FOREIGN KEY (supervisor_id) REFERENCES usuarios(id)

registros_acceso_entrada_id_fkey: FOREIGN KEY (entrada_id) REFERENCES entradas(id)

### reportes_acceso

id [integer; obligatorio]; registro_acceso_id [integer; obligatorio]; usuario_id [uuid; obligatorio]; descripcion [text; obligatorio]; estado [estado_reporte; obligatorio]; creado_en [timestamp with time zone; obligatorio]; solicitud_id [uuid; admite NULL].

reportes_acceso_pkey: PRIMARY KEY (id)

reportes_acceso_registro_acceso_id_fkey: FOREIGN KEY (registro_acceso_id) REFERENCES registros_acceso(id) ON DELETE CASCADE

reportes_acceso_usuario_id_fkey: FOREIGN KEY (usuario_id) REFERENCES usuarios(id)

### reportes_entrada

id [integer; obligatorio]; entrada_id [integer; obligatorio]; usuario_id [uuid; obligatorio]; descripcion [text; obligatorio]; estado [estado_reporte; obligatorio]; creado_en [timestamp with time zone; obligatorio]; solicitud_id [uuid; admite NULL].

reportes_entrada_pkey: PRIMARY KEY (id)

reportes_entrada_entrada_id_fkey: FOREIGN KEY (entrada_id) REFERENCES entradas(id) ON DELETE CASCADE

reportes_entrada_usuario_id_fkey: FOREIGN KEY (usuario_id) REFERENCES usuarios(id)

### reportes_recarga

id [integer; obligatorio]; recarga_id [integer; obligatorio]; usuario_id [uuid; obligatorio]; descripcion [text; obligatorio]; estado [estado_reporte; obligatorio]; creado_en [timestamp with time zone; obligatorio]; solicitud_id [uuid; admite NULL].

reportes_recarga_pkey: PRIMARY KEY (id)

reportes_recarga_recarga_id_fkey: FOREIGN KEY (recarga_id) REFERENCES recargas(id) ON DELETE CASCADE

reportes_recarga_usuario_id_fkey: FOREIGN KEY (usuario_id) REFERENCES usuarios(id)

### saldos_puntos

id [integer; obligatorio]; usuario_id [uuid; obligatorio]; evento_id [integer; obligatorio]; saldo [numeric(10,2); obligatorio]; reservado [numeric(10,2); obligatorio].

saldos_puntos_pkey: PRIMARY KEY (id)

saldos_puntos_usuario_id_evento_id_key: UNIQUE (usuario_id, evento_id)

saldos_puntos_usuario_id_fkey: FOREIGN KEY (usuario_id) REFERENCES usuarios(id)

saldos_puntos_evento_id_fkey: FOREIGN KEY (evento_id) REFERENCES eventos(id)

### solicitudes_devolucion

id [integer; obligatorio]; usuario_id [uuid; obligatorio]; evento_id [integer; obligatorio]; monto_solicitado [numeric(10,2); obligatorio]; qr_bancario_url [text; obligatorio]; estado [estado_solicitud; obligatorio]; creado_en [timestamp with time zone; obligatorio]; liquidada_en [timestamp with time zone; admite NULL]; cancelada_en [timestamp with time zone; admite NULL].

solicitudes_devolucion_pkey: PRIMARY KEY (id)

solicitudes_devolucion_usuario_id_fkey: FOREIGN KEY (usuario_id) REFERENCES usuarios(id)

solicitudes_devolucion_evento_id_fkey: FOREIGN KEY (evento_id) REFERENCES eventos(id)

### solicitudes_organizador

id [integer; obligatorio]; usuario_id [uuid; obligatorio]; estado [estado_solicitud; obligatorio]; solicitado_en [timestamp with time zone; obligatorio]; revisado_en [timestamp with time zone; admite NULL]; revisado_por [uuid; admite NULL]; evento_id [integer; admite NULL].

solicitudes_organizador_pkey: PRIMARY KEY (id)

solicitudes_organizador_usuario_id_fkey: FOREIGN KEY (usuario_id) REFERENCES usuarios(id)

solicitudes_organizador_revisado_por_fkey: FOREIGN KEY (revisado_por) REFERENCES usuarios(id)

solicitudes_organizador_evento_id_fkey: FOREIGN KEY (evento_id) REFERENCES eventos(id) ON DELETE CASCADE

### tipos_ticket

id [integer; obligatorio]; evento_id [integer; obligatorio]; nombre [character varying(80); obligatorio]; descripcion [text; admite NULL]; precio [numeric(10,2); obligatorio]; cantidad_disponible [integer; obligatorio]; limite_por_usuario [integer; obligatorio]; version_edicion [bigint; obligatorio].

tipos_ticket_pkey: PRIMARY KEY (id)

tipos_ticket_evento_id_fkey: FOREIGN KEY (evento_id) REFERENCES eventos(id) ON DELETE CASCADE

### usuarios

id [uuid; obligatorio]; nombre [character varying(120); obligatorio]; carnet_identidad [character varying(20); admite NULL]; correo [character varying(160); obligatorio]; rol [rol_usuario; obligatorio]; foto_perfil_url [text; admite NULL]; creado_en [timestamp with time zone; obligatorio]; actualizado_en [timestamp with time zone; obligatorio]; activo [boolean; obligatorio].

usuarios_pkey: PRIMARY KEY (id)

usuarios_correo_key: UNIQUE (correo)

usuarios_id_fkey: FOREIGN KEY (id) REFERENCES auth.users(id) ON DELETE CASCADE

### venta_items

id [integer; obligatorio]; venta_id [integer; obligatorio]; producto_id [integer; obligatorio]; cantidad [integer; obligatorio]; precio_unitario [numeric(10,2); obligatorio]; producto_nombre_historico [text; admite NULL].

venta_items_pkey: PRIMARY KEY (id)

venta_items_venta_id_fkey: FOREIGN KEY (venta_id) REFERENCES ventas(id) ON DELETE CASCADE

venta_items_producto_id_fkey: FOREIGN KEY (producto_id) REFERENCES productos(id)

### ventas

id [integer; obligatorio]; ayudante_id [integer; obligatorio]; negocio_id [integer; obligatorio]; cliente_id [uuid; obligatorio]; evento_id [integer; obligatorio]; total [numeric(10,2); obligatorio]; comprobante_url [text; admite NULL]; creado_en [timestamp with time zone; obligatorio]; solicitud_id [uuid; admite NULL]; solicitud_payload [jsonb; admite NULL]; confirmada_en [timestamp with time zone; admite NULL]; negocio_nombre_historico [text; admite NULL]; entrada_id [integer; admite NULL]; cobrador_id [uuid; admite NULL]; respuesta [jsonb; admite NULL].

ventas_pkey: PRIMARY KEY (id)

ventas_ayudante_id_fkey: FOREIGN KEY (ayudante_id) REFERENCES ayudantes(id)

ventas_negocio_id_fkey: FOREIGN KEY (negocio_id) REFERENCES negocios(id)

ventas_cliente_id_fkey: FOREIGN KEY (cliente_id) REFERENCES usuarios(id)

ventas_evento_id_fkey: FOREIGN KEY (evento_id) REFERENCES eventos(id)

ventas_entrada_id_fkey: FOREIGN KEY (entrada_id) REFERENCES entradas(id)

ventas_cobrador_id_fkey: FOREIGN KEY (cobrador_id) REFERENCES usuarios(id)

### vinculos_qr_fisico

id [integer; obligatorio]; lote_id [integer; obligatorio]; codigo_qr [character varying(255); obligatorio]; carnet_identidad [character varying(50); admite NULL]; foto_carnet_url [text; admite NULL]; usuario_id [uuid; admite NULL]; vinculado_en [timestamp with time zone; admite NULL]; entrada_id [integer; admite NULL].

vinculos_qr_fisico_pkey: PRIMARY KEY (id)

vinculos_qr_fisico_codigo_qr_key: UNIQUE (codigo_qr)

vinculos_qr_fisico_lote_id_fkey: FOREIGN KEY (lote_id) REFERENCES lotes_qr_fisico(id)

vinculos_qr_fisico_usuario_id_fkey: FOREIGN KEY (usuario_id) REFERENCES usuarios(id)

vinculos_qr_fisico_entrada_id_fkey: FOREIGN KEY (entrada_id) REFERENCES entradas(id)
