# Manual de usuario · Registro Marítimo Digital

Guía corta para usar el sistema de registro de naves de la Autoridad Marítima de Panamá (AMP). Tiene una sección por cada tipo de usuario:

1. [Armador](#1-armador): registra sus naves y descarga sus certificados.
2. [Funcionario AMP](#2-funcionario-amp): revisa las solicitudes, aprueba, rechaza y revoca.
3. [Aseguradora](#3-aseguradora): consulta las naves registradas y el estado de sus certificados.
4. [Público](#4-público): verifica un certificado sin iniciar sesión.

Las capturas son del despliegue de pruebas del Sprint 9 (`docker compose up -d --build`), con datos de ejemplo.

## Antes de empezar

**Dirección:** http://localhost:8080/login.html en el despliegue de pruebas. En producción, la dirección que indique la AMP (con `https://`).

**Usuarios de prueba** (contraseña `1234567`): `naviera@amp.com` (armador), `funcionario@amp.com` (funcionario) y `aseguradora@amp.com` (aseguradora).

![Inicio de sesión](img/01-login.jpg)

* Escriba su correo y su contraseña y pulse **Ingresar**. El sistema lo lleva a la pantalla de su rol.
* Después de **3 intentos fallidos**, la cuenta se bloquea **15 minutos**. El mensaje indica cuántos minutos faltan.
* Para salir, pulse **Cerrar sesión** arriba a la derecha.

---

## 1. Armador

### 1.1 Mis solicitudes

Es la pantalla de inicio del armador. Muestra el total de solicitudes por estado, los borradores guardados, los certificados que vencen en los próximos 30 días y la lista de solicitudes con buscador y filtro por estado.

![Mis solicitudes](img/02-armador-mis-solicitudes.jpg)

### 1.2 Registrar una nave

Pulse **Nueva solicitud**. El formulario tiene 3 pasos y **se guarda solo como borrador** mientras escribe: puede cerrarlo y retomarlo después desde *Borradores guardados*.

**Paso 1 · Documento y partes.** Elija el documento base (compraventa, venta judicial, etc.), la fecha de celebración (no puede ser futura) y los nombres del transmitente (vendedor) y del comprador o propietario. Si el documento es un contrato de compraventa, también se pide el precio.

![Paso 1: documento y partes](img/03-armador-paso1-documento.jpg)

**Paso 2 · Nave.** Nombre de la nave, número IMO, tipo de nave y, si los tiene, distintivo de llamada, patente de navegación y tonelaje bruto.

![Paso 2: datos de la nave](img/04-armador-paso2-nave.jpg)

> El **IMO** tiene 7 dígitos y el último es de control: el sistema rechaza un número inventado o mal copiado. Cópielo tal como aparece en el certificado de arqueo. Un mismo IMO no puede tener dos solicitudes activas.

**Paso 3 · Documento y envío.** Adjunte el documento en **PDF** (máximo 10 MB, sin contraseña), escriba el nombre del solicitante y del abogado a cargo, revise el resumen y pulse **Enviar solicitud**.

![Paso 3: documento y envío](img/05-armador-paso3-envio.jpg)

Al enviarla, la solicitud recibe un número de trámite (por ejemplo `TR-2026-0003`) y queda **En revisión**.

### 1.3 Seguir la solicitud y descargar el certificado

En *Mis solicitudes*, pulse **Ver** en la fila del trámite. El recorrido muestra en qué etapa está: Recibida, Revisión, Resolución y Certificado emitido. Cuando la solicitud se aprueba:

* **Ver certificado** abre el PDF del certificado de registro, con su código QR.
* **Copiar enlace** copia la dirección pública para verificar el certificado.
* El certificado tiene una vigencia de **6 meses**. 30 días antes del vencimiento aparece un aviso en *Próximos vencimientos*.

![Certificado aprobado](img/14-armador-certificado.jpg)

Si la solicitud fue **rechazada**, el detalle muestra la observación del funcionario y el botón **Corregir**, que abre un formulario con los datos anteriores. La corrección queda vinculada a la solicitud rechazada.

---

## 2. Funcionario AMP

### 2.1 Bandeja de solicitudes

Muestra todas las solicitudes, con buscador (trámite, nave, IMO o propietario) y filtro por estado. Desde cada fila se puede **Ver** la solicitud, **Revocar** un certificado emitido o abrir el **Certificado**.

![Bandeja del funcionario](img/07-funcionario-bandeja.jpg)

### 2.2 Revisar, aprobar o rechazar

Al abrir una solicitud se ven sus datos a la izquierda y el **PDF adjunto** a la derecha (*Abrir PDF* lo abre en otra pestaña). Abajo está la evaluación:

* **Aprobar**: puede indicar el número de liquidación. El sistema emite el certificado (folio `RMD-AAAA-NNNNNN`), su código de verificación y la vigencia de 6 meses.
* **Rechazar**: la **observación es obligatoria** y el armador la verá para corregir.
* La decisión **no se puede cambiar**: el sistema pide confirmarla.

![Revisión de la solicitud](img/08-funcionario-revision.jpg)

![Solicitud aprobada](img/09-funcionario-aprobada.jpg)

### 2.3 Revocar un certificado

En la solicitud aprobada, abra **Gestionar certificado** (o pulse *Revocar* en la bandeja), escriba el **motivo** (obligatorio, hasta 500 caracteres) y pulse **Revocar certificado**. La revocación no se puede deshacer.

![Revocar certificado](img/10-funcionario-revocar.jpg)

La solicitud muestra el aviso **Certificado revocado** con el motivo y la fecha. Desde ese momento, la verificación pública responde *Revocado*.

![Certificado revocado](img/11-funcionario-revocada.jpg)

### 2.4 Bitácora de auditoría

**Bitácora de auditoría** (desde la bandeja) registra cada envío, aprobación, rechazo, corrección y revocación: quién lo hizo, qué hizo, sobre qué trámite y cuándo. Es de solo lectura y solo la ve el funcionario. Tiene buscador y filtro por acción.

![Bitácora de auditoría](img/12-funcionario-bitacora.jpg)

---

## 3. Aseguradora

La aseguradora solo consulta: ve las naves registradas, su estado y el de su certificado (*Vigente*, *Vencido* o *Revocado*) y la fecha de vencimiento. Puede buscar por trámite, nave, IMO o propietario y filtrar por estado. No ve los documentos adjuntos ni puede cambiar nada.

![Portal de la aseguradora](img/13-aseguradora-consulta.jpg)

---

## 4. Público

Cualquier persona puede comprobar si un certificado es auténtico y está vigente, **sin iniciar sesión**:

1. Abra **Verificar trámite** desde la pantalla de inicio de sesión, o escanee el código QR del certificado.
2. Escriba el **código de verificación** que aparece en el certificado (formato `XXXX-XXXX-XXXX`) y pulse **Verificar**.

Un certificado válido muestra el folio, la nave, el IMO, las fechas y el estado **Vigente**:

![Certificado vigente](img/16-publico-vigente.jpg)

Un certificado revocado aparece en rojo como **Revocado**:

![Certificado revocado](img/17-publico-revocado.jpg)

> Para evitar que alguien pruebe códigos al azar, cada dirección IP puede hacer hasta **10 consultas por minuto**. Si se pasa, el sistema pide esperar unos segundos.

---

## Problemas frecuentes

| Problema | Qué hacer |
| --- | --- |
| «Cuenta bloqueada temporalmente» | Espere los minutos que indica el mensaje (máximo 15) y vuelva a intentar. |
| «El número IMO no es válido» | Revise el IMO en el certificado de arqueo: el último dígito es de control. |
| «Ya existe una solicitud en revisión o aprobada para el IMO» | Ese IMO ya tiene un trámite activo. Búsquelo en *Mis solicitudes*. |
| El PDF no se acepta | Debe ser un PDF real, completo, sin contraseña y de menos de 10 MB. |
| «Demasiadas consultas» en la verificación | Espere el tiempo que indica y vuelva a consultar. |
| «El borrador cambió en otra sesión» | El borrador se editó en otra pestaña. Recárguelo antes de seguir. |
