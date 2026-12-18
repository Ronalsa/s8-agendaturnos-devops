# AgendaTurnos · Pipeline CI/CD con GitHub Actions

![CI-CD AgendaTurnos](https://github.com/Ronalsa/s8-agendaturnos-devops/actions/workflows/ci-cd.yml/badge.svg)

Portal estático de información y solicitud de horas médicas de una red de centros de atención ambulatoria. Se sirve con Nginx en un contenedor Docker y se utiliza como caso formativo de la asignatura DevOps (IACC): pipeline CI/CD, despliegue controlado y monitoreo con logs y métricas.

> Todos los datos son simulados. El formulario es de demostración: no envía ni almacena información.

## Contenido del repositorio

| Archivo o carpeta | Función |
|---|---|
| `.github/workflows/ci-cd.yml` | Pipeline CI/CD comentado: build → test → deploy |
| `site/index.html` | Especialidades, horarios simulados, formulario y estado del servicio |
| `site/verificacion.html` | Ruta de verificación del servicio |
| `site/styles.css`, `site/app.js` | Estilos y consulta del estado del servicio |
| `nginx/default.conf` | Configuración de Nginx: oculta la versión y agrega cabeceras de seguridad |
| `Dockerfile` | Imagen basada en `nginx:1.30-alpine` |
| `compose.yaml` | Ejecución declarativa con healthcheck y endurecimiento |

## Requisitos

- Docker Desktop (o Docker Engine) con Docker Compose v2.
- Git.
- Puerto 8080 libre en el equipo.

## Ejecución local

```bash
git clone https://github.com/Ronalsa/s8-agendaturnos-devops.git
cd s8-agendaturnos-devops
docker compose up -d --build
docker compose ps
```

El servicio queda disponible en <http://localhost:8080> y su ruta de verificación en <http://localhost:8080/verificacion.html>. En `docker compose ps`, el estado debe ser `healthy` y el puerto `127.0.0.1:8080->80/tcp`.

Para verificar desde la terminal (en PowerShell se usa `curl.exe`):

```bash
curl -i http://localhost:8080/verificacion.html
```

La respuesta esperada es `HTTP/1.1 200 OK` con el texto `estado: operativo`.

## Logs y métricas

```bash
docker logs agendaturnos-web
docker logs --since 10m --timestamps agendaturnos-web
docker stats --no-stream agendaturnos-web
```

## Detener el servicio

```bash
docker compose down
```

## Pipeline CI/CD

El workflow se ejecuta con cada `push` y `pull_request` hacia `main`.

| Job | Qué valida | Se detiene si... |
|---|---|---|
| build | Archivos obligatorios, sintaxis de `compose.yaml` y construcción de la imagen | Falta un archivo, `compose.yaml` es inválido o la imagen no se construye |
| test | Contenido de la página, recursos CSS y JS, `verificacion.html` y respuesta 404 | Algún texto o recurso no responde como se espera |
| deploy | Despliegue simulado con Compose y consulta a `verificacion.html` | El servicio no queda `healthy` o la verificación no responde 200 |

`test` depende de `build` y `deploy` depende de `test` (`needs`). Además, `deploy` solo se ejecuta con un push a `main`; en un pull request se omite. La imagen se construye una sola vez y se comparte como artefacto, de modo que se despliega la misma imagen que se probó.

## Flujo de trabajo con ramas y pull request

1. Cada cambio se desarrolla en una rama propia, creada desde `main`.
2. Al abrir un pull request hacia `main`, el pipeline ejecuta **build** y **test**; **deploy** se omite.
3. El cambio se integra en `main` solo si build y test terminan con éxito.
4. El push a `main` vuelve a ejecutar build y test y, al final, **deploy**, que levanta el servicio con Compose, consulta `verificacion.html` y finaliza el entorno.

## Mejoras de monitoreo (Actividad 6)

- Las consultas del healthcheck (127.0.0.1 hacia `/verificacion.html`) no se registran en el log de accesos.
- El log de accesos usa fecha ISO 8601 e incluye el tiempo de respuesta (`rt`, en segundos).
- Nginx usa un solo proceso de trabajo, acorde al límite de 0,5 CPU.
- Scripts de operación en PowerShell:

```powershell
# Respaldar los logs y luego detener el servicio
powershell -ExecutionPolicy Bypass -File scripts\respaldar-logs.ps1 -Detener
# Registrar 10 muestras de docker stats, una cada 30 segundos
powershell -ExecutionPolicy Bypass -File scripts\muestreo-stats.ps1 -Muestras 10 -Intervalo 30
```

## Seguridad (DevSecOps)

- El repositorio no contiene credenciales, tokens ni datos personales; `.env` está excluido en `.gitignore`.
- El workflow usa permisos de solo lectura (`contents: read`) y solo acciones oficiales de GitHub.
- El puerto se publica solo en `127.0.0.1`, no hacia la red.
- El contenedor se ejecuta con sistema de archivos de solo lectura, `no-new-privileges` y límites de CPU y memoria.
- Nginx no informa su versión (`server_tokens off`) y agrega cabeceras de seguridad.
- La carpeta `evidencias/` (capturas del informe) no se versiona.

## Proyecto comprimido

El archivo ZIP entregado se genera con `git archive`, que incluye solo los archivos versionados, sin evidencias, carpetas de caché ni credenciales:

```bash
git archive --format=zip -o ../s8-agendaturnos-devops.zip HEAD
```

---

Proyecto formativo · Asignatura DevOps (DEVPS1301) · IACC