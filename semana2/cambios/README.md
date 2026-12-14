# semana2/cambios — lo que hizo el grupo en la semana 2

**Configuración 2: el modelo con búsqueda en el corpus (BM25).**

| Archivo | Qué es |
|---|---|
| `respuestas_config2.json` | respuestas a las 58 preguntas de R1 |
| `informe_c2.json`, `resumen_c2.txt` | calificación: 0 aceptadas, 23 rechazadas, 0 trampa, 35 sin respuesta |
| `salida_c2.txt` | lo que imprimió la corrida |
| `registros/config2.jsonl` | registro de cada pregunta: pasajes recuperados, mensajes y respuesta (R5) |
| `indice_antes.json` | el índice **antes** de ampliar el corpus; sirve para comparar en `semana4/cambios/medir_corpus_FN.py` |

Se corre desde esta carpeta con `python ../taller/config2.py`.

Esta semana no modificamos archivos del curso. El índice actual se
reconstruye con `python ../taller/indexar.py` (queda en `semana2/taller/indice.json`).
