# semana1/cambios — lo que hizo el grupo en la semana 1

**Configuración 1 (línea base): solo el modelo, sin búsqueda ni Isabelle.**

| Archivo | Qué es |
|---|---|
| `respuestas_config1.json` | respuestas del asistente a las 58 preguntas de R1 |
| `informe_c1.json`, `resumen_c1.txt` | calificación con `evaluar.py`: 0 aceptadas, 27 rechazadas, 4 trampa, 27 sin respuesta |
| `salida_c1.txt` | lo que imprimió la corrida |
| `registros/config1.jsonl` | registro de cada pregunta (requisito R5) |
| `registros/config1_incompleto.jsonl` | un primer intento de corrida que se cortó por tiempo (se conserva como evidencia) |

Se corre desde esta carpeta con `python ../taller/config1.py`.

## Archivos del curso que modificamos esta semana

| Archivo | Cambio |
|---|---|
| `semana1/taller/modelo.py` | espera al modelo 400 s en vez de 120 s (PC sin GPU) |
| `Recursos/verificador.py` | llama a Isabelle por el Cygwin de Isabelle para que funcione en Windows |
