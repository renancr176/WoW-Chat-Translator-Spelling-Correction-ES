-- Varreduras da revisão gramatical do idioma de destino (inglês -> espanhol), fora do jogo.
--   python tests/runlua.py tests/revision.lua <pasta do ChatTranslator> . limpo    -- frases corretas do pacote: o ideal é 0 mudanças
--   python tests/runlua.py tests/revision.lua <pasta do ChatTranslator> . corpus   -- inglês de todos os pacotes traduzido: lista o que a revisão mudou
-- Redirecione para um arquivo e compare (diff) antes/depois de mudar uma regra ou de trocar a versão do Chat-Translator.
-- Referência (Chat-Translator 0.9.5): limpo = 8.169 frases, 0 mudaram; corpus = 19.770 frases, 342 revisadas (161 só com ¿ ou ¡).
local ctRoot, projRoot, mode = arg[1], arg[2], arg[3] or "limpo"
local ADDON = "Chat-Translator-Spelling-Correction-ES"
local LANG, PACK = "es", "ChatTranslator_esES"

local function run(path, ...) local f = assert(loadfile(path)); return f(...) end
local ns = {}
for _, file in ipairs({ "Core/Namespace.lua", "Locales/Locale.lua", "Core/Utf8.lua", "Core/Script.lua", "Core/Engine.lua" }) do
  run(ctRoot .. "/ChatTranslator/" .. file, "ChatTranslator", ns)
end
ChatTranslator.Print = function() end
local function loadPack(pk)
  local fh = io.open(ctRoot .. "/" .. pk .. "/" .. pk .. ".toc")
  if not fh then return end
  for line in fh:read("*a"):gmatch("[^\r\n]+") do
    if not line:find("^#") and line:find("%.lua%s*$") then run(ctRoot .. "/" .. pk .. "/" .. line:gsub("\\", "/"):gsub("%s+$", ""), pk, {}) end
  end
  fh:close()
end

local mine = {}
local function loadAddon()
  local dir = projRoot .. "/" .. ADDON .. "/"
  for line in io.open(dir .. ADDON .. ".toc"):read("*a"):gmatch("[^\r\n]+") do
    if not line:find("^#") and line:find("%.lua%s*$") then run(dir .. line:gsub("\\", "/"):gsub("%s+$", ""), ADDON, mine) end
  end
end

if mode == "limpo" then
  -- texto escrito por gente no idioma do pacote (chaves de phrases, valores de enPhrases/enSlang), lido ANTES do
  -- complemento acrescentar as entradas dele
  loadPack(PACK)
  local D = ChatTranslator.Data.Get(LANG)
  local list, seen = {}, {}
  for _, t in ipairs({ "phrases", "enPhrases", "enSlang" }) do
    for k, v in pairs(D[t] or {}) do
      local s = (t == "phrases") and k or v
      if type(s) == "string" and not seen[s] then seen[s] = true; list[#list + 1] = s end
    end
  end
  table.sort(list)
  loadAddon()
  local R, changed = mine.Revision, 0
  for _, s in ipairs(list) do
    local o, used = R.Apply(s, D, ChatTranslator.Utf8)
    if o ~= s then changed = changed + 1; print(s .. "  ->  " .. o .. "  [" .. table.concat(used, ",") .. "]") end
  end
  print(string.format("%d frases, %d mudaram", #list, changed))
else
  -- o inglês de todos os pacotes (valores de phrases, chaves de enPhrases com espaço), traduzido para o idioma
  local english, seen = {}, {}
  local packs = {}
  for d in io.popen('ls "' .. ctRoot .. '"'):lines() do if d:find("^ChatTranslator_") then packs[#packs + 1] = d end end
  table.sort(packs)
  for _, pk in ipairs(packs) do loadPack(pk) end
  for _, lang in ipairs({ "pt", "es", "de", "fr", "ru", "it", "ko", "zh", "tw", "pl" }) do
    local ok, D = pcall(ChatTranslator.Data.Get, lang)
    if ok and type(D) == "table" then
      for _, v in pairs(D.phrases or {}) do if type(v) == "string" and v:find(" ") and not seen[v] then seen[v] = true; english[#english + 1] = v end end
      for k in pairs(D.enPhrases or {}) do if k:find(" ") and not seen[k] then seen[k] = true; english[#english + 1] = k end end
    end
  end
  table.sort(english)
  loadAddon()
  local T, changed = ChatTranslator.Engine.Translate, 0
  for _, s in ipairs(english) do
    local o, st = T(s, "en", LANG)
    if st.beforeRevision then
      changed = changed + 1
      print(s .. " | " .. st.beforeRevision .. " -> " .. o .. " [" .. table.concat(st.revision, ",") .. "]")
    end
  end
  print(string.format("%d frases em inglês, %d traduções revisadas", #english, changed))
end
