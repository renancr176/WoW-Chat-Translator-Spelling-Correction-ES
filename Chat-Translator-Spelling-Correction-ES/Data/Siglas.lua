-- Chat-Translator-Spelling-Correction-ES - Data/Siglas.lua
-- Siglas y jerga de WoW en el sentido inglés -> español (lo que lee el jugador hispanohablante).
-- EN_ADD:     palabras que el paquete ChatTranslator_esES no conoce o traduce mal en el contexto del juego.
--             Siempre se aplican.
-- EN_EXPLAIN: siglas que el paquete deja como están. Con la opción "explicar siglas" activada (por defecto),
--             aparecen con la explicación entre paréntesis: "HC" -> "HC (heroico)". /ctes siglas la desactiva.
-- EN_PHRASES: frases (palabras en inglés separadas por un espacio, minúsculas).
-- Claves siempre en minúsculas.
local _, ns = ...

ns.EN_ADD = {
  ["bres"]       = "resurrección en combate",
  ["bresses"]    = "resurrecciones en combate",
  ["mythicplus"] = "mítica+",
  ["keystone"]   = "piedra angular",
  ["keystones"]  = "piedras angulares",
  ["vault"]      = "Gran Cámara",                    -- el cofre semanal (el paquete decía "abovedar")
  ["prog"]       = "progreso",
  ["progging"]   = "progresando",
  ["aug"]        = "Aumento",
  ["dev"]        = "Devastación",
  ["n00b"]       = "noob",
  ["lagg"]       = "lag",
  ["lagging"]    = "con lag",
  ["wqs"]        = "misiones de mundo",
  ["teh"]        = "el",                             -- error de tecleo clásico de "the"
}

ns.EN_EXPLAIN = {
  ["hc"]    = "HC (heroico)",
  ["gs"]    = "GS (nivel de equipo)",
  ["cr"]    = "CR (resurrección en combate)",
  ["sr"]    = "SR (botín reservado)",
  ["hr"]    = "HR (objeto reservado)",
  ["dot"]   = "DoT (daño periódico)",
  ["dots"]  = "DoTs (daños periódicos)",
  ["hot"]   = "HoT (sanación periódica)",
  ["hots"]  = "HoTs (sanaciones periódicas)",
  ["bis"]   = "BiS (mejor objeto)",
  ["lfr"]   = "LFR (buscador de bandas)",
  ["bg"]    = "BG (campo de batalla)",
  ["bgs"]   = "BGs (campos de batalla)",
  ["rbg"]   = "RBG (campo de batalla puntuado)",
  ["rdf"]   = "RDF (buscador de mazmorras)",
  ["wq"]    = "WQ (misión de mundo)",
  ["aoe"]   = "AoE (daño en área)",
  ["cc"]    = "CC (control de masas)",
  ["bl"]    = "BL (Ansia de sangre/Heroísmo)",
  ["lust"]  = "BL (Ansia de sangre/Heroísmo)",
  ["kos"]   = "KOS (matar al verlo)",
  ["rp"]    = "RP (rol)",
  ["rio"]   = "RIO (puntuación de Raider.IO)",
  ["io"]    = "IO (puntuación de Raider.IO)",
  ["m0"]    = "M0 (mítica nivel 0)",
  ["tw"]    = "TW (Paseo en el tiempo)",
  ["ksm"]   = "KSM (logro Maestro de piedras angulares)",
  ["ksh"]   = "KSH (logro Héroe de piedras angulares)",
  ["pug"]   = "pug (grupo aleatorio)",
  ["ot"]    = "OT (tanque secundario)",
  ["ms"]    = "MS (especialización principal)",
  ["os"]    = "OS (especialización secundaria)",
  ["proc"]  = "proc (efecto activado)",
  ["kite"]  = "kitear (atacar alejándose)",
  ["trash"] = "trash (bichos normales)",
  ["wipe"]  = "wipe (murió todo el grupo)",
  ["carry"] = "carry (llevar a otro jugador)",
  ["boost"] = "boost (subir a otro jugador)",
  ["gank"]  = "gank (matar a un jugador más débil)",
  ["mats"]  = "mats (materiales)",
  ["alt"]   = "alt (personaje secundario)",
}

ns.EN_PHRASES = {
  ["kick the caster"]        = "interrumpe al lanzador",
  ["kick the cast"]          = "interrumpe el hechizo",
  ["kick that"]              = "interrumpe eso",
  ["need kick"]              = "hace falta interrumpir",
  ["stand in fire"]          = "quedarse en el fuego",
  ["stand in the fire"]      = "quedarse en el fuego",
  ["dont stand in fire"]     = "no te quedes en el fuego",
  ["dont stand in the fire"] = "no te quedes en el fuego",
  ["dot him"]                = "ponle DoTs",
  ["dot it"]                 = "ponle DoTs",
}
