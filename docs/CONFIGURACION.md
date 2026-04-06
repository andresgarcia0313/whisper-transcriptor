# Notas de configuración

## Arquitectura

```
Usuario (navegador)          Claude Code (CLI)
       |                            |
       v                            v
  Gradio WebUI               MCP Server
  localhost:7860         fast-whisper-mcp
       |                            |
       +--------+-------------------+
                |
         faster-whisper
         modelo large-v3
                |
             ffmpeg
         (conversión audio)
```

## Archivos instalados

| Archivo | Ubicación | Propósito |
|---------|-----------|-----------|
| whisper-ui.py | ~/Aplicaciones/ | Aplicación Gradio |
| whisper-ui.service | ~/.config/systemd/user/ | Servicio systemd |
| whisper-iniciar.desktop | ~/.local/share/applications/ | Lanzador KDE |
| whisper-detener.desktop | ~/.local/share/applications/ | Lanzador KDE |
| whisper-abrir.desktop | ~/.local/share/applications/ | Lanzador KDE |
| whisper_server.py | ~/.claude/mcp-servers/fast-whisper-mcp/ | MCP Server |

## Puertos

| Puerto | Servicio | Protocolo |
|--------|----------|-----------|
| 7860 | Whisper UI (Gradio) | HTTP |

## Modelo

El modelo `large-v3` se descarga automaticamente de Hugging Face en la primera ejecución.
Se almacena en `~/.cache/huggingface/hub/`.
Peso aproximado: 3 GB.

Para usar un modelo más ligero, editar `whisper-ui.py` y cambiar `large-v3` por `small` o `medium`.

## Configuración MCP para Claude Code

Agregar a `~/.claude/settings.json`:

```json
{
  "mcpServers": {
    "fast-whisper": {
      "command": "python3",
      "args": ["/home/USUARIO/.claude/mcp-servers/fast-whisper-mcp/whisper_server.py"],
      "env": {
        "WHISPER_MODEL": "large-v3",
        "WHISPER_DEVICE": "cpu",
        "WHISPER_COMPUTE_TYPE": "int8",
        "WHISPER_LANGUAGE": "es"
      }
    }
  }
}
```

## Solución de problemas

### El servicio no arranca
```bash
journalctl --user -u whisper-ui -n 20
```

### Puerto 7860 ocupado
```bash
lsof -i :7860
kill $(lsof -t -i :7860)
```

### Modelo no descarga
Verificar conexion a internet y espacio en disco (~3 GB necesarios).

### Audios no se transcriben
Verificar que ffmpeg esta instalado: `ffmpeg -versión`
