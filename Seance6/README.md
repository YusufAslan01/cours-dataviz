# Les prénoms au fil des générations

Le tableau de bord est disponible [ici](https://yusufaslan.shinyapps.io/prenoms-generations/).

## Démarche

Nous avons utilisé les données de l’INSEE pour voir comment les prénoms donnés en France ont changé entre 1900 et 2022. L’application permet de choisir une période, les filles ou les garçons et les prénoms à comparer. Deux onglets regroupent les courbes, les classements et la comparaison par décennie.

Les pourcentages permettent de comparer les années malgré les variations du nombre de naissances. Ils sont calculés avec les naissances du fichier, filles et garçons séparés, prénoms rares inclus. Quand un chiffre manque, il reste vide au lieu de devenir zéro.

## Résultats

- Marie passe de 7,40 % des naissances féminines du fichier en 1946 à 0,16 % en 2022 : le prénom devient beaucoup moins fréquent.
- Julie atteint son pic en 1987, Emma en 2006 : les prénoms populaires changent d’une génération à l’autre.
- En 2022, Jade est en tête chez les filles avec 3 420 enfants, et Gabriel chez les garçons avec 4 889.

Avant 1946, le fichier est incomplet. Certains petits nombres ne sont pas publiés et Mayotte est prise en compte depuis 2013.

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
