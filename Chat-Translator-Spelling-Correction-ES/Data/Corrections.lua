-- Chat-Translator-Spelling-Correction-ES - Data/Corrections.lua
-- Correcciones escritas a mano. Se aplican SIEMPRE (antes de traducir), así que solo entran grafías que no tienen
-- otra lectura en el chat del juego y que el paquete ChatTranslator_esES todavía no conoce (tests/test.lua avisa si
-- una clave de aquí pasa a existir en el paquete).
-- "q", "k", "ke", "qe" están en CONTEXT (abajo): el paquete ya las conoce, pero como "that" suelto; escritas como "que" el
-- paquete reconoce sus frases ("lo que quieras" -> "whatever you want", "es que no puedo" -> "the thing is I can't").
-- clave: como lo escribe el jugador (minúsculas) -> como debe leerse (español correcto, puede tener espacio).
local _, ns = ...

ns.CORRECTIONS = {
  -- abreviaturas de chat
  ["ps"] = "pues", ["pz"] = "pues",
  ["xa"] = "para",
  ["tons"] = "entonces", ["ntons"] = "entonces", ["entons"] = "entonces",
  ["kmo"] = "cómo",
  ["npi"] = "ni idea",
  ["tamo"] = "estamos",
  ["wena"] = "buena",
  ["verda"] = "verdad",
  -- palabras pegadas
  ["nose"] = "no sé",
  ["osea"] = "o sea",
  ["talvez"] = "tal vez",
  -- grafías que suenan igual
  ["aces"] = "haces", ["ase"] = "hace", ["aser"] = "hacer",
  ["asta"] = "hasta",
  ["aya"] = "haya",
  ["emos"] = "hemos",
  ["haci"] = "así",
}

-- Correcciones que dependen de la palabra de al lado.
--   ifNext / ifPrev: la palabra siguiente / anterior tiene que estar en la lista
--   ifNextPat:       la palabra siguiente tiene que encajar en el patrón (participio: "jugado", "muerto"...)
--   unlessPrev:      se corrige siempre, salvo después de una de estas palabras
local NOT_AFTER_POR = { ["x"] = true, ["por"] = true }   -- "x q" / "por q" es "por qué": el paquete ya lo lee
ns.CONTEXT = {
  -- "que" abreviado
  ["q"] = { to = "que", unlessPrev = NOT_AFTER_POR }, ["k"] = { to = "que", unlessPrev = NOT_AFTER_POR },
  ["ke"] = { to = "que", unlessPrev = NOT_AFTER_POR }, ["qe"] = { to = "que", unlessPrev = NOT_AFTER_POR },
  -- "haber si podemos" -> "a ver si podemos"
  ["haber"] = { to = "a ver", ifNext = { ["si"] = true } },
  -- "boy a la banda" -> "voy a la banda" ("boy" en inglés queda igual)
  ["boy"] = { to = "voy", ifNext = { ["a"] = true, ["al"] = true, ["para"] = true, ["pa"] = true, ["ya"] = true, ["con"] = true } },
  -- "ay que esperar" -> "hay que esperar" ("ay no" es una exclamación)
  ["ay"] = { to = "hay", ifNext = { ["que"] = true, ["q"] = true, ["k"] = true, ["alguien"] = true, ["algo"] = true,
                                    ["un"] = true, ["una"] = true, ["mucho"] = true, ["mucha"] = true, ["muchos"] = true,
                                    ["muchas"] = true, ["gente"] = true, ["tiempo"] = true } },
  -- "otra ves" -> "otra vez" ("ves" de "ver" queda igual)
  ["ves"] = { to = "vez", ifPrev = { ["otra"] = true, ["una"] = true, ["cada"] = true, ["tal"] = true,
                                     ["alguna"] = true, ["primera"] = true, ["última"] = true, ["ultima"] = true } },
  -- "e jugado" -> "he jugado", "ya a llegado" -> "ya ha llegado"
  ["e"] = { to = "he", ifNextPat = { "[aií]d[oa]s?$", "^muerto$", "^hecho$", "^dicho$", "^visto$", "^puesto$", "^vuelto$" } },
  ["a"] = { to = "ha", ifNextPat = { "[aií]d[oa]$", "^muerto$", "^hecho$", "^dicho$", "^visto$", "^puesto$", "^vuelto$" } },
}
