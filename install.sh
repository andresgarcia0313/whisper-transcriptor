#!/bin/bash
# Instalador de Whisper Transcriptor para Kubuntu 24.04
set -e

echo "=== Whisper Transcriptor - Instalador ==="
echo ""

# 1. Verificar dependencias del sistema
echo "[1/6] Verificando dependencias del sistema..."
if ! command -v python3 &>/dev/null; then
    echo "  Instalando python3..."
    sudo apt update && sudo apt install -y python3 python3-pip
fi

if ! command -v ffmpeg &>/dev/null; then
    echo "  Instalando ffmpeg..."
    sudo apt install -y ffmpeg
fi
echo "  OK: python3 $(python3 --version 2>&1 | awk '{print $2}'), ffmpeg disponible"

# 2. Instalar paquetes Python
echo "[2/6] Instalando paquetes Python..."
pip3 install --quiet faster-whisper gradio 2>/dev/null
echo "  OK: faster-whisper + gradio instalados"

# 3. Copiar aplicacion
echo "[3/6] Copiando aplicacion..."
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
mkdir -p ~/Aplicaciones
cp "$SCRIPT_DIR/app/whisper-ui.py" ~/Aplicaciones/
echo "  OK: ~/Aplicaciones/whisper-ui.py"

# 4. Configurar servicio systemd
echo "[4/6] Configurando servicio systemd..."
mkdir -p ~/.config/systemd/user/

# Detectar ruta de python3
PYTHON_PATH=$(which python3)

cat > ~/.config/systemd/user/whisper-ui.service << SVCEOF
[Unit]
Description=Whisper Transcriptor UI
After=network.target

[Service]
Type=simple
ExecStart=$PYTHON_PATH $HOME/Aplicaciones/whisper-ui.py
Restart=on-failure
RestartSec=5
Environment=TOKENIZERS_PARALLELISM=false

[Install]
WantedBy=default.target
SVCEOF

systemctl --user daemon-reload
echo "  OK: whisper-ui.service (sin auto-inicio)"

# 5. Crear lanzadores KDE
echo "[5/6] Creando lanzadores en menu KDE..."
mkdir -p ~/.local/share/applications/

cat > ~/.local/share/applications/whisper-iniciar.desktop << 'DEOF'
[Desktop Entry]
Name=Whisper - Iniciar
Comment=Iniciar el servicio de transcripcion Whisper
Exec=bash -c "systemctl --user start whisper-ui && notify-send 'Whisper' 'Servicio iniciado en http://localhost:7860' --icon=audio-x-generic"
Icon=media-playback-start
Terminal=false
Type=Application
Categories=AudioVideo;Audio;
DEOF

cat > ~/.local/share/applications/whisper-detener.desktop << 'DEOF'
[Desktop Entry]
Name=Whisper - Detener
Comment=Detener el servicio de transcripcion Whisper
Exec=bash -c "systemctl --user stop whisper-ui && notify-send 'Whisper' 'Servicio detenido' --icon=media-playback-stop"
Icon=media-playback-stop
Terminal=false
Type=Application
Categories=AudioVideo;Audio;
DEOF

cat > ~/.local/share/applications/whisper-abrir.desktop << 'DEOF'
[Desktop Entry]
Name=Whisper - Abrir interfaz
Comment=Abrir la interfaz web de Whisper en el navegador
Exec=xdg-open http://localhost:7860
Icon=audio-x-generic
Terminal=false
Type=Application
Categories=AudioVideo;Audio;
DEOF

echo "  OK: 3 lanzadores (Iniciar, Detener, Abrir interfaz)"

# 6. MCP Server para Claude Code (opcional)
echo "[6/6] Configurando MCP Server (opcional)..."
if [ -d "$HOME/.claude" ]; then
    mkdir -p "$HOME/.claude/mcp-servers/fast-whisper-mcp/"
    cp "$SCRIPT_DIR/mcp-server/"* "$HOME/.claude/mcp-servers/fast-whisper-mcp/" 2>/dev/null
    pip3 install --quiet "mcp[cli]>=1.2.0" 2>/dev/null
    echo "  OK: MCP Server copiado a ~/.claude/mcp-servers/fast-whisper-mcp/"
    echo "  Agregar a ~/.claude/settings.json manualmente:"
    echo '  "fast-whisper": {"command":"python3","args":["~/.claude/mcp-servers/fast-whisper-mcp/whisper_server.py"]}'
else
    echo "  SKIP: Claude Code no detectado (~/.claude/ no existe)"
fi

echo ""
echo "=== Instalacion completada ==="
echo ""
echo "Uso:"
echo "  Buscar 'Whisper' en el menu de KDE"
echo "  1. Whisper - Iniciar       (arranca el servicio)"
echo "  2. Whisper - Abrir interfaz (abre http://localhost:7860)"
echo "  3. Whisper - Detener       (detiene el servicio)"
echo ""
echo "Nota: El modelo large-v3 (~3 GB) se descarga en la primera transcripcion."
