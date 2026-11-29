# 3. Se implementa el poder repetir el audio generado

Date: 2026-11-29

## Status

Accepted

## Context

En la experiencia del uso diario se queda la necesidad de poder repetir lo que se escuchó. Es altamente necesario y útil, y hacen falta muchas repeticiones.

## Decision

Se implementa la orden de repetir el último audio con Ctrl+R, válida solo en la terminal donde corre el programa. Un módulo nuevo, KeyboardTerminal, consulta el teclado en cada ciclo de polling, y el módulo de voz reproduce el audio guardado en ~/.cache/explainme/last.wav sin volver a llamar a Piper ni a la IA.

## Consequences

Parece mucho trabajo y es una distracción para otros proyectos.

Mientras corre, el programa altera el modo de la terminal y lo restaura al salir.

El detalle de lo implementado está en la fusión 4c1cd09, de la rama control-repite-speak.
