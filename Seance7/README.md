# Quels pays émettent le plus de CO₂ ?

En 2025, la Chine, les États-Unis et l’Inde représentent à eux trois **53 % des émissions mondiales de CO₂**. Pourtant, aucun des trois ne figure parmi les cinq premiers par habitant.

J’ai classé les 219 pays et territoires pour lesquels les deux chiffres sont disponibles. À gauche, j’ai pris le total des émissions de chaque pays. À droite, j’ai divisé ce total par le nombre d’habitants avant de refaire le classement.

![La Chine arrive en tête pour les émissions totales et le Qatar pour les émissions par habitant en 2025.](classements.png)

La Chine représente à elle seule **31,8 % des émissions mondiales**. Le Qatar, premier par habitant avec 31,47 tonnes, ne représente que 0,25 % du total mondial.

## Chine ou États-Unis, qui émet le plus par habitant ?

Ni la Chine ni les États-Unis ne figurent dans le classement de droite. Pour les comparer, j’ai réuni les dix pays des deux listes en gardant les deux chiffres de chaque pays sur la même ligne.

![Les dix pays sont alignés par émissions totales décroissantes. À droite, le trait pointillé indique la moyenne mondiale de 4,74 tonnes par habitant.](comparaison.png)

En 2025, la Chine a émis 12,4 milliards de tonnes de CO₂, contre 5 milliards pour les États-Unis. **Par habitant, l’ordre s’inverse** avec 14,50 tonnes aux États-Unis contre 8,77 en Chine. Les deux pays dépassent la moyenne mondiale de 4,74 tonnes.

Le choix de la période change aussi le résultat. Si on additionne les émissions de 1750 à 2025, les États-Unis passent devant la Chine avec 439 milliards de tonnes contre 298.

Les données couvrent les émissions produites sur chaque territoire, hors changement d’usage des sols. Si la France importe de l’acier fabriqué en Chine, les émissions liées à sa fabrication sont comptées en Chine. La moyenne par habitant ne donne donc pas l’empreinte carbone de chaque personne.

## Règles GoldenViz appliquées

| Règle | Mes choix graphiques |
|---|---|
| 3 · Unités | J’ai précisé les unités sous chaque titre, en millions de tonnes à gauche et en tonnes par habitant à droite. |
| 5 · Repère | Le trait pointillé indique la moyenne mondiale. Avec 2,19 tonnes par habitant, l’Inde est le seul des dix pays à se situer en dessous. |
| 9 · Étiquetage direct | Les valeurs figurent à côté des barres et des points. C’est surtout utile pour le Brunei et Bahreïn, dont les barres sont à peine visibles. |
| 12 · Tri | J’ai classé les dix pays par émissions totales décroissantes et gardé le même ordre à droite pour faciliter la comparaison. |
| 17 · Échelle | Les barres partent de zéro. Si l’axe commençait à 4 000 millions de tonnes, le rapport entre les longueurs des deux premières barres passerait de 2,5 à 8. |
| 20 · Double axe | J’ai placé les deux graphiques côte à côte pour que chaque indicateur ait sa propre échelle. |

**Sources** · [Our World in Data, Global Carbon Budget 2026](https://github.com/owid/co2-data) · [GoldenViz, Wajdi Ben Saad](https://goldenviz.org/fr/summary.html)

[Script R](analyse.R) (`ggplot2`, `cowplot`) · [Données de 2025](co2-2025.csv)
