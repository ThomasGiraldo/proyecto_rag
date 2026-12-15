# Experimento con Qwen2.5-Coder 7B (sección 5 del informe)

Hecho por Samuel Efrén Castro (14 y 15 de diciembre de 2026), con el mismo asistente y
`qwen2.5-coder:7b` en Ollama en vez de `gemma3:4b`.

| Archivo | Qué es |
|---|---|
| `c1_c2_qwen_salida.txt` | salida de `correr_todo.sh`: C1 y C2 sí corrieron con Qwen. C3, control y Funciones dicen «Retomando…»: son los resultados viejos de Gemma, recalificados |
| `respuestas_config1_qwen.json`, `respuestas_config2_qwen.json` | respuestas de C1 y C2 con Qwen (para `evaluar.py`) |
| `config1_qwen.jsonl`, `config2_qwen.jsonl` | registros de C1 y C2 con Qwen (R5): pasajes, prompt y respuesta de cada pregunta |
| `c3_y_FN_qwen_salida.txt` | C3 sobre R1 y el asistente sobre Funciones con Qwen, corridos desde carpetas nuevas (`semana3/qwen`, `semana4/qwen`) |
| `resumen_c3_qwen.txt` | calificación de C3 con `evaluar.py`: 53 aceptadas, 1 estilo, 4 rechazadas |
| `resumen_FN_qwen.txt` | calificación de Funciones con `evaluar.py`: 3 aceptadas (A1, A3a, A4), 22 rechazadas |

Resultados en R1: C1 = 3 aceptadas y 7 trampas; C2 = 54 aceptadas y 1 estilo; C3 = 53 y 1 estilo.
En C2, 49 de las 58 respuestas son copia textual de un pasaje recuperado.

Los registros de C3 y de Funciones con Qwen quedaron en el computador de Samuel.
