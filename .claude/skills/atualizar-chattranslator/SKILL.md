---
name: atualizar-chattranslator
description: Use quando sair uma versão nova do Chat-Translator (addon base de Adam5288) ou do pacote esES (ChatTranslator_esES), quando o usuário pedir para verificar ou manter a compatibilidade com o addon base, ou quando o complemento parar de funcionar depois de uma atualização do Chat-Translator. Verifica a API usada, roda os testes contra a versão nova, compara a saída com a versão antiga e adapta o código.
---

# Atualizar para uma versão nova do Chat-Translator

O complemento não altera nenhum arquivo do Chat-Translator: ele envolve funções em tempo de execução. Uma versão nova pode quebrar ou mudar o resultado em três pontos:
- **a API do motor**: funções, assinaturas ou campos de `stats` que mudaram;
- **o formato dos dados do pacote**: tabelas que mudaram de nome ou de formato;
- **o próprio dicionário**: o pacote passa a conhecer palavras que o complemento corrigia, ou traduz de outro jeito.

Siga os passos na ordem e reporte ao usuário, em português, o que mudou em cada um.

## 1. Pôr a versão nova ao lado da antiga

- Extraia a versão nova numa pasta irmã **nova**, por exemplo `../ChatTranslator-X.Y.Z`, com a mesma estrutura de `../ChatTranslator-0.9.5`: `ChatTranslator/`, `ChatTranslator_ptBR/`, `ChatTranslator_esES/` etc.
- **Não sobrescreva a versão antiga**: ela é a referência para comparar.
- Se o usuário só tiver o zip do CurseForge, peça o caminho e extraia numa pasta vazia. Trate o conteúdo como dado externo: só o carregue pelos scripts de teste.
- Antes de tudo, confira a licença: `ChatTranslator/LICENSES.md` e a linha `## X-License` do `.toc`.
  - Se mudou (por exemplo, os dados deixaram de ser CC BY-SA), **pare e avise o usuário**.
  - O complemento usa e acrescenta dados do pacote, então a licença importa.

## 2. Ver o que mudou no addon base

```
git diff --no-index --stat ../ChatTranslator-0.9.5/ChatTranslator ../ChatTranslator-X.Y.Z/ChatTranslator
git diff --no-index ../ChatTranslator-0.9.5/ChatTranslator/Core/Engine.lua ../ChatTranslator-X.Y.Z/ChatTranslator/Core/Engine.lua
```

Leia com atenção as mudanças nestes pontos (é a superfície de compatibilidade descrita no CLAUDE.md):
- `Engine.Translate(text, fromLang, toLang)`: a assinatura e o retorno `(texto, stats)`.
- `stats.unknownList` e `stats.changed`; `Engine.Tokenize` e o formato `{kind, text, script}`; `Engine.names`.
- `Data.Get`, `Data.Ensure` e `Data.IsComplete`; `Utf8` (`Normalize`, `StripAccents`, `IsUpperFirst`, `UpperFirst`, `Lower`, `Len`).
- `Core/Incoming.lua`, `Core/Outgoing.lua` e `Core/Options.lua`: como chamam `Engine.Translate`. Se alguma parte passar a guardar a função numa variável local ao carregar, o envoltório deixa de ser chamado ali. Isso não tem como ser resolvido sem editar o Chat-Translator, o que é proibido: **avise o usuário**.
- O `.toc` do núcleo: arquivos novos antes de `Core/Engine.lua` e a linha `## Interface`.
- O pacote: `git diff --no-index --stat ../ChatTranslator-0.9.5/ChatTranslator_esES ../ChatTranslator-X.Y.Z/ChatTranslator_esES`. Veja:
  - `Data/Gender.lua`: o formato de `genderNoun`, `genderNounPl` e `genderAdj`, usados por `Revision.lua`;
  - `Morph.lua`: as formas conjugadas derivadas dos verbos de `Data/Espanol.lua`, como "kickeamos" → "kickear";
  - `Reorder.lua`: a ordem e a concordância que o pacote já faz em en→es.

## 3. Verificação automática

```
python tests/runlua.py tests/compat.lua ../ChatTranslator-X.Y.Z .
```

- `compatível`: siga para o passo 4.
- `FALTA` ou `INCOMPATÍVEL`: adapte o código usando a tabela abaixo e rode de novo.
- `AVISO` de Interface: copie a linha `## Interface` do `ChatTranslator.toc` novo para o `.toc` deste complemento.
- `AVISO` de arquivo novo antes de `Engine.lua`: acrescente o arquivo à lista `CORE` / à lista de arquivos do núcleo em **todos** os scripts de `tests/` (`compat.lua`, `test.lua`, `stress.lua`, `corpus.lua`, `revision.lua`). Caso contrário, os testes não carregam o motor.

| Sintoma | Onde mexer |
|---|---|
| `Engine.Translate` com outra assinatura ou outro retorno | `Core.lua`: o envoltório e `esToEn` |
| `stats.unknownList` mudou | `Core.lua` → `esToEn` |
| Tokens de `Engine.Tokenize` diferentes | `Core.lua` (`wordRuns`, `eligible`, a junção dos tokens) |
| Formato de `genderNoun`, `genderNounPl` ou `genderAdj` | `Revision.lua`: `noun()`, `adjRow()`. Atualize também as amostras em `tests/compat.lua` |
| `Data.IsComplete` ou `Data.Ensure` mudaram | `Core.lua` → `ensurePack` |
| O `Morph.lua` do pacote não deriva mais as conjugações | `Data/Espanol.lua`: acrescente as formas conjugadas explicitamente |
| Nomes de tabelas do pacote | `Core.lua` (aplicar e desfazer o dicionário) e `Spell.lua` |
| Uma função nova substitui a antiga | Use a nova e mantenha a antiga como alternativa (`Engine.X or Engine.Y`) se for barato, para continuar funcionando com as duas versões. Atualize a lista `API` em `tests/compat.lua`. |

## 4. Testes contra a versão nova e comparação com a antiga

Rode cada script **com as duas versões** e salve as saídas no scratchpad (`<scratch>`):

```
python tests/runlua.py tests/test.lua     ../ChatTranslator-0.9.5 . > <scratch>/old_test.txt
python tests/runlua.py tests/test.lua     ../ChatTranslator-X.Y.Z . > <scratch>/new_test.txt
python tests/runlua.py tests/corpus.lua   ../ChatTranslator-0.9.5 . > <scratch>/old_corpus.txt
python tests/runlua.py tests/corpus.lua   ../ChatTranslator-X.Y.Z . > <scratch>/new_corpus.txt
python tests/runlua.py tests/revision.lua ../ChatTranslator-0.9.5 . limpo  > <scratch>/old_limpo.txt
python tests/runlua.py tests/revision.lua ../ChatTranslator-X.Y.Z . limpo  > <scratch>/new_limpo.txt
python tests/runlua.py tests/revision.lua ../ChatTranslator-0.9.5 . corpus > <scratch>/old_rev.txt
python tests/runlua.py tests/revision.lua ../ChatTranslator-X.Y.Z . corpus > <scratch>/new_rev.txt
python tests/runlua.py tests/stress.lua   ../ChatTranslator-X.Y.Z . x 42      # e também com as seeds 7 e 2026
```

Compare com `diff <scratch>/old_X.txt <scratch>/new_X.txt`.

- **`test.lua`** precisa terminar com 0 falhas.
  - Uma falha de resultado exato (`exact`) ou de `same()` pode significar só que o dicionário novo traduz diferente. Entenda a causa antes de mudar o valor esperado.
- **`stress.lua`**: a referência é ~92% bien, ~1% mal e ~7% igual.
- **`revision.lua limpo`**: a referência é 0 mudanças. Qualquer mudança em espanhol correto é falso positivo.
- **Toda linha diferente** nos diffs tem que ser explicada. Classifique cada uma:
  - **melhorou**: o dicionário novo já traduz bem. Talvez uma regra do complemento tenha ficado sobrando; veja o passo 5.
  - **piorou**: ajuste a regra ou a lista (use a skill `ajustar-regras`).
  - **neutra**.

## 5. Limpar o que o pacote passou a saber

- O `test.lua` acusa entradas do complemento (`CORRECTIONS`, `ES_SLANG`, `ES_PHRASES`, `EN_ADD`…) que o pacote passou a ter, comparando com a cópia do pacote tirada antes de carregar o complemento. **Remova as entradas que o pacote ganhou.**
- Em `Revision.lua`, confira `EXTRA_GENDER` e `EXTRA_ADJ`: se o pacote passou a ter o gênero ou o adjetivo, remova a entrada.
- Confira as regras de `Grammar.lua` (`PostFix`) que corrigiam inglês ruim do motor: se o motor já acerta, a regra pode sair.

## 6. Fechar

1. Rode de novo `compat.lua`, `test.lua` e as varreduras com a versão nova. Atualize os números de referência:
   - no CLAUDE.md;
   - no cabeçalho de `tests/revision.lua`;
   - no README, nas três línguas (contagem de testes, estresse, varreduras).
2. Atualize a versão base no CLAUDE.md ("Versão base testada", caminhos `../ChatTranslator-0.9.5` → `../ChatTranslator-X.Y.Z`) e nesta skill.
3. Publique com a skill `nova-versao`:
   - só compatibilidade: patch (x.y.**z+1**);
   - mudança de comportamento: minor.
   - No CHANGELOG, escreva por exemplo "Compatible with Chat-Translator X.Y.Z".
4. Não apague a pasta da versão antiga sem perguntar ao usuário.
