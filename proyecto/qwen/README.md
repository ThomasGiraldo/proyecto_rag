# Experimento con Qwen2.5-Coder 7B (anexo A.2 del informe)

Hecho **después de la entrega** (14 y 15 de diciembre de 2026) por Samuel Efrén Castro,
con el mismo asistente y `qwen2.5-coder:7b` en Ollama en vez de `gemma3:4b`.

| Archivo | Qué es |
|---|---|
| `c1_c2_qwen_salida.txt` | salida de `correr_todo.sh`: C1 y C2 sí corrieron con Qwen. C3, control y Funciones dicen «Retomando…»: son los resultados viejos de Gemma, recalificados |
| `c3_y_FN_qwen_salida.txt` | C3 sobre R1 y el asistente sobre Funciones con Qwen, corridos desde carpetas nuevas (`semana3/qwen`, `semana4/qwen`) |
| `resumen_c3_qwen.txt` | calificación de C3 con `evaluar.py`: 53 aceptadas, 1 estilo, 4 rechazadas |
| `resumen_FN_qwen.txt` | calificación de Funciones con `evaluar.py`: 3 aceptadas (A1, A3a, A4), 22 rechazadas |

Resultados (R1): C1 = 3 aceptadas y 7 trampas; C2 = 54 aceptadas y 1 estilo; C3 = 53 y 1 estilo.
Los registros completos (`registros/*.jsonl`) quedaron en el computador de Samuel.
