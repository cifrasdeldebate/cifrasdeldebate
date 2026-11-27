# helpers.R
# Shared objects and functions for the website: blocks, candidates,
# graphs per block, reading the verdict table and building the HTML.

library(readxl)

# Paths
root_dir   <- "/Users/usuario/Downloads/elecciones"
claims_xls <- "data/veredictos.xlsx"

# Verdict categories and their CSS classes
verdicts <- c("Verdad", "Verdad a medias", "Falso", "No verificable")
verdict_class <- c("Verdad" = "v-true",
                   "Verdad a medias" = "v-half",
                   "Falso" = "v-false",
                   "No verificable" = "v-nv")

# The five blocks
blocks <- data.frame(
  id   = c("inmigracion", "vivienda", "economia", "servicios", "fiscalidad"),
  name = c("Inmigración", "Vivienda", "Economía y empleo",
           "Servicios públicos y pensiones", "Fiscalidad y desigualdad")
)

# Candidates, in the order of the debate (left to right)
candidates <- data.frame(
  short = c("Abascal", "Sánchez", "Feijóo", "Colau"),
  name  = c("Santiago Abascal", "Pedro Sánchez", "Alberto Núñez Feijóo", "Ada Colau"),
  party = c("VOX", "PSOE", "PP", "Frente Amplio"),
  logo  = c("logos/vox.svg.webp", "logos/psoe.svg.webp", "logos/pp.svg.webp", "logos/fa.svg")
)

# Graphs shown in each block: "source folder/file name" (without extension).
# Only the clearest graphs; claims linked to other graphs are listed
# under "Otras afirmaciones" in their block.
block_graphs <- list(
  inmigracion = c("ine/emcr_immigration", "other/bde_immigration"),
  vivienda    = c("ine/ipv", "eurostat/hicp_items", "other/evictions",
                  "other/contracts_catalonia"),
  economia    = c("eurostat/gdp_growth", "eurostat/hicp", "eurostat/gdhi_real"),
  servicios   = c("other/dependency_waiting", "other/scholarships"),
  fiscalidad  = c("eurostat/tax_burden", "bde/eff_concentration", "other/cis_class")
)

# Short caption of each graph
graph_caption <- c(
  emcr_immigration     = "Inmigraciones procedentes del extranjero por año y continente de nacionalidad.",
  ecp                  = "Población residente por nacionalidad.",
  convicted_nat        = "Personas adultas condenadas, por nacionalidad.",
  epa_employed_foreign = "Ocupados extranjeros, dentro y fuera de la UE.",
  bde_immigration      = "Crecimiento del PIB per cápita y aportación de la población extranjera.",
  emcr_emigration      = "Emigraciones al extranjero por año.",
  ipv                  = "Índice de precios de vivienda.",
  hicp_items           = "Precios de alimentos, alquiler y electricidad desde junio de 2018.",
  evictions            = "Lanzamientos practicados por trimestre, por causa.",
  housing_spain        = "Viviendas libres iniciadas y terminadas en España.",
  housing_galicia      = "Viviendas libres iniciadas y terminadas en Galicia.",
  rent_catalonia       = "Renta media de los nuevos contratos de alquiler en Cataluña y Barcelona.",
  contracts_catalonia  = "Nuevos contratos de alquiler en Cataluña y Barcelona.",
  tourist_dwellings    = "Viviendas turísticas sobre el total de viviendas.",
  gdp_growth           = "Crecimiento del PIB: España frente a las grandes economías europeas.",
  employment_growth    = "Crecimiento del empleo: España frente a las grandes economías europeas.",
  epa_employed_sex     = "Ocupados por sexo.",
  epa_temporary        = "Tasa de temporalidad de los asalariados.",
  hicp                 = "Inflación armonizada: España frente a la zona euro.",
  cpi                  = "IPC general, variación anual.",
  gdhi_real            = "Renta disponible real per cápita de los hogares: España e Italia.",
  gender_pay_gap       = "Brecha salarial de género.",
  ees_earnings_sex     = "Ganancia media anual por sexo.",
  expenditure_pc_gdp   = "Gasto público por función, en % del PIB.",
  expenditure_meur     = "Gasto en sanidad y pensiones de vejez, en millones de euros.",
  dependency_waiting   = "Lista de espera de la dependencia.",
  scholarships         = "Becas y ayudas al estudio: curso 2024-2025 frente a 2018-2019.",
  revenue_meur         = "Ingresos públicos, nominales y reales.",
  tax_burden           = "Presión fiscal: España frente a la UE.",
  revenue_pc_gdp       = "Ingresos públicos en % del PIB.",
  eff_concentration    = "Concentración de la riqueza neta (EFF).",
  dwa_top_shares       = "Riqueza del 10 % y del 5 % más ricos (BCE).",
  cis_class            = "Clase social subjetiva, octubre de 2026."
)

# Read the verdict table and keep the five blocks
read_claims <- function(path = claims_xls) {
  d <- as.data.frame(read_excel(path, sheet = "afirmaciones"))
  d <- d[d$bloque %in% blocks$id, ]
  for (v in c("veredicto", "cifra_oficial", "grafico", "fuente", "notas")) {
    d[[v]][is.na(d[[v]])] <- ""
  }
  d
}

# Percentage as text, Spanish style
pct <- function(x) {
  if (is.na(x)) return("–")
  paste0(formatC(x, format = "f", digits = 0), " %")
}

# Stacked bar plus figures for one set of shares
bar_html <- function(shares, labels) {
  segs <- ""
  stats <- ""
  for (i in seq_along(labels)) {
    cls <- verdict_class[[labels[i]]]
    if (!is.na(shares[i]) && shares[i] > 0) {
      segs <- paste0(segs, '<span class="seg ', cls, '" style="width:',
                     round(shares[i], 1), '%"></span>')
    }
    stats <- paste0(stats, '<div class="stat"><span class="num ', cls, '">',
                    pct(shares[i]), '</span><span class="lab">', labels[i],
                    '</span></div>')
  }
  paste0('<div class="bar">', segs, '</div><div class="stats">', stats, '</div>')
}

# One candidate card for the main page
card_html <- function(d, k, q = NULL) {
  cand <- candidates[k, ]
  n_q <- if (is.null(q)) 0 else sum(q$candidato == cand$short)
  x <- d[d$candidato == cand$short, ]
  n_total <- nrow(x)

  counts <- sapply(verdicts, function(v) sum(x$veredicto == v))
  n_eval <- sum(counts)
  n_ver  <- sum(counts[1:3])

  share_all <- if (n_eval > 0) 100 * counts / n_eval else rep(NA, 4)
  share_ver <- if (n_ver > 0) 100 * counts[1:3] / n_ver else rep(NA, 3)

  # most frequent block among all the claims of the candidate
  tab <- table(factor(x$bloque, levels = blocks$id))
  top <- names(tab)[which.max(tab)]
  top_name <- blocks$name[blocks$id == top]
  top_txt <- paste0(tab[[top]], " de ", n_total, " (", pct(100 * tab[[top]] / n_total), ")")

  paste0(
    '<div class="cand">',
    '<img class="logo" src="', cand$logo, '" alt="', cand$party, '">',
    '<div class="party">', cand$party, '</div>',
    '<div class="name">', cand$name, '</div>',
    '<div class="mode-all">', bar_html(share_all, verdicts), '</div>',
    '<div class="mode-ver">', bar_html(share_ver, verdicts[1:3]), '</div>',
    '<div class="meta">', n_eval, ' de ', n_total, ' afirmaciones evaluadas</div>',
    '<div class="topic"><span>Tema más recurrente</span><b>', top_name,
    '</b><small>', top_txt, ' de sus afirmaciones</small></div>',
    '<a class="insults" href="descalificaciones.html#', tolower(iconv(cand$short, to = "ASCII//TRANSLIT")), '">',
    '<b>', n_q, '</b> descalificaciones</a>',
    '</div>'
  )
}

# One claim, as a small card
claim_html <- function(r) {
  cand <- candidates[candidates$short == r$candidato, ]
  party <- if (nrow(cand) == 1) cand$party else ""
  ver <- r$veredicto
  badge <- if (ver == "") {
    '<span class="vbadge v-pending">Pendiente</span>'
  } else {
    paste0('<span class="vbadge ', verdict_class[[ver]], '">', ver, '</span>')
  }
  official <- if (r$cifra_oficial == "") "Pendiente de comprobar" else r$cifra_oficial
  note <- if (r$notas == "") "" else paste0('<div class="note">', r$notas, '</div>')
  paste0(
    '<div class="claim">',
    '<div class="who"><b>', r$candidato, '</b> · ', party, ' · min. ', r$minuto_video, badge, '</div>',
    '<div class="said">«', r$cifra_dicha, '»</div>',
    '<div class="official"><span>Dato oficial:</span> ', official, '</div>',
    note,
    '</div>'
  )
}

# All the graphs and claims of one block
block_html <- function(d, b) {
  x <- d[d$bloque == b, ]
  used <- rep(FALSE, nrow(x))
  out <- ""

  for (g in block_graphs[[b]]) {
    name <- basename(g)
    file <- file.path("graficos", b, paste0(name, ".svg"))
    if (!file.exists(file)) next
    hits <- grepl(paste0("(^|/)", name, "($|;)"), gsub(" ", "", x$grafico))
    used <- used | hits
    claims <- ""
    for (i in which(hits)) claims <- paste0(claims, claim_html(x[i, ]))
    out <- paste0(out,
      '<div class="graph">',
      '<img src="', file, '" alt="', graph_caption[[name]], '">',
      '<p class="caption">', graph_caption[[name]], '</p>',
      claims,
      '</div>')
  }

  rest <- which(!used)
  if (length(rest) > 0) {
    claims <- ""
    for (i in rest) claims <- paste0(claims, claim_html(x[i, ]))
    out <- paste0(out, '<div class="graph nograph"><p class="caption">Otras afirmaciones del bloque</p>',
                  claims, '</div>')
  }
  out
}


# Read the disqualifications sheet
read_insults <- function(path = claims_xls) {
  q <- as.data.frame(read_excel(path, sheet = "descalificaciones"))
  q$confirmar[is.na(q$confirmar)] <- ""
  q
}

# Summary cards and list of disqualifications by candidate
insults_html <- function(q) {
  cards <- ""
  lists <- ""
  for (k in seq_len(nrow(candidates))) {
    cand <- candidates[k, ]
    x <- q[q$candidato == cand$short, ]
    anchor <- tolower(iconv(cand$short, to = "ASCII//TRANSLIT"))

    # main target: the person or pair who receives most of them
    tab <- sort(table(x$dirigida_a), decreasing = TRUE)
    target <- if (length(tab) > 0) paste0(names(tab)[1], " (", tab[[1]], ")") else "–"

    cards <- paste0(cards,
      '<div class="cand small">',
      '<img class="logo" src="', cand$logo, '" alt="', cand$party, '">',
      '<div class="name">', cand$name, '</div>',
      '<div class="big">', nrow(x), '</div>',
      '<div class="meta">descalificaciones</div>',
      '<div class="topic"><span>Dirigidas sobre todo a</span><b>', target, '</b></div>',
      '</div>')

    items <- ""
    for (i in seq_len(nrow(x))) {
      items <- paste0(items,
        '<div class="claim"><div class="who">min. ', x$minuto_video[i],
        ' · a ', x$dirigida_a[i], '</div>',
        '<div class="said">', x$frase[i], '</div></div>')
    }
    lists <- paste0(lists, '<h3 id="', anchor, '">', cand$name, ' (', cand$party, ')</h3>', items)
  }
  paste0('<div class="cards">', cards, '</div>', lists)
}
