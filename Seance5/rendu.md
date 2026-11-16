# Accidents routiers en Île-de-France en 2025



La [base officielle BAAC 2025](https://www.data.gouv.fr/datasets/bases-de-donnees-annuelles-des-accidents-corporels-de-la-circulation-routiere-annees-de-2005-a-2025) contient **14 760 accidents corporels en Île-de-France**. Une ligne correspond à un accident. Les variables utilisées sont l’identifiant, le département, les coordonnées, la date et la luminosité.

Nettoyage : sélection des huit départements et de 2025, conversion des coordonnées, contrôle des doublons, des dates et des positions. Aucun accident retenu n’est écarté. Les coordonnées sont projetées en Lambert-93 pour construire la grille en mètres.

## Où se concentrent les accidents ?

![Accidents en Île-de-France en 2025](images/carte-accidents-idf-2025.png)

**Paris et la petite couronne regroupent 70,1 % des accidents**, soit 10 342 accidents. La grille d’hexagones de 2 km entre côtés opposés évite la superposition des points et permet de comparer des surfaces identiques.

## Dans quelles conditions de lumière ?

![Accidents selon la luminosité](images/accidents-luminosite-idf-2025.png)

**65,0 % des accidents ont lieu en plein jour**, contre **29,2 % la nuit** et **5,8 % au crépuscule ou à l’aube**. Les barres horizontales permettent de comparer les effectifs et de lire les noms longs. L’axe commence à zéro et les valeurs sont directement indiquées.

Ces nombres ne mesurent pas le risque par déplacement : il faudrait connaître le trafic pour comparer la dangerosité. La précision des coordonnées et la taille des mailles influencent aussi la carte.