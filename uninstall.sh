#!/bin/bash
# Desinstalador de Whisper Transcriptor
echo "=== Whisper Transcriptor - Desinstalador ==="

systemctl --user stop whisper-ui 2>/dev/null
systemctl --user disable whisper-ui 2>/dev/null
rm -f ~/.config/systemd/user/whisper-ui.service
systemctl --user daemon-reload 2>/dev/null
echo "Servicio systemd eliminado"

rm -f ~/Aplicaciones/whisper-ui.py
echo "Aplicacion eliminada"

rm -f ~/.local/share/applications/whisper-iniciar.desktop
rm -f ~/.local/share/applications/whisper-detener.desktop
rm -f ~/.local/share/applications/whisper-abrir.desktop
echo "Lanzadores KDE eliminados"

rm -rf ~/.claude/mcp-servers/fast-whisper-mcp/ 2>/dev/null
echo "MCP Server eliminado"

echo ""
echo "Desinstalacion completada."
echo "Los paquetes Python (faster-whisper, gradio) no se eliminaron."
echo "Para eliminarlos: pip3 uninstall faster-whisper gradio"
