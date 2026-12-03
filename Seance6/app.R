#1 - Importation et nettoyage des données

library(shiny)
library(bslib)
library(ggplot2)
library(scales)

options(scipen = 999)
brut <- read.csv2("data/nat2022.csv", fileEncoding = "UTF-8", na.strings = character(),
                  colClasses = c("character", "character", "character", "integer"))
stopifnot(identical(names(brut), c("sexe", "preusuel", "annais", "nombre")),
          !anyNA(brut), all(brut$sexe %in% c("1", "2")), all(brut$nombre >= 0),
          !anyDuplicated(brut[c("sexe", "preusuel", "annais")]))
donnees <- brut[grepl("^[0-9]{4}$", brut$annais), ]
donnees$annee <- as.integer(donnees$annais)
stopifnot(all(donnees$annee >= 1900 & donnees$annee <= 2022))

#2 - Préparation des séries et des totaux annuels

totaux <- aggregate(nombre ~ sexe + annee, donnees, sum)
cle <- paste(donnees$sexe, donnees$annee)
donnees$total <- totaux$nombre[match(cle, paste(totaux$sexe, totaux$annee))]
donnees$part <- 100 * donnees$nombre / donnees$total
donnees <- donnees[!grepl("^_PRENOMS_RARES", donnees$preusuel),
                    c("sexe", "preusuel", "annee", "nombre", "part")]
parSexe <- split(donnees, donnees$sexe)
noms <- lapply(parSexe, function(x) sort(unique(x$preusuel)))
defauts <- list("1" = c("JEAN", "MICHEL", "GABRIEL"),
                "2" = c("MARIE", "JULIE", "EMMA"))
rm(brut, donnees, cle)

#3 - Calculs et formats d'affichage

prenom <- function(x) tools::toTitleCase(tolower(x))
nombre <- function(x) format(x, big.mark = " ", scientific = FALSE, trim = TRUE)
decimal <- function(x, chiffres = 2) formatC(x, format = "f", digits = chiffres, decimal.mark = ",")
unite <- function(mesure) if (mesure == "part") "Part des naissances (%)" else "Nombre d'enfants"
valeur <- function(x, mesure) if (mesure == "part") paste0(decimal(x), " %") else nombre(x)

serie <- function(sexe, periode, selection) {
  grille <- expand.grid(annee = seq.int(periode[1], periode[2]), preusuel = selection,
                        stringsAsFactors = FALSE)
  d <- parSexe[[sexe]]
  d <- d[d$preusuel %in% selection & d$annee >= periode[1] & d$annee <= periode[2], ]
  d <- merge(grille, d, by = c("annee", "preusuel"), all.x = TRUE, sort = FALSE)
  d <- d[order(match(d$preusuel, selection), d$annee), ]
  d$libelle <- factor(prenom(d$preusuel), levels = prenom(selection))
  d
}

classement <- function(sexe, annee, mesure) {
  d <- parSexe[[sexe]]
  d <- d[d$annee == annee, ]
  head(d[order(-d[[mesure]], d$preusuel), ], 10)
}

ecarts <- function(sexe, periode, selection, mesure) {
  d <- serie(sexe, periode, selection)
  debut <- d[d$annee == periode[1], c("preusuel", mesure)]
  fin <- d[d$annee == periode[2], c("preusuel", mesure)]
  names(debut)[2] <- "debut"
  names(fin)[2] <- "fin"
  d <- merge(debut, fin, by = "preusuel", all = TRUE)
  d$ecart <- d$fin - d$debut
  d
}

generations <- function(sexe, periode) {
  d <- parSexe[[sexe]]
  d <- d[d$annee >= periode[1] & d$annee <= periode[2], ]
  d$decennie <- 10L * (d$annee %/% 10L)
  sommes <- aggregate(nombre ~ preusuel + decennie, d, sum)
  ordre <- sommes[order(sommes$decennie, -sommes$nombre, sommes$preusuel), ]
  premiers <- ordre[!duplicated(ordre$decennie), ]
  selection <- unique(premiers$preusuel)
  t <- totaux[totaux$sexe == sexe & totaux$annee >= periode[1] & totaux$annee <= periode[2], ]
  t$decennie <- 10L * (t$annee %/% 10L)
  t <- aggregate(nombre ~ decennie, t, sum)
  g <- expand.grid(preusuel = selection, decennie = t$decennie, stringsAsFactors = FALSE)
  g <- merge(g, sommes[sommes$preusuel %in% selection, ],
              by = c("preusuel", "decennie"), all.x = TRUE)
  g$part <- 100 * g$nombre / t$nombre[match(g$decennie, t$decennie)]
  g$libelle <- factor(prenom(g$preusuel), levels = rev(prenom(selection)))
  g$periode <- factor(g$decennie, levels = sort(unique(g$decennie)))
  bornes <- data.frame(decennie = t$decennie,
                        debut = pmax(t$decennie, periode[1]),
                        fin = pmin(t$decennie + 9L, periode[2]))
  list(donnees = g, premiers = premiers, bornes = bornes)
}

#4 - Présentation des graphiques

bleu <- "#246B8E"
orange <- "#B76543"
themeGraphique <- theme_minimal(base_size = 12) +
  theme(plot.background = element_rect(fill = "white", colour = NA),
        panel.grid.minor = element_blank(),
        panel.grid.major = element_line(colour = "#E7EDF2", linewidth = 0.4),
        axis.text = element_text(colour = "#435566"),
        axis.title = element_text(size = 11, colour = "#435566"),
        strip.text = element_text(face = "bold", size = 12, colour = "#173D56", hjust = 0),
        strip.background = element_rect(fill = "#F1F6FA", colour = NA),
        panel.spacing = grid::unit(1.3, "lines"),
        plot.margin = margin(12, 18, 12, 10), legend.position = "none")

tracerEvolution <- function(d, periode, mesure, colonnes = 2) {
  ggplot(d, aes(annee, .data[[mesure]])) +
    geom_line(colour = bleu, linewidth = 0.8, na.rm = TRUE) +
    geom_point(colour = bleu, size = 0.65, alpha = 0.6, na.rm = TRUE) +
    facet_wrap(vars(libelle), ncol = colonnes) +
    scale_x_continuous(limits = periode, breaks = breaks_pretty(n = 4),
                       labels = label_number(accuracy = 1, big.mark = "")) +
    scale_y_continuous(limits = c(0, NA), expand = expansion(mult = c(0, 0.1)),
                       labels = label_number(accuracy = if (mesure == "part") 0.1 else 1,
                                             decimal.mark = ",", big.mark = " ")) +
    labs(x = "Année de naissance", y = unite(mesure)) + themeGraphique
}

tracerClassement <- function(d, mesure) {
  d$libelle <- factor(prenom(d$preusuel), levels = rev(prenom(d$preusuel)))
  d$etiquette <- valeur(d[[mesure]], mesure)
  ggplot(d, aes(.data[[mesure]], libelle)) +
    geom_col(fill = bleu, width = 0.62) +
    geom_text(aes(label = etiquette), hjust = -0.12, size = 3.5, colour = "#173D56") +
    scale_x_continuous(limits = c(0, max(d[[mesure]]) * 1.28),
                       expand = expansion(mult = c(0, 0)),
                       labels = label_number(accuracy = if (mesure == "part") 0.1 else 1,
                                             decimal.mark = ",", big.mark = " ")) +
    labs(x = unite(mesure), y = NULL) + themeGraphique +
    theme(panel.grid.major.y = element_blank())
}

tracerEcarts <- function(d, mesure) {
  d <- d[!is.na(d$ecart), ]
  d$libelle <- factor(prenom(d$preusuel), levels = prenom(d$preusuel[order(d$ecart)]))
  d$signe <- ifelse(d$ecart >= 0, "Hausse", "Baisse")
  d$etiquette <- paste0(ifelse(d$ecart > 0, "+", ""),
                         if (mesure == "part") decimal(d$ecart) else nombre(d$ecart))
  limite <- max(abs(d$ecart))
  if (limite == 0) limite <- if (mesure == "part") 0.1 else 1
  ggplot(d, aes(ecart, libelle, fill = signe)) +
    geom_col(width = 0.5) +
    geom_vline(xintercept = 0, colour = "#263B4C", linewidth = 0.7) +
    geom_text(aes(label = etiquette, hjust = ifelse(ecart >= 0, -0.12, 1.12)),
               size = 3.7, colour = "#173D56") +
    scale_fill_manual(values = c("Hausse" = bleu, "Baisse" = orange)) +
    scale_x_continuous(limits = c(-1, 1) * limite * 1.4,
                       labels = label_number(accuracy = if (mesure == "part") 0.1 else 1,
                                             decimal.mark = ",", big.mark = " ")) +
    labs(x = if (mesure == "part") "Écart en points de pourcentage" else "Écart du nombre d'enfants",
         y = NULL) + themeGraphique + theme(panel.grid.major.y = element_blank())
}

tracerGenerations <- function(g) {
  d <- g$donnees
  limite <- ceiling(max(d$part, na.rm = TRUE))
  d$etiquette <- ifelse(is.na(d$part), "—",
                         ifelse(d$part < 0.1, "< 0,1", decimal(d$part, 1)))
  d$texte <- ifelse(is.na(d$part) | d$part > limite * 0.55, "#172B3A", "white")
  etiquettes <- setNames(paste0(g$bornes$debut, "\n– ", g$bornes$fin), g$bornes$decennie)
  ggplot(d, aes(periode, libelle, fill = part)) +
    geom_tile(colour = "white", linewidth = 0.7) +
    geom_text(aes(label = etiquette, colour = texte), size = 3.2) +
    scale_colour_identity() +
    scale_x_discrete(labels = etiquettes, expand = expansion(add = 0)) +
    scale_y_discrete(expand = expansion(add = 0)) +
    scale_fill_viridis_c(option = "D", limits = c(0, limite), na.value = "#E7EBEF",
                         name = "Part des naissances (%)", labels = label_number(decimal.mark = ","),
                         guide = guide_colourbar(title.position = "top",
                                                   barwidth = grid::unit(7, "cm"))) +
    labs(x = "Périodes de naissance", y = NULL) + themeGraphique +
    theme(panel.grid = element_blank(), legend.position = "bottom",
            axis.text.x = element_text(size = 10, lineheight = 1.15))
}

#5 - Interface du tableau de bord

ui <- page_sidebar(
  title = NULL, window_title = "Les prénoms au fil des générations", lang = "fr",
  fillable = FALSE,
  theme = bs_theme(version = 5, bg = "#F4F7FA", fg = "#203645", primary = "#246B8E",
                   base_font = "system-ui", border_radius = "0.7rem"),
  sidebar = sidebar(
    title = "Vos choix", width = 290, open = "desktop",
    radioButtons("sexe", "Naissances", choices = c("Filles" = "2", "Garçons" = "1"),
                  selected = "2", inline = TRUE),
    sliderInput("periode", "Période", min = 1900, max = 2022, value = c(1946, 2022),
                 step = 1, sep = "", ticks = FALSE),
    conditionalPanel("input.vue === 'comparer'",
      selectizeInput("prenoms", "Prénoms à comparer (4 maximum)",
                    choices = setNames(defauts[["2"]], prenom(defauts[["2"]])),
                    selected = defauts[["2"]], multiple = TRUE,
                    options = list(maxItems = 4, placeholder = "Chercher un prénom", create = FALSE)),
      radioButtons("mesure", "Afficher les résultats", choices = c("En pourcentage (%)" = "part",
                                                                     "En nombre d'enfants" = "nombre"), selected = "part")
    ),
    downloadButton("export", "Télécharger les données", class = "w-100"),
    tags$p(class = "sidebar-note", textOutput("notePourcentage", inline = TRUE)),
    uiOutput("avertissement")
  ),
  tags$head(tags$style(HTML("
    .bslib-sidebar-layout>.sidebar { background:#fff; }
    .bslib-sidebar-layout>.main { padding:28px; gap:20px; width:100%; max-width:1440px; margin-inline:auto; }
    .hero { border-radius:14px; padding:28px 32px; color:white;
      background:linear-gradient(115deg,#14364C,#24617C); }
    .eyebrow { font-size:11px; font-weight:700; letter-spacing:1.6px; color:#B8D7E8; margin-bottom:8px; }
    .hero h1 { font-size:clamp(24px,2.7vw,35px); font-weight:700; letter-spacing:-.7px; margin:0 0 10px; }
    .hero p { color:#D8E7F0; max-width:790px; margin:0; font-size:15px; }
    .insight { padding:18px 22px; background:#fff; border:1px solid #DDE7EE;
      border-left:4px solid #246B8E; border-radius:10px; margin:0; line-height:1.6; }
    .card { background:white; border:1px solid #DDE7EE; box-shadow:0 3px 14px #173D5607; }
    .card-header { background:white; padding:19px 22px 10px; border-bottom:0; }
    .card-header h2 { font-size:18px; font-weight:700; color:#193E56; margin:0 0 5px; }
    .card-header p { color:#617382; font-size:13px; margin:0; }
    .card-body { background:white; padding:4px 14px 14px; }
    .plot-note { color:#617382; font-size:12px; line-height:1.5; padding:0 10px; margin:0; }
    .sidebar-note { color:#617382; font-size:12px; line-height:1.55; margin:6px 0 0; }
    .data-note { font-size:13px; color:#617382; line-height:1.6; padding:0 4px; }
    .data-note summary { color:#284C65; font-weight:600; cursor:pointer; }
    .data-note p { margin:8px 0 0; }
    .warning-note { padding:10px; background:#FFF5DF; color:#785323; border-radius:8px; font-size:12px; }
    .selectize-input { line-height:1.5; }
    .tab-pane>.bslib-card { margin-bottom:20px; }
    @media(max-width:767px) {
      .bslib-sidebar-layout>.main { padding:14px; gap:14px; }
      .hero { padding:23px 20px; }
      .card-header { padding:16px 14px 8px; }
    }
  "))),
  div(class = "hero", div(class = "eyebrow", "INSEE · FRANCE · 1900–2022"),
      tags$h1("Les prénoms au fil des générations"),
      tags$p("Comparez des prénoms et retrouvez ceux qui étaient les plus donnés à chaque époque.")),
  uiOutput("resume"),
  navset_card_tab(
    id = "vue", selected = "comparer",
    nav_panel("Comparer des prénoms", value = "comparer",
      card(
        card_header(tags$h2("Comment évoluent ces prénoms ?"), uiOutput("contexteCourbes")),
        uiOutput("zoneCourbes"),
        tags$p(class = "plot-note", textOutput("noteCourbes", inline = TRUE))
      ),
      layout_columns(
        col_widths = c(6, 6),
        card(card_header(uiOutput("titreClassement")), plotOutput("classement", height = "390px")),
        card(card_header(uiOutput("titreEcarts"), uiOutput("contexteEcarts")),
              plotOutput("ecarts", height = "330px"),
              tags$p(class = "plot-note", textOutput("noteEcarts", inline = TRUE)))
      )
    ),
    nav_panel("Générations", value = "generations",
      card(card_header(tags$h2("Quels prénoms marquent chaque génération ?"),
                        uiOutput("contexteGenerations")),
            uiOutput("zoneGenerations"),
            tags$p(class = "plot-note", "Une case grise signifie qu'il manque les données.
                   Les chiffres dans les cases sont des pourcentages.")),
      uiOutput("bilanGenerations")
    )
  ),
  tags$details(class = "data-note", tags$summary("D’où viennent les données ?"),
    tags$p("Les chiffres viennent de l’", tags$a("INSEE, fichier des prénoms 1900–2022",
                                href = "https://www.insee.fr/fr/statistiques/7633685", target = "_blank"),
           ". Ils comptent les prénoms donnés à la naissance, pas les personnes qui les portent aujourd’hui."),
    tags$p("Les pourcentages sont calculés séparément pour les filles et les garçons,
           à partir des naissances présentes dans le fichier. Les prénoms rares regroupés comptent
           dans le total, mais pas dans les classements. Les naissances sans année précise sont laissées de côté."),
    tags$p("Certains petits nombres ne sont pas publiés. Une année sans chiffre ne veut donc pas
           forcément dire zéro naissance. Avant 1946, il manque des naissances dans le fichier.
           Mayotte est prise en compte depuis 2013."))
)

#6 - Filtres et affichages réactifs

server <- function(input, output, session) {
  observeEvent(input$sexe, {
    choix <- noms[[input$sexe]]
    updateSelectizeInput(session, "prenoms", choices = setNames(choix, prenom(choix)),
                         selected = defauts[[input$sexe]], server = TRUE)
  })

  selection <- reactive({
    req(input$sexe, input$periode, input$mesure)
    validate(need(length(input$prenoms) > 0, "Choisissez au moins un prénom."),
             need(length(input$prenoms) <= 4, "Comparez au maximum quatre prénoms."))
    input$prenoms
  })

  courbes <- reactive(serie(input$sexe, input$periode, selection()))
  top <- reactive(classement(input$sexe, input$periode[2], input$mesure))
  variations <- reactive(ecarts(input$sexe, input$periode, selection(), input$mesure))
  parGeneration <- reactive(generations(input$sexe, input$periode))

  output$resume <- renderUI({
    d <- top()[1, ]
    tags$p(class = "insight", HTML(paste0("En <strong>", input$periode[2], "</strong>, <strong>",
      htmltools::htmlEscape(prenom(d$preusuel)), "</strong> est le prénom le plus donné aux ",
      if (input$sexe == "2") "filles" else "garçons", " : <strong>",
      nombre(d$nombre), " enfants</strong>, soit <strong>", decimal(d$part),
      " %</strong> des naissances de ", if (input$sexe == "2") "filles" else "garçons", " dans le fichier.")))
  })

  output$notePourcentage <- renderText(paste0("Un prénom à 1 % a été donné à ",
    if (input$sexe == "2") "une fille" else "un garçon", " sur 100 cette année-là."))

  output$avertissement <- renderUI({
    if (input$periode[1] < 1946) {
      div(class = "warning-note", "Avant 1946, il manque des naissances dans le fichier.")
    }
  })

  output$contexteCourbes <- renderUI(tags$p(
    if (input$sexe == "2") "Filles" else "Garçons", " · ",
    input$periode[1], "–", input$periode[2]))

  colonnes <- reactive({
    largeur <- session$clientData$output_evolution_width
    if (is.null(largeur)) largeur <- 900
    if (largeur < 600) 1L else min(2L, max(1L, length(input$prenoms)))
  })

  output$zoneCourbes <- renderUI({
    largeur <- session$clientData$output_evolution_width
    if (is.null(largeur)) largeur <- 900
    lignes <- ceiling(max(1, length(input$prenoms)) / colonnes())
    hauteur <- max(270, round(lignes * (largeur / colonnes() * 0.4 + 55) + 40))
    plotOutput("evolution", height = paste0(hauteur, "px"))
  })

  output$evolution <- renderPlot({
    validate(need(diff(input$periode) > 0, "Choisissez deux années différentes pour voir une évolution."))
    d <- courbes()
    validate(need(any(!is.na(d$nombre)), "Il n'y a pas de données pour ces prénoms sur cette période."))
    tracerEvolution(d, input$periode, input$mesure, colonnes())
  }, res = 110, alt = "Évolution annuelle des prénoms sélectionnés, sur des axes identiques.")

  output$noteCourbes <- renderText({
    d <- courbes()
    absentes <- sum(is.na(d$nombre))
    if (absentes > 0) {
      "Il manque des chiffres pour certaines années. Les trous dans les courbes ne veulent pas forcément dire zéro naissance."
    } else ""
  })

  output$titreClassement <- renderUI(tags$h2("Les 10 prénoms les plus donnés en ", input$periode[2]))

  output$classement <- renderPlot({
    tracerClassement(top(), input$mesure)
  }, res = 110, alt = "Classement décroissant des dix prénoms les plus attribués dans l'année sélectionnée.")

  output$titreEcarts <- renderUI(tags$h2("Quel écart entre ", input$periode[1], " et ", input$periode[2], " ?"))

  output$contexteEcarts <- renderUI(tags$p(
    "La première année est comparée à la dernière."))

  output$ecarts <- renderPlot({
    validate(need(diff(input$periode) > 0, "Choisissez deux années différentes pour calculer un écart."))
    d <- variations()
    validate(need(any(!is.na(d$ecart)), "Il manque les chiffres pour comparer ces prénoms entre ces deux années."))
    tracerEcarts(d, input$mesure)
  }, res = 110, alt = "Écarts entre les deux années, avec une ligne zéro séparant hausses et baisses.")

  output$noteEcarts <- renderText({
    d <- variations()
    absents <- prenom(d$preusuel[is.na(d$ecart)])
    note <- "On compare ici les deux années choisies, pas tout ce qui s'est passé entre les deux."
    if (length(absents) > 0) {
      paste0(note, " Pour ", paste(absents, collapse = ", "),
              ", il manque des chiffres en début ou en fin de période.")
    } else note
  })

  output$contexteGenerations <- renderUI(tags$p(paste0(
    if (input$sexe == "2") "Filles" else "Garçons", " · ", input$periode[1], "–", input$periode[2],
    ". On retrouve les prénoms arrivés en tête d'au moins une période.")))

  output$zoneGenerations <- renderUI({
    g <- parGeneration()
    hauteur <- max(350, length(unique(g$donnees$preusuel)) * 45 + 170)
    plotOutput("generations", height = paste0(hauteur, "px"))
  })

  output$generations <- renderPlot({
    tracerGenerations(parGeneration())
  }, res = 110, alt = "Popularité par décennie des prénoms arrivés en tête, avec les pourcentages dans les cases.")

  output$bilanGenerations <- renderUI({
    g <- parGeneration()
    premiers <- g$premiers
    debut <- premiers[1, ]
    fin <- premiers[nrow(premiers), ]
    if (debut$preusuel == fin$preusuel) {
      tags$p(class = "insight", paste0(prenom(debut$preusuel),
              " est en tête dans la première et dans la dernière période."))
    } else {
      bornes <- g$bornes
      tags$p(class = "insight", paste0(prenom(debut$preusuel), " arrive en tête sur ",
        bornes$debut[1], "–", bornes$fin[1], ", ", prenom(fin$preusuel), " sur ",
        tail(bornes$debut, 1), "–", tail(bornes$fin, 1), "."))
    }
  })

  output$export <- downloadHandler(
    filename = function() paste0(if (identical(input$vue, "generations")) "generations-" else "prenoms-",
                                  input$periode[1], "-", input$periode[2], ".csv"),
    content = function(file) {
      if (identical(input$vue, "generations")) {
        g <- parGeneration()
        d <- g$donnees[, c("preusuel", "decennie", "nombre", "part")]
        d$debut <- g$bornes$debut[match(d$decennie, g$bornes$decennie)]
        d$fin <- g$bornes$fin[match(d$decennie, g$bornes$decennie)]
        d <- d[, c("preusuel", "debut", "fin", "nombre", "part")]
        names(d) <- c("prenom", "debut", "fin", "naissances", "part_pct")
      } else {
        d <- courbes()[, c("preusuel", "annee", "nombre", "part")]
        names(d) <- c("prenom", "annee", "naissances", "part_pct")
      }
      d$sexe <- if (input$sexe == "2") "Feminin" else "Masculin"
      write.csv2(d, file, row.names = FALSE, na = "", fileEncoding = "UTF-8")
    }
  )
}

shinyApp(ui, server)
