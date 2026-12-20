---
name: ajustar-regras
description: Use quando uma tradução sai errada por causa (ou por falta) deste complemento: palavra espanhola mal corrigida, verbo ou jargão do jogo faltando, inglês ruim na saída es→en, ou espanhol errado na revisão en→es ("dos espada", "unirse nuestro grupo"). Também quando o usuário pedir uma regra nova. Ensina a escolher a camada certa, testar e provar que não há falsos positivos.
---

# Corrigir ou adicionar uma regra (ES)

## 1. Reproduzir

Escreva um script no scratchpad. Copie o começo de `tests/test.lua` (núcleo, pacote es e complemento) e imprima:
- `Engine.Translate(frase, "es", "en")`, com `st.spell` e `st.corrected`;
- ou `Engine.Translate(frase, "en", "es")`, com `st.beforeRevision` e `st.revision`.

Compare com `mine.DB().enabled = false` (é o que o `same()` e o modo `show` fazem). No jogo, o equivalente é `/ctes prueba <frase>` e `/ctes en <frase>`.

## 2. Escolher a camada

| Problema | Onde |
|---|---|
| Abreviação ou erro fixo ("xa", "tons", "aser") | `Data/Corrections.lua` → `CORRECTIONS` |
| Depende da vizinha ("q" → "que", menos depois de "x"; "boy a" → "voy a") | `Data/Corrections.lua` → `CONTEXT` (`ifNext`, `ifPrev`, `ifNextPat`, `unlessPrev`) |
| Erro de digitação ou fonético genérico | `Spell.lua` (regras fonéticas, teclado com ñ, escolha por peso). Rode o `stress.lua` com as 3 seeds |
| Verbo ou frase do jogo es→en | `Data/Espanol.lua` (`ES_SLANG`: basta o infinitivo, o `Morph` do pacote conjuga; `ES_PHRASES`) |
| Sigla ou jargão en→es | `Data/Siglas.lua` (`EN_ADD`, `EN_EXPLAIN`, `EN_PHRASES`) |
| Construção espanhola que vira inglês ruim ("kill to the boss", "playing of healer") | `Grammar.lua` → `PostFix` (palavra a palavra; um `gsub` amplo já engoliu "going to kick") |
| Gramática genérica do inglês | O complemento irmão `Chat-Translator-Output-Grammar-Correction` |
| Espanhol errado na tradução en→es | `Revision.lua` (regras e listas) |

Lembre do motor: uma frase do pacote consome palavras pela correspondência mais longa. Por isso uma `ES_PHRASES` pode nunca casar, como "jugando de" depois de "estoy jugando". Nesse caso, corrija no inglês.

## 3. Escrever a regra com cuidado

- **`Revision.lua`:**
  - Use as tabelas do pacote.
  - O gênero `"x"` é ambíguo: não aja com ele, ou ponha a palavra em `EXTRA_GENDER`.
  - Adjetivos invariáveis que faltam vão em `EXTRA_ADJ`.
  - Na dúvida, não aja: `AMBIGUOUS`, `BEFORE_PRON`, `NO_CLITIC`, `NOT_ADJ`, `SING_PRON`.
- Falsos positivos já encontrados:
  - "la" e "las" como pronome ("no la encuentro", "te la vendo");
  - "estas loco" (estás) e "tu mandas" (tú);
  - "debería" (1ª ou 3ª pessoa);
  - "tener tú hecho" (have you done), que não vira "tenerte";
  - "hazlo tú mismo"; "qué hacer tú" (pergunta);
  - "unirse al grupo" já está certo;
  - "bolsas" guardado como singular masculino na tabela;
  - "el agua" / "un arma" (a tônica).
- Os sinais ¿ ¡ não são postos em texto com links do jogo ("|").

## 4. Testar

1. Em `tests/test.lua`, acrescente:
   - o caso com resultado **exato**: `exact(...)` na revisão, `check(...)` ou `same(...)` no es→en;
   - pelo menos um **negativo**: na revisão, vai na lista `goodEs`.
2. Rode e compare com a referência (salve antes e depois e faça `diff`):

```
python tests/runlua.py tests/test.lua     ../ChatTranslator-0.9.5 .            # 0 fallos
python tests/runlua.py tests/revision.lua ../ChatTranslator-0.9.5 . limpo      # referência: 0 mudanças em 8.169
python tests/runlua.py tests/revision.lua ../ChatTranslator-0.9.5 . corpus     # referência: 342 em 19.770 — revise cada linha nova
python tests/runlua.py tests/corpus.lua   ../ChatTranslator-0.9.5 .            # 54 frases nunca vistas: nenhuma pode piorar
python tests/runlua.py tests/stress.lua   ../ChatTranslator-0.9.5 . x 42       # e 7, 2026: ~92% bien, ~1% mal
```

Critério de aceite:
- o `limpo` continua com 0 mudanças;
- toda linha nova do `corpus` é melhora real;
- o estresse não piora.

Mostre ao usuário uma tabela antes → depois com saídas reais.

## 5. Depois

- Se a melhoria for genérica, pergunte se deve portar para o `Chat-Translator-Spelling-Correction-PT-BR`.
- Para publicar, use a skill `nova-versao`.
