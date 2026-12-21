# Changelog

## 0.2.1

**English**
- Grammar review fix: "el ayuda" → "la ayuda". The rule that keeps "el agua" / "el arma" (feminine nouns starting with a stressed "a") now uses a list, so it no longer blocks "la ayuda", "la arena" and other feminine words starting with "a".

**Español**
- Corrección de la revisión gramatical: "el ayuda" → "la ayuda". La regla que mantiene "el agua" / "el arma" (sustantivos femeninos que empiezan por "a" tónica) ahora usa una lista, así que ya no bloquea "la ayuda", "la arena" y otras palabras femeninas que empiezan por "a".

## 0.2.0

**English**
- New: grammar review of the Spanish you read when another player writes in English (English → Spanish). It uses the gender and plural tables of the Chat-Translator es pack:
  - agreement: "dos espada" → "dos espadas", "los bichos están muy fuerte" → "fuertes", "mi espada está roto" → "rota", "mi amigo están" → "mis amigos están"
  - word order: "deberías no quedarse" → "no deberías quedarte", "dónde el vendedor está" → "dónde está el vendedor"
  - "unirse nuestro grupo" → "unirte a nuestro grupo", "matar el jefe" → "matar al jefe", "van a invitación tú" → "van a invitarte", "el el" → "el"
  - opening question and exclamation marks: "estás listo?" → "¿estás listo?"
- Checked on 19,770 English sentences (342 translations changed, all reviewed) and on 8,169 correct Spanish sentences (no change).
- Commands: `/ctes revision` turns the review on/off; `/ctes en <sentence>` shows the translation and what was changed.

**Español**
- Nuevo: revisión gramatical del español que lees cuando otro jugador escribe en inglés (inglés → español). Usa las tablas de género y plural del paquete es de Chat-Translator:
  - concordancia: "dos espada" → "dos espadas", "los bichos están muy fuerte" → "fuertes", "mi espada está roto" → "rota", "mi amigo están" → "mis amigos están"
  - orden de las palabras: "deberías no quedarse" → "no deberías quedarte", "dónde el vendedor está" → "dónde está el vendedor"
  - "unirse nuestro grupo" → "unirte a nuestro grupo", "matar el jefe" → "matar al jefe", "van a invitación tú" → "van a invitarte", "el el" → "el"
  - signos de apertura: "estás listo?" → "¿estás listo?"
- Comprobado en 19.770 frases en inglés (342 traducciones cambiadas, todas revisadas) y en 8.169 frases en español correcto (ningún cambio).
- Comandos: `/ctes revision` activa/desactiva la revisión; `/ctes en <frase>` muestra la traducción y lo que cambió.

## 0.1.1

**English**
- New icon: the Chat-Translator logo with an "ES" banner, so it is easy to recognize as a Chat-Translator add-on.

**Español**
- Icono nuevo: el logo de Chat-Translator con una franja "ES", para reconocerlo fácilmente como complemento de Chat-Translator.

## 0.1.0

**English**
- First release.
- Spanish spelling correction before translating:
  - chat abbreviations: "q/k/ke" → "que", "osea", "nose", "talvez"
  - context rules: "haber si" → "a ver si", "boy a" → "voy a", "ay que" → "hay que", "otra ves" → "otra vez", "e jugado" → "he jugado"
  - phonetic rules: "kiero" → "quiero", "nesesito" → "necesito", "cansao" → "cansado"
  - typos on the Spanish keyboard

  It only accepts words that exist in Chat-Translator's dictionary. About 91% of random typos are fixed correctly.
- Game verbs missing from the dictionary (kickear, pulear, hilear, ressear…), including conjugated forms.
- English fixes for Spanish constructions: "kill to the boss" → "kill the boss", "playing of healer" → "playing as healer", "cura al tanque" → "heal the tank".
- English → Spanish: explanations for about 40 WoW acronyms ("HC" → "HC (heroico)", "wipe" → "wipe (murió todo el grupo)"), and "vault" now reads "Gran Cámara". You can turn the explanations off with `/ctes siglas`.
- Commands: `/ctes on | off | siglas | prueba <frase>`.

**Español**
- Primera versión.
- Corrección ortográfica del español antes de traducir:
  - abreviaturas de chat: "q/k/ke" → "que", "osea", "nose", "talvez"
  - reglas de contexto: "haber si" → "a ver si", "boy a" → "voy a", "ay que" → "hay que", "otra ves" → "otra vez", "e jugado" → "he jugado"
  - reglas fonéticas: "kiero" → "quiero", "nesesito" → "necesito", "cansao" → "cansado"
  - errores de tecleo en el teclado español

  Solo acepta palabras que existen en el diccionario de Chat-Translator. Cerca del 91 % de los errores de tecleo aleatorios se corrige bien.
- Verbos del juego que faltaban en el diccionario (kickear, pulear, hilear, ressear…), también conjugados.
- Arreglos del inglés en construcciones del español: "kill to the boss" → "kill the boss", "playing of healer" → "playing as healer", "cura al tanque" → "heal the tank".
- Inglés → español: unas 40 siglas de WoW llevan explicación ("HC" → "HC (heroico)", "wipe" → "wipe (murió todo el grupo)"), y "vault" ahora se lee "Gran Cámara". Las explicaciones se desactivan con `/ctes siglas`.
- Comandos: `/ctes on | off | siglas | prueba <frase>`.
