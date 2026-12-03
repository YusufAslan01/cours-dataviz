  # Les prénoms au fil des générations

Le tableau de bord est disponible [ici](https://yusufaslan.shinyapps.io/prenoms-generations/).

## Démarche

J’ai choisi le fichier national `nat2022.csv` de l’INSEE pour étudier les prénoms donnés en France entre 1900 et 2022. Il indique le nombre d’enfants ayant reçu chaque prénom, par année et par sexe.

J’ai retiré les lignes dont l’année est inconnue. Les prénoms rares regroupés par l’INSEE ne sont pas affichés dans les graphiques, mais ils restent dans le total utilisé pour calculer les pourcentages. Quand un chiffre manque, il reste vide au lieu d’être remplacé par zéro.

L’application comporte deux onglets. Le premier permet de suivre jusqu’à quatre prénoms, de consulter les dix premiers d’une année et de comparer deux dates. Le second montre les prénoms en tête par décennie. Les courbes servent à suivre l’évolution, les barres à comparer les valeurs et le tableau coloré à repérer les changements entre générations.

Les filtres permettent de choisir la période, les filles ou les garçons et les prénoms à comparer. L’affichage en pourcentage est proposé par défaut, car le nombre de naissances varie selon les années. On peut aussi afficher le nombre d’enfants et télécharger les données.

## Résultats

- Marie passe de 7,40 % des naissances féminines du fichier en 1946 à 0,16 % en 2022. Le prénom devient donc beaucoup moins fréquent, même en tenant compte des variations du nombre de naissances.
- En nombre de naissances, Julie atteint son pic en 1987 avec 9 934 filles, et Emma en 2006 avec 7 095. Les deux prénoms connaissent leur succès à des époques différentes.
- En 2022, Jade arrive en tête chez les filles avec 3 420 enfants, et Gabriel chez les garçons avec 4 889.

Les graphiques montrent ainsi des prénoms qui deviennent populaires, puis laissent leur place à d’autres. La vue par décennie permet de retrouver ces changements sur une longue période.

Il reste quelques limites : le fichier est incomplet avant 1946, certains petits nombres ne sont pas publiés et Mayotte est prise en compte depuis 2013. Ces données montrent comment les choix évoluent, mais elles n’expliquent pas pourquoi les parents choisissent un prénom.

## Règles appliquées

| Règle | Application |
|---|---|
| 17. Échelle | Les barres partent de zéro. |
| 18. Type de graphique | Courbes pour l’évolution, barres pour les comparaisons. |
| 19. Palette | La vue par décennie utilise une palette continue et une légende chiffrée. |
| 20. Axes | Une seule mesure par graphique, sans double axe. |
| 22. Proportions | Les dimensions s’adaptent à l’écran sans écraser les courbes. |
| 25. Référence zéro | Une ligne sépare clairement les hausses et les baisses. |

## Lancer l’application

Dans RStudio, ouvrir le dossier contenant `app.R`, puis exécuter :

```r
install.packages(c("shiny", "bslib", "ggplot2", "scales"))
shiny::runApp()
```

## Sources

- [INSEE — fichier national des prénoms de 1900 à 2022](https://www.insee.fr/fr/statistiques/7633685).
- [GoldenViz — règles d’intégrité graphique](https://goldenviz.org/fr/integrity.html).
