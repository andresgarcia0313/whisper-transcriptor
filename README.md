# Whisper Transcriptor

Transcripción de audio/video a texto con interfaz gráfica web y acceso programático via MCP para Claude Code.

## Características

- Interfaz web en http://localhost:7860 (Gradio)
- Motor: faster-whisper con modelo large-v3
- Idiomas: español (por defecto), inglés, portugués, francés, alemán, auto-detección
- Funciona en CPU (sin GPU requerida)
- 3 lanzadores en menú KDE (iniciar, detener, abrir)
- Servicio systemd de usuario (sin auto-inicio)
- MCP Server para Claude Code via lazy-mcp

## Requisitos

- Kubuntu 24.04 (o cualquier Linux con systemd)
- Python 3.12+
- ffmpeg
- ~3 GB RAM disponible para el modelo large-v3

## Instalación rápida

```bash
git clone https://github.com/andresgarcia0313/whisper-transcriptor.git
cd whisper-transcriptor
chmod +x install.sh
./install.sh
```

## Instalación manual

### 1. Dependencias del sistema

```bash
sudo apt update
sudo apt install -y python3 python3-pip ffmpeg
```

### 2. Paquetes Python

```bash
pip3 install faster-whisper gradio
```

### 3. Copiar archivos

```bash
# Aplicación principal
cp app/whisper-ui.py ~/Aplicaciones/

# Servicio systemd
mkdir -p ~/.config/systemd/user/
cp config/whisper-ui.service ~/.config/systemd/user/
systemctl --user daemon-reload

# Lanzadores KDE
cp config/*.desktop ~/.local/share/applications/

# MCP Server (opcional, para Claude Code)
cp -r mcp-server/ ~/.claude/mcp-servers/fast-whisper-mcp/
```

## Uso

### Interfaz gráfica (menú KDE)

Buscar "Whisper" en el menú de aplicaciones:

1. **Whisper - Iniciar** - arranca el servicio
2. **Whisper - Abrir interfaz** - abre http://localhost:7860 en el navegador
3. **Whisper - Detener** - detiene el servicio

### Línea de comandos

```bash
# Iniciar
systemctl --user start whisper-ui

# Detener
systemctl --user stop whisper-ui

# Estado
systemctl --user status whisper-ui

# Ver logs
journalctl --user -u whisper-ui -f
```

### Desde Claude Code (MCP)

El MCP Server permite a Claude Code transcribir archivos directamente:

```json
// En ~/.claude/settings.json > mcpServers
"fast-whisper": {
  "command": "python3",
  "args": ["~/.claude/mcp-servers/fast-whisper-mcp/whisper_server.py"]
}
```

### Desde Python (Gradio API)

```python
from gradio_client import Client

client = Client("http://localhost:7860")
transcript, info = client.predict(
    "audio.mp4",  # ruta al archivo
    "es",         # idioma
    api_name="/predict"
)
print(transcript)
```

## Estructura del proyecto

```
whisper-transcriptor/
├── README.md                          # Este archivo
├── install.sh                         # Instalador automático
├── uninstall.sh                       # Desinstalador
├── app/
│   └── whisper-ui.py                  # Aplicación Gradio
├── config/
│   ├── whisper-ui.service             # Servicio systemd
│   ├── whisper-iniciar.desktop        # Lanzador KDE: iniciar
│   ├── whisper-detener.desktop        # Lanzador KDE: detener
│   └── whisper-abrir.desktop          # Lanzador KDE: abrir navegador
├── mcp-server/                        # MCP Server para Claude Code
│   ├── whisper_server.py
│   ├── transcriber.py
│   ├── model_manager.py
│   ├── audio_processor.py
│   ├── formatters.py
│   └── pyproject.toml
└── docs/
    └── CONFIGURACION.md               # Notas de configuración detalladas
```

## Notas técnicas

- El modelo large-v3 se descarga automáticamente en la primera ejecución (~3 GB)
- En CPU con 10 threads, procesa audio a ~5x tiempo real (1 minuto de audio en ~12 segundos)
- La aplicación usa ~37 MB de RAM en reposo, ~3 GB durante transcripción
- ffmpeg maneja la conversión de cualquier formato de audio/video
- El servicio systemd reinicia automáticamente si la aplicación se cae

## Licencia

MIT
