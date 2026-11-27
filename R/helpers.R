# helpers.R
# Shared objects and functions for the website: blocks, candidates,
# graphs per block, reading the verdict table and building the HTML.
# Pages set `lang <- "en"` before sourcing this file for the English version.

library(readxl)

if (!exists("lang")) lang <- "es"

# Paths: English pages live one folder down (en/)
root_dir   <- "/Users/usuario/Downloads/elecciones"
root       <- if (file.exists("data/veredictos.xlsx")) "" else "../"
claims_xls <- paste0(root, "data/veredictos.xlsx")

# Texts in both languages
tx <- list(
  es = list(
    verdict = c("Verdad" = "Verdad", "Verdad a medias" = "Verdad a medias",
                "Falso" = "Falso", "No verificable" = "No verificable"),
    pending = "Pendiente", official = "Dato oficial:", to_check = "Pendiente de comprobar",
    of = " de ", evaluated = " afirmaciones evaluadas",
    topic = "Tema en el que dio más cifras", of_claims = " de sus afirmaciones",
    insults = " descalificaciones", folded = " afirmaciones sin dato oficial con el que contrastarlas",
    insults_word = "descalificaciones", target = "Dirigidas sobre todo a", to = " · a ",
    see_rest = "Ver las ", rest = " restantes"
  ),
  en = list(
    verdict = c("Verdad" = "True", "Verdad a medias" = "Half true",
                "Falso" = "False", "No verificable" = "Not verifiable"),
    pending = "Pending", official = "Official figure:", to_check = "Pending",
    of = " of ", evaluated = " claims assessed",
    topic = "Topic with the most figures", of_claims = " of their claims",
    insults = " personal attacks", folded = " claims with no official figure to check them against",
    insults_word = "personal attacks", target = "Mainly aimed at", to = " · at ",
    see_rest = "See the other ", rest = ""
  )
)
t_ <- function(key) tx[[lang]][[key]]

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
           "Servicios públicos y pensiones", "Fiscalidad y desigualdad"),
  name_en = c("Immigration", "Housing", "Economy and jobs",
              "Public services and pensions", "Taxes and inequality")
)
if (lang == "en") blocks$name <- blocks$name_en

# Candidates, in the order of the debate (left to right)
candidates <- data.frame(
  short = c("Abascal", "Sánchez", "Feijóo", "Colau"),
  name  = c("Santiago Abascal", "Pedro Sánchez", "Alberto Núñez Feijóo", "Ada Colau"),
  party = c("VOX", "PSOE", "PP", "Frente Amplio"),
  logo  = paste0(root, c("logos/vox.svg.webp", "logos/psoe.svg.webp", "logos/pp.svg.webp", "logos/fa.svg"))
)

# Graphs shown in each block, in order (files in graficos/<block>/<name>.svg,
# produced by web.do)
block_graphs <- list(
  inmigracion = c("immigration_total", "crime_colau", "bde_immigration", "emigration_spanish"),
  vivienda    = c("house_prices", "rent_prices", "evictions_day", "housing_completed"),
  economia    = c("gdp_2025", "employed", "inflation", "minimum_wage"),
  servicios   = c("welfare_spending", "health_pensions", "scholarships_web"),
  fiscalidad  = c("tax_burden_web", "wealth_top", "revenue_real")
)

# One sentence per block
block_intro <- list(
  es = c(
    inmigracion = "Cuántas personas llegan y se van, y qué peso tienen los extranjeros en la economía y en la delincuencia.",
    vivienda    = "El bloque con más cifras: precio de compra y de alquiler, desahucios y viviendas construidas.",
    economia    = "Crecimiento, empleo, inflación y salario mínimo.",
    servicios   = "Cuánto se gasta en sanidad, pensiones, educación y protección social.",
    fiscalidad  = "Presión fiscal, ingresos públicos y concentración de la riqueza."
  ),
  en = c(
    inmigracion = "How many people arrive and leave, and how foreigners weigh in the economy and in crime.",
    vivienda    = "The topic with the most figures: purchase prices, rents, evictions and homes built.",
    economia    = "Growth, employment, inflation and the minimum wage.",
    servicios   = "How much is spent on health, pensions, education and social protection.",
    fiscalidad  = "Tax burden, public revenue and wealth concentration."
  )
)

# Use the English column when the page is in English and the cell is filled
pick_lang <- function(d, v) {
  en <- paste0(v, "_en")
  if (lang == "en" && en %in% names(d)) {
    out <- as.character(d[[en]])
    miss <- is.na(out) | out == ""
    out[miss] <- as.character(d[[v]])[miss]
    out
  } else {
    as.character(d[[v]])
  }
}

# Read the verdict table and keep the five blocks
read_claims <- function(path = claims_xls) {
  d <- as.data.frame(read_excel(path, sheet = "afirmaciones"))
  d <- d[d$bloque %in% blocks$id, ]
  d$cifra_dicha   <- pick_lang(d, "cifra_dicha")
  d$cifra_oficial <- pick_lang(d, "cifra_oficial")
  d$notas         <- pick_lang(d, "notas")
  for (v in c("veredicto", "cifra_oficial", "grafico", "fuente", "notas")) {
    d[[v]] <- as.character(d[[v]])
    d[[v]][is.na(d[[v]])] <- ""
  }
  # Excel turns a typed "FALSE" into a logical value
  d$veredicto[toupper(d$veredicto) == "FALSE"] <- "Falso"
  d
}

# Percentage as text
pct <- function(x) {
  if (is.na(x)) return("–")
  if (lang == "en") return(paste0(formatC(x, format = "f", digits = 0), "%"))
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
                    pct(shares[i]), '</span><span class="lab">', t_("verdict")[[labels[i]]],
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
  top_txt <- paste0(tab[[top]], t_("of"), n_total, " (", pct(100 * tab[[top]] / n_total), ")")

  paste0(
    '<div class="cand">',
    '<img class="logo" src="', cand$logo, '" alt="', cand$party, '">',
    '<div class="party">', cand$party, '</div>',
    '<div class="name">', cand$name, '</div>',
    '<div class="mode-all">', bar_html(share_all, verdicts), '</div>',
    '<div class="mode-ver">', bar_html(share_ver, verdicts[1:3]), '</div>',
    '<div class="meta">', n_eval, t_("of"), n_total, t_("evaluated"), '</div>',
    '<div class="topic"><span>', t_("topic"), '</span><b>', top_name,
    '</b><small>', top_txt, t_("of_claims"), '</small></div>',
    '<a class="insults" href="descalificaciones.html#', tolower(iconv(cand$short, to = "ASCII//TRANSLIT")), '">',
    '<b>', n_q, '</b>', t_("insults"), '</a>',
    '</div>'
  )
}

# One claim, as a small card
claim_html <- function(r) {
  cand <- candidates[candidates$short == r$candidato, ]
  party <- if (nrow(cand) == 1) cand$party else ""
  ver <- r$veredicto
  badge <- if (ver == "") {
    paste0('<span class="vbadge v-pending">', t_("pending"), '</span>')
  } else {
    paste0('<span class="vbadge ', verdict_class[[ver]], '">', t_("verdict")[[ver]], '</span>')
  }
  official <- if (r$cifra_oficial == "") t_("to_check") else r$cifra_oficial
  note <- if (r$notas == "") "" else paste0('<div class="note">', r$notas, '</div>')
  quote <- if (lang == "en") c("“", "”") else c("«", "»")
  paste0(
    '<div class="claim">',
    '<div class="who"><b>', r$candidato, '</b> · ', party, ' · min. ', r$minuto_video, badge, '</div>',
    '<div class="said">', quote[1], r$cifra_dicha, quote[2], '</div>',
    '<div class="official"><span>', t_("official"), '</span> ', official, '</div>',
    note,
    '</div>'
  )
}

# All the graphs and claims of one block
block_html <- function(d, b) {
  x <- d[d$bloque == b, ]
  shown <- x$veredicto %in% verdicts[1:3]
  used <- rep(FALSE, nrow(x))
  out <- paste0('<p class="intro">', block_intro[[lang]][[b]], '</p>')

  for (name in block_graphs[[b]]) {
    file <- paste0(root, file.path("graficos", b, paste0(name, ".svg")))
    if (!file.exists(file)) next
    hits <- shown & grepl(paste0("(^|/)", name, "($|;)"), gsub(" ", "", x$grafico))
    used <- used | hits
    claims <- ""
    for (i in which(hits)) claims <- paste0(claims, claim_html(x[i, ]))
    out <- paste0(out, '<div class="graph"><img src="', file, '" alt="">', claims, '</div>')
  }

  # evaluated claims without a graph
  rest <- which(shown & !used)
  if (length(rest) > 0) {
    claims <- ""
    for (i in rest) claims <- paste0(claims, claim_html(x[i, ]))
    out <- paste0(out, '<div class="graph nograph">', claims, '</div>')
  }

  # not verifiable or still pending, folded
  other <- which(!shown)
  if (length(other) > 0) {
    claims <- ""
    for (i in other) claims <- paste0(claims, claim_html(x[i, ]))
    out <- paste0(out, '<details class="fold"><summary>', length(other),
                  t_("folded"), '</summary>', claims, '</details>')
  }
  out
}

# Read the disqualifications sheet
read_insults <- function(path = claims_xls) {
  q <- as.data.frame(read_excel(path, sheet = "descalificaciones"))
  q$confirmar[is.na(q$confirmar)] <- ""
  q$frase <- pick_lang(q, "frase")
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
      '<div class="meta">', t_("insults_word"), '</div>',
      '<div class="topic"><span>', t_("target"), '</span><b>', target, '</b></div>',
      '</div>')

    # highlighted ones if the sheet marks them, otherwise the first three
    if ("destacada" %in% names(x)) {
      pick <- x$destacada %in% 1
    } else {
      pick <- seq_len(nrow(x)) <= 3
    }
    top <- x[pick, ]
    rest <- x[!pick, ]
    items <- ""
    for (i in seq_len(nrow(top))) {
      items <- paste0(items,
        '<div class="claim"><div class="who">min. ', top$minuto_video[i],
        t_("to"), top$dirigida_a[i], '</div>',
        '<div class="said">', top$frase[i], '</div></div>')
    }
    more <- ""
    for (i in seq_len(nrow(rest))) {
      more <- paste0(more,
        '<div class="claim"><div class="who">min. ', rest$minuto_video[i],
        t_("to"), rest$dirigida_a[i], '</div>',
        '<div class="said">', rest$frase[i], '</div></div>')
    }
    if (more != "") {
      items <- paste0(items, '<details class="fold"><summary>', t_("see_rest"), nrow(rest),
                      t_("rest"), '</summary>', more, '</details>')
    }
    lists <- paste0(lists, '<h3 id="', anchor, '">', cand$name, ' (', cand$party, ')</h3>', items)
  }
  paste0('<div class="cards">', cards, '</div>', lists)
}
