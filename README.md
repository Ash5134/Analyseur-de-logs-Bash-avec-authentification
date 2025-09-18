# Analyseur de Logs Bash

[![Shell](https://img.shields.io/badge/Shell-Bash-blue.svg)](https://www.gnu.org/software/bash/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

---

## Description

Ce script Bash interactif permet d’analyser les fichiers de logs au choix ( ou `/var/log/auth.log` par défaut) pour :

- 🔐 Authentification sécurisée de l’utilisateur
- 🔍 Recherche de mots-clés
- 📅 Option : logs du dernier jour uniquement
- 🌐 Extraction et tri des IP par fréquence d’échec
- 📝 Sauvegarde automatique du rapport (`rapport_analyse.txt`)

---

## Fonctionnalités

| Fonctionnalité | Description |
|----------------|-------------|
| Authentification | Vérifie l’utilisateur et le mot de passe, jusqu’à 3 tentatives |
| Analyse log | Lecture du fichier log avec ou sans filtre mot-clé |
| Filtrage par jour | Option pour analyser uniquement les logs du dernier jour |
| Comptage occurrences | Nombre total de lignes correspondant au mot-clé |
| IP triées | Liste des adresses IP par nombre d’échecs |
| Rapport | Résultat sauvegardé dans `rapport_analyse.txt` |
| Fonction `analyser_log` | Encapsule la logique pour réutilisation dans d’autres scripts |

---

## Prérequis

- Linux avec Bash
- Commandes : `grep`, `awk`, `sort`, `uniq`, `lsof`, `mktemp`
- Accès en lecture au fichier log

---

## Installation

```bash
git clone https://github.com/Ash5134/Analyseur-de-logs-Bash-avec-authentification.git
cd Analyseur-de-logs-Bash-avec-authentification
chmod +x analyseur_de_logs_avec_authentification_Bash.sh
````

---

## Utilisation

```bash
./analyseur_de_logs_avec_authentification_Bash.sh
```

### Exemple d’interaction :

```text
Entrez votre nom d'utilisateur : bob
Entrez votre mot de passe :
Entrez le chemin du fichier log [./auth.log] :
Mot-clé à rechercher (laisser vide = tout afficher) : 
Analyser uniquement le dernier jour ? (y/n) : 
```

---

## Exemple de sortie

```text
=== Rapport d'analyse ===
123:Failed password for invalid user admin from 192.168.1.10 port 22 ssh2
...
Occurrences totales : 10
IP triées par fréquence d'échec :
5 192.168.1.10
3 10.0.0.5
2 172.16.0.1
```

---

## Points forts

* Authentification sécurisée intégrée
* Analyse complète et configurable
* Tri des IP pour identifier les sources d’échec
* Fonction réutilisable et modulable
* Utilisation de commandes Bash standard

---

## Axes d’amélioration

* Optimiser pour gros fichiers log
* Filtrage par type d’événement (SSH, sudo…)
* Paramétrage du fichier de sortie
* Nettoyage automatique des fichiers temporaires
* Authentification avancée via PAM ou sudo

---

## Licence

MIT License – libre à l’utilisation et à la modification
