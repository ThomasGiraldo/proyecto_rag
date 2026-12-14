# semana3/cambios — lo que hizo el grupo en la semana 3

**Configuración 3: búsqueda + verificación con Isabelle + corrección (hasta 5 intentos).**

## Prueba en vivo (sustentación)

1. Escribir el enunciado en `Sustentacion.thy` (en lugar de `ENUNCIADO AQUI`) y guardar.
2. Desde esta carpeta:

```
python vivo.py          # estilo libre
python vivo.py dn       # solo deducción natural
```

| Archivo | Qué es |
|---|---|
| `vivo.py` | convierte el `.thy` en benchmark y corre el asistente mostrando cada intento y el veredicto |
| `Sustentacion.thy` | plantilla para el ejercicio nuevo (trae la tabla de símbolos ASCII) |
| `Practica.thy` | dos ejercicios de práctica |
| `demostrar_bench.py` | corre el asistente sobre una pregunta de cualquier benchmark |

## Configuración 3 y control

| Archivo | Qué es |
|---|---|
| `config3_retomar.py` | igual a `config3.py` del curso, pero guarda tras cada pregunta y retoma si se corta |
| `respuestas_config3.json`, `veredictos_config3.json` | respuestas y veredictos de C3 |
| `informe_c3.json`, `resumen_c3.txt` | calificación: **4 aceptadas**, 44 rechazadas, 0 trampa, 10 sin respuesta |
| `salida_c3.txt`, `salida_c3_repeticion.txt` | salida de la corrida y de la repetición de las 28 preguntas agotadas por tiempo |
| `informe_c3_prueba.json` | prueba inicial con pocas preguntas |
| `demostrar_control.py`, `config3_control.py` | el control: 5 intentos **sin** devolver el error al modelo |
| `respuestas_control.json`, `veredictos_control.json`, `informe_control.json`, `resumen_control.txt`, `salida_control.txt` | resultados del control |
| `registros/config3.jsonl`, `registros/control.jsonl` | registro de cada intento (R5) |
| `registros/config3_con_timeouts.jsonl` | la corrida original con 120 s de espera, antes de repetir las agotadas |

## Archivo del curso que modificamos esta semana

| Archivo | Cambio |
|---|---|
| `semana3/taller/demostrar.py` | si el mejor intento es «trampa», la respuesta se entrega vacía (el registro lo conserva) |
