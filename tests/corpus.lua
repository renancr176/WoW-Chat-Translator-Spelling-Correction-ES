-- Frases típicas del chat (que no se usaron para escribir las reglas): muestra las que el addon cambia, con la
-- traducción antes y después, para revisar que ninguna empeore.
-- Ejecutar: python tests/runlua.py tests/corpus.lua <carpeta de ChatTranslator-0.9.5> <carpeta de este proyecto>
local ctRoot, projRoot = arg[1], arg[2]
local ADDON = "Chat-Translator-Spelling-Correction-ES"
local function run(path, ...) local f = assert(loadfile(path)); return f(...) end
local function loadToc(dir, name, ns)
  for line in io.open(dir .. "/" .. name .. ".toc"):read("*a"):gmatch("[^\r\n]+") do
    if not line:find("^#") and line:find("%.lua%s*$") then run(dir .. "/" .. line:gsub("\\", "/"):gsub("%s+$", ""), name, ns) end
  end
end
local ns = {}
for _, file in ipairs({ "Core/Namespace.lua", "Locales/Locale.lua", "Core/Utf8.lua", "Core/Script.lua", "Core/Engine.lua" }) do
  run(ctRoot .. "/ChatTranslator/" .. file, "ChatTranslator", ns)
end
ChatTranslator.Print = print
loadToc(ctRoot .. "/ChatTranslator_esES", "ChatTranslator_esES", {})
local mine = {}
loadToc(projRoot .. "/" .. ADDON, ADDON, mine)
local T = ChatTranslator.Engine.Translate

local CORPUS = {
  "alguien q me ayude con esta mision?", "no puedo entrar a la banda", "el healer se desconecto", "vamos otra ves",
  "kien tiene la llave?", "me falta un tanque pa la mítica", "ya voy, espérenme", "no me sale el jefe final",
  "q nivel tienes?", "busco hermandad para hacer bandas", "alguien vende bolsas?", "cuanto cuesta el carry?",
  "nos vemos mañana gente", "gracias por el grupo", "no tengo oro", "tengo q irme a cenar", "aora vuelvo",
  "toy afk 5 min", "el mago abrió el portal", "no te quedes en el fuego", "kitea al add", "interrumpe al caster",
  "ese jefe es muy dificil", "le e dado al boton", "nesesito sanador urgente", "quien tankea?", "yo hilo",
  "ya casi lo tenemos", "una mas y me voy", "porfa no pulees sin el tanque", "lo siento, me equivoque",
  "deja de morir", "me mataron otra vez", "vamos a farmear oro", "necesito subir de nivel", "que server sos?",
  "buenas a todos!", "alguien para hacer misiones de mundo?", "tengo q hacer la semanal", "quiero mi montura",
  "e perdido mi arma", "osea, no entiendo", "haber si sale hoy", "boy para alla", "talvez mañana",
  "ke paso?", "x q no me invitas?", "q bueno el grupo", "nose como se hace", "invita al druida",
  "cura al pícaro porfa", "estoy jugando de tanque", "voy a kickear al pícaro", "el tanque no sabe pulear",
}
local n, d = 0, 0
for _, s in ipairs(CORPUS) do
  n = n + 1
  mine.DB().enabled = false
  local a = T(s, "es", "en")
  mine.DB().enabled = true
  local b, st = T(s, "es", "en")
  if a ~= b then
    d = d + 1
    local fixes = {}
    for _, f in ipairs(st.spell or {}) do fixes[#fixes + 1] = f[1] .. ">" .. f[2] end
    print(string.format("%-40s {%s}\n    antes:   %s\n    después: %s", s, table.concat(fixes, ", "), a, b))
  end
end
print(n .. " frases, " .. d .. " cambiaron")
