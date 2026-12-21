# Chat-Translator - Corrector ES

**English** · [Português](#português) · [Español](#español)

A companion addon for **Chat-Translator** (World of Warcraft) that **fixes Spanish spelling before translating** and adds game slang and acronyms.

Chat-Translator translates offline with a dictionary. A word typed the way it sounds ("kiero", "nesesito", "aser") or a chat abbreviation it doesn't know is left untranslated. This addon fixes the Spanish first, then lets Chat-Translator translate. In the other direction, it explains WoW acronyms to players who read in Spanish.

## What it does

### Spanish → English (what you type)

These are real outputs from the Chat-Translator 0.9.5 engine. "Before" is the output without this addon:

| Typed | Before | After |
|---|---|---|
| kiero ir a la mazmorra | kiero go to the dungeon | I want go to the dungeon |
| nesesito un tanke | nesesito a tank | need a tank |
| q aces? | that ace? | what are you doing? |
| toy cansao, mñn sigo | I'm cansao, tomorrow I continue | I'm tired, tomorrow I continue |
| kien tiene la llave? | kien has the key? | who has the key? |
| aora vuelvo | aora return | brb |
| tengo q irme a cenar | I have that go to have dinner | I have to go to have dinner |
| lo q quieras | it that want | whatever you want |
| haber si podemos matar al jefe | have if we can kill to the boss | let's see if we can kill the boss |
| osea, no entiendo | osseous, I don't understand | I mean, I don't understand |
| vamos otra ves | let's do another you see | let's go again |
| e perdido mi arma | and lost my weapon | I have lost my weapon |
| boy para alla | boy over there | on my way |
| voy a kickear al pícaro | I'm going to kickear to the rogue | I'm going to kick the rogue |
| estoy jugando de tanque | I'm playing of tank | I'm playing as tank |
| cura al pícaro porfa | healer to the rogue please | heal the rogue please |
| invita al druida | invite to the druid | invite the druid |

How it works:

1. **Hand-written list:** chat abbreviations and spellings ("q/k/ke" → "que", "osea", "nose", "talvez", "aces", "asta"…), plus context rules: "haber si" → "a ver si", "boy a" → "voy a", "ay que" → "hay que", "otra ves" → "otra vez", "e jugado" → "he jugado". "x q" ("por qué") is left as it is.
2. **Automatic corrector**, only for words the dictionary doesn't know:
   - **phonetic rules:** k/qu, b/v, c/s/z, y/ll, g/j, missing h, "-ao" → "-ado", final s and d…
   - **typo correction:** a missing, extra, swapped or adjacent letter on the Spanish keyboard (with ñ).

   It only accepts a correction that exists in Chat-Translator's own dictionary, so it never makes words up. If two words tie, it leaves the word as typed.
3. **Game verbs** missing from the dictionary: kickear, pulear, hilear, ressear, rushear, trollear, afkear, dispelear, tauntear, estunear. Conjugated forms work too ("kickeamos", "puleaste").
4. **English fixes for Spanish constructions:** the personal "a" ("kill to the boss" → "kill the boss") and "play of" → "play as".

### English → Spanish (what you read)

| English | Before | After |
|---|---|---|
| lf tank for hc | busco tanque para HC | busco tanque para HC (heroico) |
| pug group | pug grupo | pug (grupo aleatorio) grupo |
| wipe again | wipe otra vez | wipe (murió todo el grupo) otra vez |
| weekly vault | weekly abovedar | weekly Gran Cámara |
| dot him | puntear él | ponle DoTs |
| need a bres | necesita un bres | necesita una resurrección en combate |
| keystone +10 | keystone +10 | piedra angular +10 |

About 40 acronyms get an explanation (HC, GS, CR, BiS, LFR, BG, WQ, AoE, CC, BL, KOS, RIO, PUG, OT, MS/OS, proc, wipe, carry, boost, gank, alt…). You can turn this off with `/ctes siglas`.

**Spanish grammar review.** Chat-Translator translates word by word, so the Spanish you read often has wrong agreement or word order. The addon reviews it, using the gender and plural tables of the Chat-Translator es pack:

| English | Before | After |
|---|---|---|
| he has two swords | él tiene dos espada | él tiene dos espadas |
| the mobs are very strong | los bichos están muy fuerte | los bichos están muy fuertes |
| my friend are waiting for me | mi amigo están esperándome | mis amigos están esperándome |
| my sword is broken | mi espada está roto | mi espada está rota |
| you should not stand in the fire | deberías no quedarse en el fuego | no deberías quedarte en el fuego |
| do you want to join our group? | quieres unirse nuestro grupo? | ¿quieres unirte a nuestro grupo? |
| they will invite you later | van a invitación tú luego | van a invitarte luego |
| we are going to kill the boss now | vamos a matar el jefe ahora | vamos a matar al jefe ahora |
| I don't know where the vendor is | No sé dónde el vendedor está | No sé dónde está el vendedor |

Turn it off with `/ctes revision`.

## Reliability

- **84 tests**, including sentences that must come out exactly as they did without the addon, and a check that no entry repeats one Chat-Translator already has.
- **Grammar review:** of 19,770 English sentences from the Chat-Translator packs, 342 translations were changed (161 only by adding ¿ or ¡), all reviewed. Of 8,169 correct Spanish sentences in the es pack, none was changed.
- **Stress test:** 2,000 random typos in common chat words, run with 3 different seeds. About **91% fixed correctly, 1–2% fixed to a different word, 7% left as typed**.
- **Chat corpus:** of 54 chat sentences that were not used to write the rules, 25 changed, all for the better, and none got worse.
- If something fails in game, the addon turns itself off for the session and chat keeps the original translation. `/ctes off` removes every dictionary change.
- Cost: under 0.1 ms per line.

## Installation

Requires **Chat-Translator** and its Spanish pack (**ChatTranslator_esES**).

- **CurseForge:** install it through the app.
- **Manual:** copy the `Chat-Translator-Spelling-Correction-ES` folder to `World of Warcraft\<version>\Interface\AddOns\`.

**Works best with [Chat-Translator - Output Grammar Correction](https://github.com/renancr176/WoW-Chat-Translator-Output-Grammar-Correction).** This addon fixes the Spanish before translation, and the grammar addon fixes the English after it:

| Typed | Chat-Translator only | With both addons |
|---|---|---|
| kiero ir a la mazmorra | kiero go to the dungeon | I want to go to the dungeon |
| ¿kieres venir? | ¿kieres come? | Do you want to come? |
| tenemos q matar al jefe | we have that kill to the boss | we have to kill the boss |
| estoy jugando de healer | I'm playing of healer | I'm playing as a healer |
| tengo 20 años | I have 20 years | I am 20 years old |

## Commands

| Command | What it does |
|---|---|
| `/ctes` | shows the current settings |
| `/ctes on` / `/ctes off` | turns the corrector on / off |
| `/ctes siglas` | explain game acronyms on/off |
| `/ctes prueba <Spanish sentence>` | shows the corrections and the translation |
| `/ctes revision` | review of the Spanish translated from English on/off |
| `/ctes en <English sentence>` | shows the Spanish translation and what the review changed |

## For developers

The addon wraps `ChatTranslator.Engine.Translate` at runtime and adds entries to the Spanish pack's dictionary when it loads. It changes none of Chat-Translator's files.

- `Spell.lua`: the corrector (phonetic rules, glued words, edit distance 1 with the Spanish keyboard)
- `Grammar.lua`: English fixes for Spanish constructions
- `Data/Corrections.lua`: hand-written corrections and context rules
- `Data/Espanol.lua`: game verbs and phrases (es → en)
- `Data/Siglas.lua`: acronyms and slang (en → es)
- `Revision.lua`: grammar review of the Spanish translated from English
- `Core.lua`: the wrapper and the `/ctes` command

Tests (Lua 5.1 through [lupa](https://pypi.org/project/lupa/): `pip install lupa`):

```
python tests/runlua.py tests/compat.lua <ChatTranslator folder> .     # compatibility with a Chat-Translator version
python tests/runlua.py tests/revision.lua <ChatTranslator folder> . limpo|corpus   # en→es review scans
python tests/runlua.py tests/test.lua <ChatTranslator-0.9.5 folder> . [show]
python tests/runlua.py tests/stress.lua <ChatTranslator-0.9.5 folder> . x <seed>
python tests/runlua.py tests/stress.lua <ChatTranslator-0.9.5 folder> . sweep
python tests/runlua.py tests/corpus.lua <ChatTranslator-0.9.5 folder> .
```

Build the .zip for CurseForge: `python build.py` (written to `dist/`). Build the logo: `python tools/make_logo.py`.

Maintaining with [Claude Code](https://claude.com/claude-code): `CLAUDE.md` describes the architecture and rules, and `.claude/skills/` has the steps to update for a new Chat-Translator version (`atualizar-chattranslator`), release a version (`nova-versao`) and adjust rules (`ajustar-regras`).

---

## Português

Addon complementar do **Chat-Translator** (World of Warcraft) que **corrige a ortografia do espanhol antes de traduzir** e acrescenta gírias e siglas do jogo.

O Chat-Translator traduz offline, com dicionário. Uma palavra escrita do jeito que se fala ("kiero", "nesesito", "aser") ou uma abreviação de chat que ele não conhece fica sem tradução. Este addon corrige o espanhol primeiro e depois deixa o Chat-Translator traduzir. No sentido inverso, explica as siglas do WoW para quem lê em espanhol.

Os exemplos estão nas [tabelas da seção em inglês](#what-it-does). Resumo:

- **Lista feita à mão:** abreviações de chat ("q/k/ke" → "que", "osea", "nose", "talvez"…) e regras de contexto: "haber si" → "a ver si", "boy a" → "voy a", "ay que" → "hay que", "otra ves" → "otra vez", "e jugado" → "he jugado".
- **Corretor automático:** regras fonéticas do espanhol (k/qu, b/v, c/s/z, y/ll, g/j, h que falta, "-ao" → "-ado") e erros de digitação no teclado espanhol. Só aceita palavras que existem no dicionário do Chat-Translator.
- **Verbos do jogo:** kickear, pulear, hilear, ressear e outros, com as formas conjugadas.
- **Inglês:** corrige o "a" pessoal do espanhol ("kill to the boss" → "kill the boss") e "play of" → "play as".
- **Siglas para quem lê em espanhol:** cerca de 40 siglas ganham explicação ("HC" → "HC (heroico)"). Desliga com `/ctes siglas`.
- **Revisão do espanhol que chega do inglês:** concordância ("dos espada" → "dos espadas", "los bichos están muy fuerte" → "fuertes"), ordem ("deberías no" → "no deberías", "dónde el vendedor está" → "dónde está el vendedor"), "unirse nuestro grupo" → "unirte a nuestro grupo", "matar el jefe" → "matar al jefe", "van a invitación tú" → "van a invitarte" e os sinais ¿ ¡. Desliga com `/ctes revision`.

**Confiabilidade:** 84 testes. A revisão mudou 342 de 19.770 traduções do inglês (161 só com ¿ ou ¡) e nenhuma de 8.169 frases em espanhol correto. No teste de estresse, cerca de 91% dos erros de digitação são corrigidos certo, 1–2% viram outra palavra e 7% ficam como foram digitados. Em 54 frases de chat que não foram usadas para criar as regras, 25 mudaram, todas para melhor, e nenhuma piorou.

**Instalação:** precisa do **Chat-Translator** e do pacote **ChatTranslator_esES**. Pelo app do CurseForge, ou copiando a pasta `Chat-Translator-Spelling-Correction-ES` para `World of Warcraft\<versão>\Interface\AddOns\`. Funciona melhor junto com o **Chat-Translator - Output Grammar Correction**.

**Comandos:** `/ctes`, `/ctes on` / `/ctes off`, `/ctes siglas`, `/ctes prueba <frase em espanhol>`, `/ctes revision`, `/ctes en <frase em inglês>`.

---

## Español

Addon complementario de **Chat-Translator** (World of Warcraft) que **corrige la ortografía del español antes de traducir** y añade jerga y siglas del juego.

Chat-Translator traduce sin conexión, con un diccionario. Una palabra escrita como suena ("kiero", "nesesito", "aser") o una abreviatura de chat que no conoce se queda sin traducir. Este addon corrige primero el español y luego deja que Chat-Translator traduzca. En el sentido contrario, explica las siglas de WoW a quien lee en español.

### Qué hace

- **Lista hecha a mano:** abreviaturas de chat ("q/k/ke" → "que", "osea", "nose", "talvez", "aces", "asta"…) y reglas de contexto: "haber si" → "a ver si", "boy a" → "voy a", "ay que" → "hay que", "otra ves" → "otra vez", "e jugado" → "he jugado". "x q" ("por qué") se deja como está.
- **Corrector automático**, solo para palabras que el diccionario no conoce: reglas fonéticas (k/qu, b/v, c/s/z, y/ll, g/j, h que falta, "-ao" → "-ado", s y d finales…) y errores de tecleo en el teclado español (con ñ). Solo acepta palabras que existen en el diccionario de Chat-Translator; si dos empatan, deja la palabra como se escribió.
- **Verbos del juego** que faltan en el diccionario: kickear, pulear, hilear, ressear, rushear, trollear, afkear, dispelear, tauntear, estunear, también conjugados ("kickeamos", "puleaste").
- **Arreglos del inglés:** la "a" personal ("matar al jefe" → "kill the boss", no "kill to the boss") y "jugar de" → "play as".
- **Siglas para quien lee en español:** unas 40 siglas llevan explicación ("HC" → "HC (heroico)", "wipe" → "wipe (murió todo el grupo)", "vault" → "Gran Cámara"). Se desactiva con `/ctes siglas`.
- **Revisión del español que llega del inglés:** concordancia ("dos espada" → "dos espadas", "mi espada está roto" → "rota", "mi amigo están" → "mis amigos están"), orden ("deberías no" → "no deberías", "dónde el vendedor está" → "dónde está el vendedor"), "unirse nuestro grupo" → "unirte a nuestro grupo", "matar el jefe" → "matar al jefe", "van a invitación tú" → "van a invitarte" y los signos ¿ ¡. Se desactiva con `/ctes revision`.

Ejemplos con la traducción real antes y después en las [tablas de la sección en inglés](#what-it-does).

### Fiabilidad

- **84 pruebas**, incluidas frases que deben salir igual que sin el addon.
- **Revisión:** de 19.770 frases en inglés de los paquetes de Chat-Translator cambió 342 traducciones (161 solo con ¿ o ¡), todas revisadas; de 8.169 frases en español correcto del paquete, ninguna.
- **Prueba de estrés:** 2.000 errores de tecleo aleatorios. Cerca del **91 % se corrige bien, el 1–2 % se cambia por otra palabra y el 7 % queda como se escribió**.
- **Corpus de chat:** de 54 frases que no se usaron para escribir las reglas, cambiaron 25, todas a mejor, y ninguna empeoró.
- Si algo falla en el juego, el addon se desactiva durante la sesión y el chat sigue con la traducción original.

### Instalación

Necesita **Chat-Translator** y su paquete en español (**ChatTranslator_esES**).

- **CurseForge:** instálalo desde la aplicación.
- **Manual:** copia la carpeta `Chat-Translator-Spelling-Correction-ES` en `World of Warcraft\<versión>\Interface\AddOns\`.

Funciona mejor junto con **Chat-Translator - Output Grammar Correction**, que corrige la gramática del inglés después de la traducción.

### Comandos

| Comando | Qué hace |
|---|---|
| `/ctes` | muestra la configuración |
| `/ctes on` / `/ctes off` | activa / desactiva el corrector |
| `/ctes siglas` | activa/desactiva la explicación de siglas |
| `/ctes prueba <frase en español>` | muestra las correcciones y la traducción |
| `/ctes revision` | activa/desactiva la revisión del español traducido del inglés |
| `/ctes en <frase en inglés>` | muestra la traducción al español y lo que cambió la revisión |
