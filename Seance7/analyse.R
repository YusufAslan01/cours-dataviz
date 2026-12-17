#1 - Importation des données

library(ggplot2)
library(cowplot)

fichier <- "co2-2025.csv"
if (!file.exists(fichier)) {
  version <- "e830f0992c29d9d587330ac6c076a149315bc5a1"
  url <- paste0("https://raw.githubusercontent.com/owid/co2-data/", version, "/owid-co2-data.csv")
  source_csv <- tempfile(fileext = ".csv")
  download.file(url, source_csv, mode = "wb")
  donnees <- read.csv(source_csv, fileEncoding = "UTF-8")
  extrait <- subset(donnees, year == 2025, select = c(
    country, year, iso_code, population, co2, co2_per_capita, share_global_co2, cumulative_co2
  ))
  write.csv(extrait, fichier, row.names = FALSE, na = "", fileEncoding = "UTF-8")
}

emissions <- read.csv(fichier, fileEncoding = "UTF-8")
monde <- subset(emissions, country == "World")
pays <- subset(emissions, (nzchar(iso_code) | country == "Kosovo") &
                 !is.na(co2) & !is.na(co2_per_capita))

#2 - Classements et comparaison des pays

pays <- pays[order(-pays$co2), ]
pays$rang_total <- rank(-pays$co2, ties.method = "min")
pays$rang_habitant <- rank(-pays$co2_per_capita, ties.method = "min")
selection <- subset(pays, rang_total <= 5 | rang_habitant <= 5)

noms <- c(CHN = "Chine", USA = "États-Unis", IND = "Inde", RUS = "Russie", JPN = "Japon",
          ARE = "Émirats arabes unis", KWT = "Koweït", QAT = "Qatar", BHR = "Bahreïn", BRN = "Brunei")
selection$nom <- unname(noms[selection$iso_code])
stopifnot(!anyNA(selection$nom), !anyDuplicated(pays$country), nrow(monde) == 1)

top_total <- subset(selection, rang_total <= 5)
top_habitant <- subset(selection, rang_habitant <= 5)
top_habitant <- top_habitant[order(top_habitant$rang_habitant), ]

part_trois <- 100 * sum(pays$co2[1:3]) / monde$co2
historique <- pays[order(-pays$cumulative_co2), c("country", "cumulative_co2")]
print(selection[c("nom", "rang_total", "co2", "rang_habitant", "co2_per_capita", "share_global_co2")])
cat("Part des trois premiers pays dans le total mondial :", round(part_trois, 1), "%\n")
print(head(historique, 2))

#3 - Présentation des graphiques

bleu <- "#17628A"
orange <- "#B3491D"
encre <- "#122E42"
gris <- "#475F70"
source_co2 <- "Source : Our World in Data · Global Carbon Budget 2026   |   Émissions territoriales hors changement d’usage des sols."

nombre <- function(x, decimales = 0) {
  formatC(x, format = "f", digits = decimales, big.mark = " ", decimal.mark = ",")
}

theme_co2 <- theme_minimal(base_size = 14) +
  theme(
    plot.title.position = "plot",
    plot.title = element_text(face = "bold", size = 16, margin = margin(b = 2)),
    plot.subtitle = element_text(colour = gris, size = 12, margin = margin(b = 9)),
    axis.title = element_blank(),
    axis.text.x = element_text(size = 11, colour = gris, margin = margin(t = 7)),
    axis.text.y = element_text(size = 13, colour = encre, margin = margin(r = 10)),
    panel.grid = element_blank(),
    panel.grid.major.x = element_line(colour = "#DBE4EA", linewidth = 0.35),
    plot.margin = margin(6, 12, 4, 12)
  )

figure <- function(gauche, droite, titre, sous_titre, largeurs) {
  plot_grid(gauche, droite, nrow = 1, rel_widths = largeurs) +
    labs(title = titre, subtitle = sous_titre, caption = source_co2) +
    theme(
      plot.title = element_text(size = 21, face = "bold", colour = encre, margin = margin(b = 5)),
      plot.subtitle = element_text(size = 13, colour = gris, margin = margin(b = 12)),
      plot.caption = element_text(size = 10.5, colour = gris, hjust = 0, margin = margin(t = 12)),
      plot.margin = margin(16, 18, 14, 18)
    )
}

#4 - Émissions totales et émissions par habitant

graphique <- function(d, total, comparaison = FALSE) {
  d$nom <- factor(d$nom, levels = rev(d$nom))
  couleur <- if (total) bleu else orange
  p <- ggplot(d, aes(y = nom)) +
    scale_y_discrete(expand = expansion(add = c(0.55, if (comparaison) 1.2 else 0.6))) +
    theme_co2 +
    theme(plot.title = element_text(colour = couleur))

  if (comparaison) {
    p <- p + geom_hline(yintercept = seq_len(nrow(d)), colour = "#E8EEF2", linewidth = 0.4)
  }

  if (total) {
    p <- p +
      geom_col(aes(x = co2), fill = bleu, width = 0.56, orientation = "y") +
      geom_label(aes(x = co2, label = nombre(co2)), nudge_x = 190, hjust = 0,
                 colour = encre, size = 4.4, label.padding = unit(0.08, "lines"), linewidth = 0) +
      scale_x_continuous(limits = c(0, 15500), breaks = (0:3) * 4000,
                         labels = nombre, expand = c(0, 0)) +
      labs(title = "Émissions totales", subtitle = "Millions de tonnes de CO₂")
  } else {
    if (comparaison) {
      moyenne <- monde$co2_per_capita
      p <- p +
        geom_vline(xintercept = moyenne, linetype = "dashed", colour = gris, linewidth = 0.55) +
        annotate("label", x = moyenne, y = nrow(d) + 0.86, hjust = 0.1,
                 label = paste("Moyenne mondiale ·", nombre(moyenne, 2), "t"),
                 colour = gris, size = 4, linewidth = 0) +
        theme(axis.text.y = element_blank())
    }
    p <- p +
      geom_point(aes(x = co2_per_capita), size = 3.8, colour = orange) +
      geom_label(aes(x = co2_per_capita, label = nombre(co2_per_capita, 2)),
                 nudge_x = 1, hjust = 0, colour = encre, size = 4.4,
                 label.padding = unit(0.1, "lines"), linewidth = 0) +
      scale_x_continuous(limits = c(0, 40), breaks = (0:4) * 10, expand = c(0, 0)) +
      labs(title = "Émissions par habitant", subtitle = "Tonnes de CO₂ par personne")
  }
  p
}

#5 - Export des deux figures

classements <- figure(
  graphique(top_total, total = TRUE), graphique(top_habitant, total = FALSE),
  "Quels pays émettent le plus de CO₂ en 2025 ?",
  sprintf("Les cinq premiers de chaque classement, sur %d pays et territoires.", nrow(pays)),
  largeurs = c(47, 53)
)

comparaison <- figure(
  graphique(selection, total = TRUE, comparaison = TRUE),
  graphique(selection, total = FALSE, comparaison = TRUE),
  "Les émissions de CO₂ des dix pays retenus en 2025",
  "Parmi ces dix pays, seule l’Inde se situe sous la moyenne mondiale par habitant.",
  largeurs = c(57, 43)
)

ggsave("classements.png", classements, width = 12, height = 5, dpi = 180, bg = "white")
ggsave("comparaison.png", comparaison, width = 12, height = 7.3, dpi = 180, bg = "white")
