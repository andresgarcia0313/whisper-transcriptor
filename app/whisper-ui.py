#!/usr/bin/env python3
"""Whisper Transcriptor - GUI + API. Puerto 7860."""
import warnings; warnings.filterwarnings("ignore")
import os; os.environ["TOKENIZERS_PARALLELISM"] = "false"
import gradio as gr
from faster_whisper import WhisperModel

MODEL = None

def get_model(size="large-v3"):
    global MODEL
    if MODEL is None:
        print(f"Cargando modelo {size}...")
        MODEL = WhisperModel(size, device="cpu", compute_type="int8")
        print("Listo.")
    return MODEL

def transcribe(audio_path, language="es"):
    if not audio_path: return "Sin audio.", ""
    model = get_model()
    segments, info = model.transcribe(audio_path, language=language if language != "auto" else None, beam_size=5, vad_filter=True)
    lines = []
    for s in segments:
        m, sec = divmod(int(s.start), 60); h, m = divmod(m, 60)
        lines.append(f"[{h:02d}:{m:02d}:{sec:02d}] {s.text.strip()}")
    return "\n".join(lines), f"Idioma: {info.language} ({info.language_probability:.0%}) | {info.duration:.0f}s | {len(lines)} segmentos"

with gr.Blocks(title="Whisper") as app:
    gr.Markdown("# Whisper Transcriptor\nArrastra audio/video para transcribir.")
    with gr.Row():
        with gr.Column(scale=1):
            audio = gr.Audio(type="filepath", label="Audio/Video")
            lang = gr.Dropdown(["es","en","auto","pt","fr"], value="es", label="Idioma")
            btn = gr.Button("Transcribir", variant="primary")
        with gr.Column(scale=2):
            info = gr.Textbox(label="Info", lines=1)
            text = gr.Textbox(label="Transcripcion", lines=20)
    btn.click(fn=transcribe, inputs=[audio, lang], outputs=[text, info])

if __name__ == "__main__":
    print("http://localhost:7860")
    app.launch(server_name="0.0.0.0", server_port=7860)
