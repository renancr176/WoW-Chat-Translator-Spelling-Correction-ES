# Chat-Translator - Corrector ES

Complemento **não oficial** do addon de WoW **Chat-Translator** (de Adam5288), um tradutor de chat offline que usa dicionário.
Este complemento:
- corrige a ortografia do espanhol **antes** da tradução es→en;
- acrescenta verbos e jargão do jogo;
- revisa o espanhol que chega traduzido do inglês (en→es);
- explica as siglas do jogo para quem lê em espanhol.

- **Dono:** renancr176 (GitHub). Ele é brasileiro e joga só **WoW Forever** (Interface 16001). **Responda em português.** O código, os comentários e as mensagens ao jogador deste projeto ficam em espanhol.
- **Repositório:** https://github.com/renancr176/WoW-Chat-Translator-Spelling-Correction-ES (branch `main`).
- **Versão base testada:** Chat-Translator **0.9.5**. A cópia dela fica na pasta irmã `../ChatTranslator-0.9.5`.
- **Família.** Os três projetos ficam em pastas irmãs no Desktop e cada um tem o próprio CLAUDE.md:
  - `Chat-Translator-Spelling-Correction-PT-BR`, o projeto irmão de onde `Spell.lua` foi adaptado
  - `Chat-Translator-Spelling-Correction-ES` (este)
  - `Chat-Translator-Output-Grammar-Correction`, que corrige o inglês de saída e envolve por último. Por isso ele corrige o inglês final de es→en. Desde a versão 0.3.0 ele também corrige a ortografia do inglês recebido **antes** de en→es: a `Revision.lua` deste projeto recebe a tradução do texto já corrigido.

Uma melhoria genérica feita aqui (por exemplo, no `Spell.Correct`) normalmente vale também para o PT-BR, e vice-versa. Pergunte ao usuário se deve portar.

## Regras que não se quebram

1. **Nunca editar, copiar ou redistribuir código ou Media do Chat-Translator.**
   - O código e o Media dele são *All Rights Reserved*. Só as pastas `Data` dos pacotes são CC BY-SA 4.0 / MPL 2.0.
   - Tudo é feito **em tempo de execução**: o complemento envolve `ChatTranslator.Engine.Translate` e acrescenta/desfaz entradas no dicionário do pacote.
2. **O logo original não vai para o git.** O `/logo.png` da raiz é o logo do Chat-Translator que o usuário colocou ali, e está no `.gitignore`.
   - `Media/logo.*` é esse logo com uma faixa "ES" (vermelho e amarelo), gerado por `tools/make_logo.py`.
   - Esse uso do logo depende de permissão do autor.
3. **Um erro nunca pode quebrar o chat.** Tudo roda em `pcall`. Em caso de erro, o corretor se desliga na sessão e devolve o `Translate` original.
4. **Uma regra nunca pode estragar texto correto.** Toda regra nova ganha teste exato **e** teste negativo, e passa pelas varreduras. Na dúvida, a regra não age.
5. Sem linha `## Author` no `.toc`. Nunca coloque o e-mail do usuário em arquivos, commits ou serviços externos.
6. Commit e push só quando o usuário pedir. Mensagem de commit em inglês.

## Arquitetura

Ordem de carga no `.toc`: `Spell.lua`, `Grammar.lua`, `Revision.lua`, `Data\Corrections.lua`, `Data\Espanol.lua`, `Data\Siglas.lua`, `Core.lua`.

| Arquivo | Papel |
|---|---|
| `Core.lua` | Envolve `Engine.Translate` (a flag `Engine.SpellESInstalled` impede instalar duas vezes). |
| | **es→en** (`esToEn`): CORRECTIONS + CONTEXT em sequências de palavras, depois traduz, corrige as palavras desconhecidas (`stats.unknownList`) com `Spell`, traduz de novo e aplica `Grammar.PostFix`. |
| | **en→es**: traduz e aplica `Revision.Apply`. |
| | Aplica e desfaz entradas no dicionário do pacote (set/restore com a marca `NONE`). |
| | DB: `ChatTranslatorSpellESDB {enabled, siglas, revision}`. Comando `/ctes on\|off\|siglas\|revision\|prueba <es>\|en <en>`. |
| `Spell.lua` | Regras fonéticas do espanhol (k/qu, b/v, c/s/z, y/ll, g/j, h que falta, -ao → -ado, ñ…), palavra grudada e distância 1 no teclado espanhol. Quando há empate entre a fonética e a digitação, ganha a palavra de maior peso. |
| `Grammar.lua` | `PostFix` no inglês: "kill to the boss" → "kill the boss", "wait to him" → "wait for him", "playing of healer" → "playing as healer". |
| `Revision.lua` | Revisão do espanhol en→es. Usa as tabelas do pacote `genderNoun`, `genderNounPl` e `genderAdj`, mais `EXTRA_GENDER` e `EXTRA_ADJ` (adjetivos invariáveis que faltam no pacote, como fácil e fuerte). |
| | Regras, em ordem: repetida, negacion, verbo, enclitico, reflexivo, regimen, a-personal, numeral, determinante, sujeto, predicativo, interrogativa. No fim, os sinais ¿ ¡ (não mexe em texto com links "\|"). |
| | Listas de proteção: `AMBIGUOUS` (esta/estas/tu), `BEFORE_PRON` ("no la encuentro"), `NO_CLITIC`, `NOT_ADJ`, `SING_PRON`. |
| `Data/Corrections.lua` | `CORRECTIONS` e `CONTEXT` (q/k/ke/qe → "que", com `unlessPrev = {x, por}`, para que "x q" fique como está; "haber si" → "a ver si"; "boy a" → "voy a"…). |
| `Data/Espanol.lua` | Verbos do jogo es→en (kickear, pulear, hilear, ressear…). O `Morph.lua` do pacote deriva as formas conjugadas a partir do infinitivo. Também frases como "jugar de" e "cura al". |
| `Data/Siglas.lua` | `EN_ADD`, `EN_EXPLAIN` (cerca de 40 explicações, desliga com `/ctes siglas`) e `EN_PHRASES`. |

Fluxo no jogo:
- O Chat-Translator chama `Engine.Translate` pelo campo, na hora da chamada (por exemplo, `Incoming.lua` faz X→en e depois en→es para o jogador).
- A saída es→en também é pivô para outras línguas. O inglês nunca pode ser estragado.
- Detalhe do motor: uma frase do pacote consome palavras pela correspondência mais longa. Por exemplo, "estoy jugando" consome "jugando", e então "jugando de" não casa. Por isso algumas correções ficam no inglês (`Grammar.PostFix`).

## O que este complemento usa do Chat-Translator (superfície de compatibilidade)

`tests/compat.lua` confere tudo isto automaticamente:
- **Motor:**
  - `Engine.Translate(text, from, to) -> out, stats`, com `stats.unknownList` e `stats.changed`
  - `Engine.Tokenize(text, keepBrackets, keepAngles)`, que devolve `{kind, text, script}`
  - `Engine.names`
- **Dados:** `Data.Get`, `Data.Ensure`, `Data.IsComplete`
- **Utf8:** `Utf8.Normalize`, `StripAccents`, `IsUpperFirst`, `UpperFirst`, `Lower`, `Len`
- **Pacote `es`:**
  - `slang`, `lemmas`, `forms`, `folded`, `phrases`, `phraseMax`, `enSlang`, `enPhrases`, `enRu`
  - `genderNoun` (`"m|pl"` / `"f|pl"` / `"x|pl"`; cuidado: algumas entradas plurais aparecem como singular, como `bolsas = "m|bolsas"`), `genderNounPl`, `genderAdj` (`"msg|fsg|mpl|fpl"`)

## Testes

Use Python 3 + `pip install lupa` (LuaJIT, com a semântica do Lua 5.1) e rode tudo via `tests/runlua.py`. Não há Lua instalado.

```
python tests/runlua.py tests/compat.lua   ../ChatTranslator-0.9.5 .           # compatibilidade
python tests/runlua.py tests/test.lua     ../ChatTranslator-0.9.5 . [show]    # 84 ok, 0 fallos
python tests/runlua.py tests/stress.lua   ../ChatTranslator-0.9.5 . x <seed>  # ~92% bien, ~1% mal, ~7% igual (seeds 42, 7, 2026)
python tests/runlua.py tests/corpus.lua   ../ChatTranslator-0.9.5 .           # 54 frases nunca vistas: 25 mudam, nenhuma piora
python tests/runlua.py tests/revision.lua ../ChatTranslator-0.9.5 . limpo     # espanhol correto do pacote: 8.169 frases, 0 mudam
python tests/runlua.py tests/revision.lua ../ChatTranslator-0.9.5 . corpus    # en→es: 19.770 frases, 342 revisadas (161 só ¿ ¡)
python build.py                                                               # dist/Chat-Translator-Spelling-Correction-ES-<versão>.zip
```

Sobre o `test.lua`:
- Ele tira uma cópia do pacote **antes** de carregar o complemento. Assim acusa entradas do complemento que repetem o que o pacote já sabe.
- `same()` exige que a saída com e sem o complemento seja igual.

Para comparar antes/depois: salve as saídas em arquivos e use `diff`.

## Convenções

- Código, comentários e mensagens em espanhol.
- O README tem a seção principal em **English**, depois **Português** e **Español**.
- Cada versão do `CHANGELOG.md` tem uma seção **English** e uma **Español**.
- A versão fica no `## Version` do `.toc` (semver). A linha `## Interface` é a mesma do Chat-Translator. O `dist/` fica fora do git.

## Skills deste projeto

- `atualizar-chattranslator`: saiu uma versão nova do Chat-Translator ou do pacote esES; verificar e restaurar a compatibilidade.
- `nova-versao`: publicar uma versão (versão no `.toc`, CHANGELOG, README, testes, zip, commit/push, CurseForge).
- `ajustar-regras`: corrigir uma tradução ruim ou adicionar uma regra de ortografia, gramática ou revisão sem criar falsos positivos.
