# Les prénoms au fil des générations

[Ouvrir le tableau de bord](https://yusufaslan.shinyapps.io/prenoms-generations/)

**Comment la popularité des prénoms évolue-t-elle en France entre 1900 et 2022 ?**

## Application

Le tableau de bord répond à la question avec quatre graphiques répartis dans deux onglets :

- **Comparer des prénoms** : suivre jusqu’à quatre prénoms dans le temps, voir les dix premiers d’une année et comparer le début et la fin d’une période.
- **Générations** : retrouver les prénoms les plus donnés par décennie et voir comment leur popularité change.

Les filtres portent sur les filles ou les garçons et sur la période. On peut afficher les pourcentages ou le nombre d’enfants, puis télécharger les données. Les pourcentages sont proposés par défaut : ils permettent de comparer les années même quand le nombre de naissances change.

Le pourcentage est calculé avec les naissances du fichier, séparément pour les filles et les garçons. Les prénoms rares regroupés comptent dans le total. Les lignes sans année précise (`XXXX`) sont écartées. Quand un chiffre manque, il reste vide au lieu de devenir zéro. Les courbes gardent la même échelle.

## Résultats

- En 1987, 9 934 filles reçoivent le prénom Julie. En 2006, 7 095 reçoivent le prénom Emma : leurs pics se situent à des époques différentes.
- Dans le fichier, Marie passe de 31 187 filles en 1946 à 545 en 2022, soit une baisse de 7,40 % à 0,16 % des naissances féminines de l’année.
- En 2022, Jade arrive en tête chez les filles avec 3 420 enfants ; Gabriel est premier chez les garçons avec 4 889.
- La vue par décennie montre la succession de Marie, Sylvie, Sandrine, Aurélie, Laura, Léa, Emma et Jade chez les filles, sur la période 1946–2022.

On voit des prénoms devenir populaires, puis laisser la place à d’autres. Ces chiffres ne disent pas pourquoi les parents font ces choix. Avant 1946, il manque des naissances dans le fichier. Mayotte est prise en compte depuis 2013 et certains petits nombres ne sont pas publiés.

## Intégrité : règles 17 à 25

| Règle | Problème | Conséquence | Correction |
|---|---|---|---|
| 17. Échelle | Barres tronquées | Écarts exagérés | Partir de zéro. |
| 18. Type | Courbe entre catégories | Continuité suggérée | Adapter le graphique aux variables. |
| 19. Palette | Couleurs arc-en-ciel | Fausses ruptures | Employer une gamme perceptuelle. |
| 20. Double axe | Échelles superposées | Relation trompeuse | Séparer ou harmoniser les mesures. |
| 21. Aires | Base tronquée | Surface amplifiée | Remplir depuis zéro. |
| 22. Proportions | Figure trop étirée | Pentes déformées | Garder des dimensions équilibrées. |
| 23. Classes | Découpage inadapté | Distribution masquée | Choisir des classes pertinentes. |
| 24. Couleurs | Couleurs incohérentes | Groupes fictifs | Stabiliser leur signification. |
| 25. Zéro | Référence absente | Signes mal comparés | Tracer la ligne zéro. |

**Règles appliquées : 17, 18, 19, 20, 22 et 25.** Les barres partent de zéro, les courbes suivent le temps et chaque graphique utilise une seule mesure. La vue par décennie emploie la palette continue viridis, avec une légende chiffrée. Les dimensions s’adaptent à l’écran sans écraser les courbes et le zéro est bien visible sur les écarts. Les barres sont triées et les unités sont indiquées.

## Exécution

Dans RStudio, ouvrir le dossier contenant `app.R`, puis exécuter :

```r
install.packages(c("shiny", "bslib", "ggplot2", "scales"))
shiny::runApp()
```

## Publication sur shinyapps.io

Après connexion du compte dans RStudio :

```r
install.packages("rsconnect")
rsconnect::deployApp(appName = "prenoms-generations",
                     account = "yusufaslan",
                     appFiles = c("app.R", "data/nat2022.csv"))
```

## Sources

- [INSEE — fichier national des prénoms 1900–2022](https://www.insee.fr/fr/statistiques/7633685), 703 007 lignes, quatre variables : sexe, prénom, année et effectif.
- [GoldenViz — intégrité et exemples](https://goldenviz.org/fr/integrity.html), [complétude](https://goldenviz.org/fr/completeness.html) et [lisibilité](https://goldenviz.org/fr/readability.html).
