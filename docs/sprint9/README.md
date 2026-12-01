# Sprint 9: preparación para producción

| Archivo | Contenido |
| --- | --- |
| `Sprint9-RegistroNaves.pptx` | Presentación: alcance, triple restricción, estado del proyecto, presupuesto, factura y plan de cierre |
| `prueba-restauracion-local.txt` | Resultado de la prueba de restauración en local |
| `../manual/Manual-Usuario-RegistroNaves.md` | Manual de usuario por rol, con capturas |

El equipo del Sprint 9 es Martin Torres (Product Owner) y Tamara Vega, Diego López y Joseph Urriola (Developers). Se mantiene el criterio del Sprint 8: **solo se factura lo que tiene evidencia**.

## Backlog y estado al cierre

Los puntos del backlog son una **propuesta** que debe confirmar el Product Owner.

| Prioridad | Trabajo | Puntos | Facturado (B/.) | Estado y evidencia |
| --- | --- | --- | --- | --- |
| P0 | HTTPS y configuración por ambiente | 3 | 300,00 | **Entregado** (Diego López). Rama `s9-p0`, commit `3d0b851`; PR #8 con el CI en verde |
| P1 | Despliegue de pruebas con docker compose | 3 | 300,00 | **Entregado.** Commit `0196d51`; levanta en 18 s |
| P1 | Copias de respaldo y prueba de restauración | 3 | 300,00 | **Entregado.** Commit `90171d0`; restauración OK |
| P1 | Manual de usuario por rol | 2 | 200,00 | **Entregado.** Commit `963828a`; 15 capturas |
| P1 | Defectos del Sprint 8 (bug de SonarQube) | 1 | 100,00 | **Entregado.** Commit `43cd058`; prueba S9-DEF-01 |
| P2 | DEF-05 Katalon en el pipeline y regresión completa | 1 | — | Sin licencia de Katalon: pasa al Sprint 10 |
| P2 | Prueba de usabilidad con usuarios reales | 2 | — | Sin usuarios todavía: pasa al Sprint 10 |
| | **Facturado** | **12 de 15** | **1.200,00** | |

Los P1 están en la rama `s9-p1` (parte de `s9-p0`), en el **PR #9 a `main`**. Su CI está en verde (ejecución 46675040405): pruebas backend de los Sprints 7, 8 y 9 (30/30), regresión Selenium de los Sprints 1 a 4 (33/33), SonarQube y el trabajo nuevo `despliegue-y-respaldo` (docker compose más la prueba de restauración).

La primera ejecución del PR #9 falló por una prueba intermitente, `Sprint4SeleniumTest.cp24`: el clic en «Aprobar» no abría la confirmación porque el visor de PDF incrustado de Chrome a veces se queda con los eventos del ratón. Se estabilizó en el commit `e6e352a`; en local pasó 33/33 dos veces seguidas antes de subirlo.

### Despliegue de pruebas

* `docker compose up -d --build` levanta MariaDB 10.4 y la aplicación en http://localhost:8080/login.html. En local tardó 18 s, con Flyway aplicando V1 y V2.
* La aplicación se conecta con el usuario `registro_app`, no con root. Los datos quedan en los volúmenes `datos-db` y `archivos-uploads`.
* Detalle en el README principal, sección *Despliegue de pruebas con Docker*.

### Copias de respaldo

* `scripts/respaldo.sh`: `mysqldump --single-transaction` de `amp_registro_db`, `tar` de uploads y `SHA256SUMS`.
* `scripts/restaurar.sh`: comprueba los SHA-256, detiene la aplicación, recrea la base, carga el volcado, reemplaza uploads y la arranca.
* `scripts/prueba-restauracion.sh`: crea una solicitud por la API, respalda, **borra la base y los PDF**, restaura y comprueba tres cosas: filas por tabla, que la solicitud se ve por la API y que su PDF es idéntico.

Resultado en local (`prueba-restauracion-local.txt`):

| Comprobación | Antes | Después |
| --- | --- | --- |
| Filas: usuarios, naves, borradores, bitácora, flyway | 3, 2, 0, 2, 2 | 3, 2, 0, 2, 2 |
| Solicitud TR-2026-0002 por la API | visible | visible |
| SHA-256 del PDF | `122543dc…d42e` | `122543dc…d42e` |

### Manual de usuario

`docs/manual/Manual-Usuario-RegistroNaves.md`: una sección por rol (armador, funcionario, aseguradora y público), con las capturas del despliegue de pruebas y una tabla de problemas frecuentes.

### Defecto del Sprint 8

SonarQube marcó en `AuthController` el cálculo de los minutos de bloqueo con `Duration.between` sobre `LocalDateTime`. Ahora usa `ZonedDateTime` con la zona del sistema. La prueba S9-DEF-01 comprueba que una cuenta bloqueada 10 minutos responde 423 y avisa «Intenta de nuevo en 10 minuto(s)».

## Estado del proyecto (1 de diciembre de 2026)

| Rama | Contenido | Pull request |
| --- | --- | --- |
| `main` | Hasta el Sprint 6 (más archivos subidos el 17-nov) | — |
| `def09-flyway` | DEF-09, migraciones con Flyway | #4 → `sprint7` |
| `sprint7`, `sprint7-cierre` | Sprint 7 | #6 y #5 → `main` |
| `s8-cambios` | Sprint 8 | #7 → `sprint7-cierre` (CI verde) |
| `s9-p0` | P0 del Sprint 9: HTTPS y ambientes | #8 → `s8-cambios` (CI verde) |
| `s9-p1` | P1 del Sprint 9 (incluye los Sprints 7 y 8) | #9 → `main` (CI verde) |
| `Yoma` | Ajustes de estilos de octubre (PR #1 y #2 cerrados) | — |

**Riesgo principal:** `main` no tiene nada desde el Sprint 7. El PR #9 trae los Sprints 7, 8 y 9 de una vez (24 commits, sin conflictos y con el CI en verde). Al fusionarlo, los PR #4 a #8 quedan incluidos y se pueden cerrar. Es lo primero del Sprint 10.

## Factura

Diapositiva 6 de la presentación: **B/. 1.200 en Neuronix**, por aceptar por el Product Owner.

El costo por punto es el del sprint completo: 4 integrantes × 12 h = 48 h; 420 + 3 × 360 = B/. 1.500 ÷ 15 puntos = **B/. 100 por punto** (3,2 h por punto). Se cobra el tiempo de lo entregado: 12 × 3,2 h = 38,4 h, 9,6 h por integrante.

| Integrante | Rol | Tarifa (B/./h) | Horas | B/. |
| --- | --- | --- | --- | --- |
| Martin Torres | Product Owner | 35 | 9,6 | 336,00 |
| Tamara Vega | Developer | 30 | 9,6 | 288,00 |
| Diego López | Developer | 30 | 9,6 | 288,00 |
| Joseph Urriola | Developer | 30 | 9,6 | 288,00 |
| | **Total** | | **38,4** | **1.200,00** |

* Acumulado del MVP: B/. 11.853,60 hasta el Sprint 8 + B/. 1.200,00 = **B/. 13.053,60 por 125 puntos**.
* Los 3 puntos pendientes (B/. 300 de referencia) no se cobran en el Sprint 9.

## Plan de cierre (Sprint 10)

* **Pendientes:** fusionar el PR #9 en `main` (y cerrar los #4 a #8); DEF-05 y la regresión completa con Katalon; la prueba de usabilidad con usuarios reales; la prueba con Burp del límite de consultas.
* **Entrega final:** demo completa del ciclo, presupuesto final, lecciones aprendidas y entrega del código, el manual y la documentación a la AMP.
