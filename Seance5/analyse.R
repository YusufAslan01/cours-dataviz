# Depuis ce dossier : source("analyse.R", encoding = "UTF-8")
# Packages : install.packages(c("sf", "ggplot2", "scales", "ragg"))

if (.Platform$OS.type == "windows") {
  invisible(Sys.setlocale("LC_CTYPE", "English_United States.utf8"))
}
library(sf)
library(ggplot2)
options(scipen = 999)
dir.create("images", showWarnings = FALSE)

# Lecture et sélection : une ligne correspond à un accident.
d <- read.csv2("donnees/caract-2025.csv", colClasses = "character",
               na.strings = c("", "NA", "N/A"), fileEncoding = "UTF-8")
d <- unique(d)
stopifnot(!anyNA(d$Num_Acc), !anyDuplicated(d$Num_Acc))
codes <- c("75", "77", "78", "91", "92", "93", "94", "95")
d <- d[d$dep %in% codes & !is.na(d$an) & d$an == "2025", ]
d$date <- as.Date(sprintf("%s-%02d-%02d", d$an, as.integer(d$mois), as.integer(d$jour)))
stopifnot(!anyNA(d$date))
d$latitude <- as.numeric(sub(",", ".", d$lat, fixed = TRUE))
d$longitude <- as.numeric(sub(",", ".", d$long, fixed = TRUE))
libelles <- c("1" = "Plein jour", "2" = "Crépuscule ou aube",
              "3" = "Nuit sans éclairage public",
              "4" = "Nuit avec éclairage public non allumé",
              "5" = "Nuit avec éclairage public allumé")
d$luminosite <- unname(libelles[d$lum])
d$luminosite[is.na(d$luminosite)] <- "Non renseigné"

# Contrôle des coordonnées ; les points écartés restent dans les barres.
departements <- st_read("donnees/contours-idf.geojson", quiet = TRUE)
departements <- st_make_valid(st_transform(departements, 2154))
zone <- st_buffer(st_union(departements), 1000)
valides <- with(d, is.finite(latitude) & is.finite(longitude) &
                 abs(latitude) <= 90 & abs(longitude) <= 180 &
                 latitude != 0 & longitude != 0)
points <- st_as_sf(d[valides, ], coords = c("longitude", "latitude"), crs = 4326)
points <- st_transform(points, 2154)
points <- points[lengths(st_intersects(points, zone)) > 0, ]

# Grille : 2 km entre les côtés opposés de chaque hexagone.
grille <- st_sf(geometry = st_make_grid(zone, cellsize = 2000, square = FALSE))
intersections <- st_intersects(points, grille)
stopifnot(all(lengths(intersections) > 0))
cellules <- vapply(intersections, function(x) x[1], integer(1))
grille$accidents <- tabulate(cellules, nbins = nrow(grille))
stopifnot(sum(grille$accidents) == nrow(points))
hex <- grille[grille$accidents > 0, ]
classes <- c("1 à 4", "5 à 19", "20 à 49", "50 à 99", "100 à 199", "200 ou plus")
hex$classe <- cut(hex$accidents, breaks = c(0, 4, 19, 49, 99, 199, Inf), labels = classes)
palette <- setNames(c("#C6DBEF", "#9ECAE1", "#6BAED6", "#4292C6", "#2171B5", "#084594"), classes)

nombre <- function(x) format(x, big.mark = " ", scientific = FALSE, trim = TRUE)
pourcentage <- function(x) paste0(formatC(x, format = "f", digits = 1, decimal.mark = ","), " %")
themeCommun <- theme_minimal(base_size = 13) +
  theme(plot.background = element_rect(fill = "white", colour = NA),
        plot.title = element_text(size = 22, face = "bold", colour = "#172B3A", margin = margin(b = 9)),
        plot.subtitle = element_text(size = 12, colour = "#526574", margin = margin(b = 16)),
        plot.caption = element_text(size = 10, colour = "#526574", hjust = 0,
                                    lineheight = 1.3, margin = margin(t = 14)),
        plot.title.position = "plot", plot.caption.position = "plot",
        plot.margin = margin(24, 28, 22, 28), panel.grid.minor = element_blank())

etiquettes <- st_sf(code = departements$code,
                    geometry = st_point_on_surface(st_geometry(departements)))
b <- st_bbox(zone)
echelle <- data.frame(x = b["xmin"] + 9000, xend = b["xmin"] + 29000, y = b["ymin"] + 5500)
nord <- data.frame(x = b["xmin"] + 7000, y = b["ymax"] - 13000, yend = b["ymax"] - 5000)

carte <- ggplot() +
  geom_sf(data = departements, fill = "#F1F3F5", colour = NA) +
  geom_sf(data = hex, aes(fill = classe), colour = NA) +
  geom_sf(data = departements, fill = NA, colour = "#8C9CA6", linewidth = 0.35) +
  geom_sf_label(data = etiquettes, aes(label = code), fill = "white", colour = "#172B3A",
                size = 3.6, fontface = "bold", linewidth = 0,
                label.padding = grid::unit(0.12, "lines")) +
  geom_segment(data = echelle, aes(x = x, xend = xend, y = y, yend = y), linewidth = 0.8) +
  geom_text(data = echelle, aes(x = (x + xend) / 2, y = y - 3000), label = "20 km", size = 3.4) +
  geom_segment(data = nord, aes(x = x, xend = x, y = y, yend = yend),
               arrow = grid::arrow(length = grid::unit(2, "mm"))) +
  geom_text(data = nord, aes(x = x, y = yend + 3000), label = "N", size = 3.4) +
  scale_fill_manual(values = palette, drop = FALSE, name = "Accidents par\nhexagone") +
  coord_sf(crs = 2154, datum = NA, expand = FALSE,
           xlim = c(b["xmin"] - 4000, b["xmax"] + 4000),
           ylim = c(b["ymin"] - 3000, b["ymax"] + 4000)) +
  labs(title = "Où se concentrent les accidents en Île-de-France ?",
       subtitle = paste0("2025 · ", nombre(nrow(points)), " accidents corporels localisés\n",
                          "Hexagones de 2 km entre côtés opposés · les numéros repèrent les départements"),
       caption = paste0("Zones gris clair : aucun accident représenté. Une couleur plus foncée indique un effectif plus élevé.\n",
                        "Nombres d'accidents, sans mesure du trafic ni de la gravité.\n",
                        "Sources : ONISR / BAAC 2025 ; contours administratifs 2025 diffusés par Etalab.")) +
  themeCommun + theme(panel.grid = element_blank(), axis.title = element_blank(),
                      axis.text = element_blank(), axis.ticks = element_blank(),
                      legend.title = element_text(size = 12, face = "bold"),
                      legend.text = element_text(size = 11),
                      legend.key.height = grid::unit(8, "mm"))
ggsave("images/carte-accidents-idf-2025.png", carte, width = 12, height = 9.5,
       dpi = 160, device = ragg::agg_png, bg = "white")

# Comparaison des conditions de luminosité sur tous les accidents retenus.
t <- as.data.frame(table(d$luminosite))
names(t) <- c("luminosite", "accidents")
t <- t[order(-t$accidents), ]
t$part <- 100 * t$accidents / nrow(d)
t$etiquette <- paste0(nombre(t$accidents), "  ·  ", pourcentage(t$part))
t$luminosite <- factor(t$luminosite, levels = rev(as.character(t$luminosite)))
stopifnot(sum(t$accidents) == nrow(d))

barres <- ggplot(t, aes(x = accidents, y = luminosite)) +
  geom_col(width = 0.58, fill = "#24678D") +
  geom_text(aes(label = etiquette), hjust = 0, nudge_x = 160, size = 4.2, colour = "#172B3A") +
  scale_x_continuous(limits = c(0, max(t$accidents) * 1.26), breaks = seq(0, 10000, 2000),
                      labels = scales::label_number(big.mark = " ", accuracy = 1),
                      expand = expansion(mult = c(0, 0))) +
  scale_y_discrete(labels = function(x) gsub("éclairage public ", "éclairage public\n", x, fixed = TRUE)) +
  labs(title = "Dans quelles conditions de lumière ont lieu les accidents ?",
       subtitle = paste0("Île-de-France, 2025 · ", nombre(nrow(d)), " accidents corporels\n",
                          "Effectif et part du total, pour chaque condition de luminosité"),
       x = "Nombre d'accidents", y = NULL,
       caption = paste0("Chaque accident compte une fois. Les barres commencent à zéro.\n",
                        "Ces proportions ne mesurent pas le risque : la circulation varie selon l'heure et la luminosité.\n",
                        "Source : ONISR / BAAC 2025, fichier Caractéristiques.")) +
  themeCommun + theme(panel.grid.major.y = element_blank(),
                      panel.grid.major.x = element_line(colour = "#E3E9ED"),
                      axis.text.y = element_text(size = 12, colour = "#172B3A"),
                      axis.title.x = element_text(size = 11, margin = margin(t = 10)))
ggsave("images/accidents-luminosite-idf-2025.png", barres, width = 13, height = 6.7,
       dpi = 160, device = ragg::agg_png, bg = "white")

# Totaux utilisés dans le rendu.
print(c(accidents = nrow(d), cartographies = nrow(points), hexagones = nrow(hex),
        paris_petite_couronne = sum(d$dep %in% c("75", "92", "93", "94"))))
print(t[, c("luminosite", "accidents", "part")], row.names = FALSE)
