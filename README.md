# Despliegue, Automatización y Análisis de Rendimiento en Alpine Linux

Proyecto desarrollado para la asignatura **Fundamentos de los Sistemas Operativos** por **Adrián García Ruiz** y **Lázaro López López**. Automatiza la preparación de una máquina virtual con **Alpine Linux**, el despliegue del entorno y la aplicación **Flask** para la visualización de mapas de ciudades, la validación de datos y el análisis de rendimiento computacional.

---

## Flujo y componentes principales

* **Preparación del sistema y permisos:** ajuste de repositorios, instalación de utilidades base (`bash`, `nano`, `sudo`, herramientas de compilación y red/monitorización) y configuración de privilegios (`wheel` / `doas`).
* **Despliegue y entorno virtual:** obtención del repositorio `ProyectoFUSO`, creación y activación del entorno virtual `despliegue_bash` e instalación de dependencias con control de versiones (`requirements.txt`).
* **Procesamiento de datos y mapas:** descarga y normalización de datasets de Gowalla, filtrado de columnas, validación cruzada de estadísticas entre Bash y Python y generación de mapas generales e individuales (incluyendo el *Top* de usuarios).
* **Servicio Flask y pruebas automatizadas:** arranque del servidor web en `127.0.0.1:5000` (accesible desde el equipo anfitrión mediante reenvío de puertos NAT en VirtualBox y conexión por PuTTY) y comprobación automatizada de peticiones (`POST /train` y `GET /static/...`) con descarga y validación de gráficos PNG.
* **Análisis de rendimiento:** comparativa entre ejecución secuencial y paralela en multiplicación de matrices midiendo tiempos con `time.perf_counter()`, cálculo de *SpeedUp* (`1.40` en la VM) y observación de CPU, memoria y *SWAP* con `htop`.

---

## Estructura habitual de trabajo

```text
├── despliegue_bash/                  # Entorno virtual de Python
├── DatasetsGowalla/                  # Datasets originales (*Gowalla.txt)
├── DatasetsGowallaFiltered/          # Ficheros filtrados, ALL_LOCATIONS.txt y top5
├── ProyectoFUSO/                     # Aplicación Flask, scripts de mapas y matrices
│   └── templates/html_files/         # Mapas HTML generados
├── TrainImages/                      # Imágenes PNG descargadas en pruebas automatizadas
└── Memoria.pdf                       # Memoria técnica del proyecto
