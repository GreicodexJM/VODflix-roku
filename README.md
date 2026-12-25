# Cliente Roku — DalePlay

> Documentación actualizada de producto, paridad entre clientes y releases en `/home/javier/Documents/Projects/DalePlay/docs/` (`FEATURES.md`, `TESTING.md`, `RELEASE_CHECKLIST.md`, `API_CONTRACT.md`). Este README conserva notas técnicas históricas (la app antes se llamaba VODflix).

Canal SceneGraph/BrightScript para Roku Express. Consume el mismo servidor que la app Android TV y usa **solo `hlsUrl`** para la película (el servidor hace el remux HLS; el cliente no intenta reproducir MKV/HEVC directamente). El avance local se reproduce como MP4 desde `/api/trailer/:titleId`.

- Navegación solo con control remoto (D-pad + OK + Atrás).
- Pantallas: catálogo con búsqueda/filtros, ficha con episodios, selector de fuentes con ETA y audio, cuenta regresiva con avance local, reproductor HLS.
- Sin publicidad, analíticas ni SDKs de terceros. Solo habla con la URL del servidor configurada.
- Todos los textos de interfaz están en `source/Strings.brs`.

## Requisitos

- Roku con **modo desarrollador** activado (Roku OS actualizado; el nodo `KeyboardDialog` clásico se usa por compatibilidad).
- Roku y el PC del servidor en la misma LAN.
- El servidor debe estar encendido y accesible, por ejemplo `http://192.168.68.105:8787`.

## Modo desarrollador y sideload

Proceso verificado contra la documentación oficial de Roku (noviembre de 2026):

1. En el control remoto: **Home ×3, Arriba ×2, Derecha, Izquierda, Derecha, Izquierda, Derecha**.
2. Anota la URL/IP que muestra la pantalla, habilita **Development Application Installer**, acepta el acuerdo de licencia y define una contraseña (se reinicia el Roku).
3. En un navegador de la LAN abre `http://<IP-del-Roku>` e inicia sesión con usuario `rokudev` y la contraseña anterior.
4. En **Development Application Installer**, elige compresión **zip** (o squashfs) y sube el ZIP.
5. El canal aparece en la fila inferior del inicio del Roku y se inicia automáticamente.
6. Consola de depuración: `telnet <IP-del-Roku> 8085`.

Referencias oficiales:

- <https://developer.roku.com/docs/developer-program/getting-started/developer-setup.md>
- <https://developer.roku.com/docs/developer-program/getting-started/hello-world.md>

## Empaquetar

El ZIP debe contener `manifest`, `source/` y `components/` en la raíz (no la carpeta que los contiene):

```bash
cd /home/javier/Documents/Projects/DalePlay/roku
./scripts/package.sh
# Resultado: dist/vodflix-roku.zip
```

`package.sh` hace exactamente:

```bash
zip -r dist/vodflix-roku.zip manifest source components
```

Sube `dist/vodflix-roku.zip` desde el navegador del Roku. Solo puede haber un canal sideloaded a la vez; si reinstalas la misma versión, borra el canal antes.

## Iconos y splash

`images/` contiene los gráficos declarados en `manifest` (`mm_icon_focus_{fhd,hd,sd}`, `mm_icon_side_{hd,sd}`, `splash_screen_{fhd,hd,sd}`). Se regeneran con:

```bash
python3 scripts/make_artwork.py
```

La filosofía visual («Señal nocturna») está en [`ARTWORK.md`](ARTWORK.md); la tipografía usada es Outfit Bold (OFL, en `scripts/artwork/`).

## Interfaz (estilo Netflix)

- **Catálogo**: barra superior con **Inicio · Películas · Series · Buscar · Ajustes**, un *hero* grande con el fondo, título, metadatos y sinopsis del póster enfocado, y debajo un `RowList` con filas (*Populares*, *Películas*, *Series* o *Resultados*). El póster enfocado crece y se ilumina; las filas no enfocadas se atenúan.
- **Ficha**: fondo a pantalla ancha, título, metadatos, géneros y sinopsis. En películas: **Reproducir** (elige la mejor fuente automáticamente) y **Fuentes** (lista manual). En series: lista de episodios con carátula de texto (código, nombre y sinopsis); al elegir un episodio se abre su ficha con **Reproducir**, **Fuentes** y **Volver a episodios**.
- **Fuentes**: lista vertical con calidad, audio, confianza, semillas, tamaño, ETA y nombre del archivo; OK reproduce esa fuente.
- **Ajustes** (también con la tecla `*` / Info en cualquier vista): servidor, usuario, contraseña, audio preferido y volver.
- **Reproductor**: fondo del título, cuenta regresiva con avance local y video HLS a pantalla completa.
- **Mando**: en el catálogo, Izquierda/Derecha mueven entre pósters y Arriba/Abajo cambian de fila; **Arriba desde la primera fila entra en el menú superior** (Inicio/Películas/Series/Buscar/Ajustes), donde Izquierda/Derecha mueven, OK activa y Abajo vuelve a los pósters. En la ficha, Izquierda/Derecha mueven entre **Reproducir / Fuentes / Volver**. En Ajustes, Arriba/Abajo recorren las opciones. La tecla `*` (Info/Options) abre o cierra Ajustes desde cualquier vista excepto el reproductor. Atrás vuelve a la vista anterior. Desde el móvil se controla por ECP (`POST /keypress/<tecla>`).

## Uso

1. Al abrir el canal por primera vez intenta cargar el catálogo desde `http://192.168.68.105:8787`.
2. **Ajustes → Cambiar servidor** abre el teclado del Roku para escribir `http://IP:8787` (o la URL HTTPS del túnel si el Roku la soporta). Se guarda en el registro del canal (`lanvod`).
3. **Ajustes → Usuario** y **Ajustes → Contraseña** guardan las credenciales de VODflix (usuario por defecto `familia`). `ApiTask` envía `X-Vodflix-User` / `X-Vodflix-Password` en las llamadas a la API; el video HLS, el tráiler y las imágenes son públicos por `playId`/título.
4. **Ajustes → Audio preferido** rota entre Latino (`es-MX`), Castellano (`es-ES`), Español (latino o castellano) y Sin preferencia. El servidor ordena las fuentes con esa preferencia y el cliente muestra siempre idioma + confianza.
5. **Buscar** abre el teclado; **Películas / Series / Todo** filtran; **Más resultados** pagina.
6. En una serie se elige episodio; en una película se pulsa **Elegir fuente**.
7. En la lista de fuentes cada elemento muestra calidad, audio, confianza, semillas, tamaño y ETA. OK sobre una fuente inicia la reproducción.
8. El servidor elige la fuente recomendada (caché → semillas → bonificación de audio → ffprobe → calidad), prueba alternativas si falla y prepara el HLS; responde con `etaSeconds`, `hlsUrl`, `trailerUrl` y `trailerCached`.
9. Cuenta regresiva:
   - ETA ≤ 4 s: sin avance, va directo a la película.
   - 4 s < ETA ≤ 25 s y avance en caché: reproduce el MP4 local silenciado con el texto de cuenta regresiva encima.
   - ETA > 25 s: mantiene el póster y luego pasa al avance al entrar en los últimos 25 s.
10. Reproducción HLS a pantalla completa con los controles nativos del nodo `Video`. Atrás guarda la posición (`POST /api/resume`) y detiene la sesión (`POST /api/play/:playId/stop`, alias que usa solo GET/POST porque `roUrlTransfer` devuelve el cuerpo de forma fiable con esos métodos).
11. Al terminar, la reanudación se borra y se vuelve a la ficha.

## Notas de compatibilidad

- El servidor decide el formato: HLS con video H.264 y audio AAC. Si la fuente es HEVC/AV1 o supera `stream.hls.maxHeight`, el servidor recodifica; si no, hace stream copy. El cliente nunca abre MKV.
- Los segmentos HLS pueden durar más de `segmentSeconds` cuando se hace stream copy, porque los cortes caen en keyframes reales (en las pruebas: 10 s con un fuente con keyframes cada 10 s). Con recodificación se fuerzan keyframes cada `segmentSeconds` (6 s por defecto).
- `KeyboardDialog` es el diálogo clásico; Roku recomienda `StandardKeyboardDialog` en canales nuevos. Se dejó el clásico por compatibilidad con Roku Express antiguos. Si tu Roku tiene Roku OS 11+, puedes cambiarlo en `components/MainScene.brs` (`CreateObject("roSGNode", "StandardKeyboardDialog")`).
- No se pudo probar en un Roku físico desde este equipo (no hay Roku conectado en la LAN de desarrollo). El proyecto pasa el análisis sintáctico y de tipos de BrightScript con `brighterscript` 0.73.10 (`typeChecking: true`, sin errores).
- Subtítulos: el servidor los ofrece en `/api/subtitles/...`; esta versión de Roku no los solicita (el contrato de subtítulos se cumple en Android TV). Se puede añadir `SubtitleTracks` al `ContentNode` en una iteración posterior.

## Estructura

```text
roku/
  manifest
  source/
    main.brs             arranque del canal
    Strings.brs          todos los textos en español
  components/
    MainScene.xml/.brs   catálogo, ficha, fuentes, ajustes y reproductor
    PosterItem.xml/.brs  tarjeta de póster del MarkupGrid
    ApiTask.xml/.brs     tareas HTTP (roUrlTransfer) en hilo aparte
  scripts/package.sh
  dist/vodflix-roku.zip
```
