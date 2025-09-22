using Statistics
using DataFrames
using Dates

include("types.jl")   
include("io_operations.jl") 

# ==========================#Analyse de la fréquentation#==========================

"""
    analyser_frequentation_par_heure(data_frequentation)

Agrège les données de fréquentation pour calculer le nombre total de passagers
par ligne et par heure de la journée. Cela permet d'identifier les heures de pointe.
"""
function analyser_frequentation_par_heure(data_frequentation::Vector{Frequentation})
    df = DataFrame(
        id = [f.id for f in data_frequentation],
        date = [f.date for f in data_frequentation],
        heure = [f.heure for f in data_frequentation],
        ligne_id = [f.ligne_id for f in data_frequentation],
        montees = [f.montees for f in data_frequentation]
    )

    df.heure_du_jour = Dates.hour.(df.heure)
    
    # Grouper par ligne et par heure pour obtenir le total des montées
    df_agreg = groupby(df, [:ligne_id, :heure_du_jour])
    df_result = combine(df_agreg, :montees => sum => :total_montees)
    
    return df_result
end

# ==========================#Algorithme d'optimisation#==========================

"""
    optimiser_frequence(ligne::LigneBus, frequentation_totale::Int)

Optimise la fréquence d'une ligne de bus en fonction de sa fréquentation.
- seuil = nombre de passagers/jour à partir duquel on augmente la fréquence.
Retourne la nouvelle fréquence (en minutes).
"""
function optimiser_frequence(ligne::LigneBus, frequentation_totale::Int; seuil=1000)
    freq = ligne.frequence_min

    if frequentation_totale > 2 * seuil
        freq = max(5, freq ÷ 2)   # très fréquentée → fréquence divisée par 2 (minimum 5 min)
    elseif frequentation_totale > seuil
        freq = max(10, freq - 5)  # assez fréquentée → réduire un peu l’intervalle
    else
        freq = min(60, freq + 5)  # faible demande → augmenter l’intervalle
    end
    return freq
end

# ==========================#Autres fonctions de métriques#==========================

function temps_attente_moyen(frequence_min::Int)
    return frequence_min / 2
end

function taux_occupation(nb_passagers::Int, nb_bus::Int, capacite::Int)
    capacite_totale = nb_bus * capacite
    return nb_passagers / capacite_totale
end

function cout_exploitation(nb_bus::Int, distance_km::Float64, cout_km::Float64)
    return nb_bus * distance_km * cout_km
end

"Calcule la moyenne des montées par arrêt"
function moyenne_montees(data)
    return mean(data.montees)
end

"Calcule la moyenne des descentes par arrêt"
function moyenne_descentes(data)
    return mean(data.descentes)
end

"Calcule le taux moyen d’occupation des bus"
function occupation_moyenne(data)
    return mean(data.occupation_bus ./ data.capacite_bus)
end

"Calcule le temps d’attente moyen (si la colonne existe)"
function temps_attente_moyen(data)
    if :temps_attente in names(data)
        return mean(data.temps_attente)
    else
        return missing
    end
end
