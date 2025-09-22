# =========================#Définition des structures#=========================
using Dates 
# Un arrêt de bus
struct Arret
    id::Int
    nom::String   
    quartier::String
    zone::String
    latitude::Float64
    longitude::Float64
    abribus::Bool
    eclairage::Bool
    lignes_desservies::Vector{Int}
end


# Une ligne de bus
struct LigneBus
    id::Int
    nom_ligne::String
    origine::String
    destination::String
    distance_km::Float64
    duree_trajet_min::Int
    tarif_cfa::Int
    frequence_min::Int
    statut::String
end

# Un bus affecté à une ligne
struct Bus
    id::Int
    capacite::Int
    ligne_id::Int
end


# Un trajet effectué par un bus
struct Trajet
    bus_id::Int
    depart::Int
    arrivee::Int
    temps_depart::Float64
    temps_arrivee::Float64
end


# Fréquentation d'un bus
struct Frequentation
    id::Int
    date::Dates.Date 
    heure::Dates.Time 
    ligne_id::Int
    arret_id::Int
    montees::Int # attention aux accents, souvent pas gérés
    descente::Int
    occupation_bus::Int
    capacite_bus::Int
end

# =========================#Fonctions affichage bus#=========================

"""
Affiche les informations principales d'une ligne de bus
"""
function afficher_ligne(ligne::LigneBus)
    println("=== Ligne $(ligne.nom_ligne) ===")
    println("De $(ligne.origine) → $(ligne.destination)")
    println("Distance : $(ligne.distance_km) km | Durée : $(ligne.duree_trajet_min) min")
    println("Tarif : $(ligne.tarif_cfa) CFA | Fréquence : toutes les $(ligne.frequence_min) min")
    println("Statut : $(ligne.statut)")
end

