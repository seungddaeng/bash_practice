# Práctica de Bash Scripting

## Estructura del proyecto

```text
BASH-PRACTICE/
├─ nivel1/
│  └─ check_service.sh
├─ nivel2/
│  ├─ cleanup_logs.sh
│  └─ create_fake_logs.sh
├─ nivel3/
│  └─ deploy_app.sh
└─ nivel4/
   └─ monitor_system.sh
```

## Requisitos

En una distribución tipo Ubuntu:

```bash
sudo apt update
sudo apt install -y git
sudo apt install -y mailutils   # envío de correos
sudo apt install -y curl        # webhooks / peticiones HTTP
```

---

## Ejecución general de los scripts

1. Clonar o copiar el proyecto 
2. Entrar a la carpeta del nivel que quieras probar:

   ```bash
   cd nivelX     # nivel1, nivel2, etc.
   ```

3. Dar permisos de ejecución al script:

   ```bash
   chmod +x nombre_del_script.sh
   ```

4. Ejecutar el script:

   ```bash
   ./nombre_del_script.sh
   ```

5. Ajustar variables internas (rutas, servicios, correos, umbrales, etc.) según el entorno donde se pruebe.

---

## Descripción por nivel

### Nivel 1 – Verificación de servicios

Archivo: `nivel1/check_service.sh`

* Verifica el estado de un servicio del sistema usando `systemctl`.
* Registra el resultado en un archivo de log.
* Puede enviar un correo de alerta si el servicio está inactivo (si se configura la variable de correo).

---

### Nivel 2 – Manejo de logs

Archivos:

* `nivel2/create_fake_logs.sh`
* `nivel2/cleanup_logs.sh`

Funciones principales:

* Generar archivos de logs falsos para pruebas (con fechas recientes y antiguas).
* Buscar logs antiguos (por días de antigüedad), comprimirlos en un archivo `tar.gz` y eliminar los originales solo si la compresión fue exitosa.
* Registrar la actividad del proceso de limpieza en un archivo de log.

---

### Nivel 3 – Despliegue automático

Archivo: `nivel3/deploy_app.sh`

* Clona o actualiza un repositorio Git en un directorio de despliegue.
* Deja registrado el proceso en un archivo de log.
* Reinicia un servicio configurado en el script (por ejemplo, `nginx`).

---

### Nivel 4 – Monitoreo básico del sistema

Archivo: `nivel4/monitor_system.sh`

* Obtiene métricas básicas de CPU, memoria RAM y uso de disco.
* Muestra los valores por consola y colorea según umbrales definidos.
* Guarda un histórico diario de métricas.
* Registra alertas en un archivo de log y puede enviarlas por correo o webhook si se configuran las variables correspondientes.
