```bash
#!/bin/bash
#script

# ============================
# authentification utilisateur
# ============================

#initialisation
tentatives=0
max_tentatives=3

# boucle tant que tentaives < max_tentatives
while [[ "$tentatives" -lt "$max_tentatives" ]]; do
    echo "Tentative n°$((tentatives + 1))"

    #demander id
    read -p "Entrez votre nom d'utilisateur : " utilisateur
    #demander mot de passe
    read -s -p "Entrez votre mot de passe : " mdp
    echo

    # vérification de l'existence de l'utilisateur
    if ! getent passwd "$utilisateur" > /dev/null; then
        echo "Erreur : utilisateur inexistant" >&2
        tentatives=$((tentatives + 1))
        continue
    fi

    #test authentification
    echo "$mdp" | su - "$utilisateur" -c "exit" 2>/dev/null
    if [ $? -eq 0 ]; then 
        echo "Authentification réussie"
        break #sortie de boucle
    else
        echo "Erreur : identifiant ou mot de passe incorrect" >&2
        tentatives=$((tentatives + 1 ))
    fi

    # vérification si limite atteinte
    if [ $tentatives -eq $max_tentatives ]; then
        echo "Nombre maximum de tentatives atteint. Sortie ..." >&2
        exit 1
    fi
done

#suite si authentification réussie 
echo "Bienvenue, $utilisateur"

# ====================================
# Demande du fichier log et du mot-clé
# ====================================

read -p "Entrez le chemin du fichier log [./auth.log] : " LOG_FILE
LOG_FILE=${LOG_FILE:-/var/log/auth.log}

if [[ ! -r "$LOG_FILE" ]]; then
    echo "Erreur : le fichier $LOG_FILE n'existe pas ou n'est pas lisible" >&2
    exit 1
fi

read -p "Mot-clé à rechercher (laisser vide = tout afficher) : " MOTCLE
read -p "Analyser uniquement le dernier jour ? (y/n) : " JOUR

[[ ! -r "$LOG_FILE" ]] && echo "Erreur : fichier introuvable" >&2 && exit 1

TMP=$(mktemp)

# Filtrage par jour si demandé
if [[ "$JOUR" =~ ^[Yy]$ ]]; then
    TODAY=$(date '+%b %e')
    grep -F "$TODAY" "$LOG_FILE" > "$TMP"
else
    cp "$LOG_FILE" "$TMP"
fi

RAPPORT="rapport_analyse.txt"
echo "=== Rapport d'analyse ===" > "$RAPPORT"

# Lignes correspondantes + numéros
if [[ -n "$MOTCLE" ]]; then
    grep -in "$MOTCLE" "$TMP" | tee -a "$RAPPORT"
    NB=$(grep -ic "$MOTCLE" "$TMP")
else
    nl "$TMP" | tee -a "$RAPPORT"
    NB=$(wc -l < "$TMP")
fi

echo -e "\nOccurrences totales : $NB" | tee -a "$RAPPORT"

# IP triées par fréquence
grep -oE "from [0-9]+\.[0-9]+\.[0-9]+\.[0-9]+" "$TMP" \
    | awk '{print $2}' | sort | uniq -c | sort -nr | tee -a "$RAPPORT"

rm -f "$TMP"
echo "Résultats enregistrés dans $RAPPORT"

# ===========================
# fonction analyser log
# ===========================

# Fonction analyser_log
analyser_log() {
    local fichier="$1"
    local motcle="$2"
    local filtre_jour="$3"

    # Vérifier si le fichier est ouvert par un autre processus
    if lsof "$fichier" &>/dev/null; then
        echo "Avertissement : le fichier est utilisé par un autre processus"
    fi

    # Sauvegarder IFS original
    local IFS_original="$IFS"
    IFS=" "  # pour séparer les champs du log si nécessaire

    # Préparer le flux de lecture
    if [[ "$filtre_jour" == "y" ]]; then
        flux=$(tail -n 1000 "$fichier")   # lire seulement les dernières lignes
    else
        flux=$(cat "$fichier")
    fi

    # Initialiser tableau IP et compteur
    declare -A ip_count

    # Lecture du flux ligne par ligne
    while read -r ligne; do
        if [[ -z "$motcle" || "$ligne" == *"$motcle"* ]]; then
            echo "$ligne"  # stdout
            # Extraire IP (exemple pour auth.log SSH)
            ip=$(echo "$ligne" | awk '{for(i=1;i<=NF;i++) if($i ~ /^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$/) print $i}')
            if [[ -n "$ip" ]]; then
                ((ip_count["$ip"]++))
            fi
        fi
    done <<< "$flux"

    # Trier les IP par nombre d'échecs
    echo "IP triées par fréquence d'échec :"
    for ip in "${!ip_count[@]}"; do
        echo "${ip_count[$ip]} $ip"
    done | sort -nr

    # Restaurer IFS original
    IFS="$IFS_original"

    # Sauvegarder le rapport
    {
        echo "$flux"
        echo "IP triées par fréquence d'échec :"
        for ip in "${!ip_count[@]}"; do
            echo "${ip_count[$ip]} $ip"
        done | sort -nr
    } > rapport_analyse.txt 2>&1
}

# Exemple d'appel de la fonction
# analyser_log "/var/log/auth.log" "failed" "y"

echo "Analyse terminée. Rapport disponible dans rapport_analyse.txt"


