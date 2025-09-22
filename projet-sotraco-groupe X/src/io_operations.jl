using CSV, DataFrames
include("types.jl") 

# ==========================#Charger les lignes de bus#==========================

function charger_lignes(path::String)
    df = CSV.read(path, DataFrame)
    
    lignes = [
        LigneBus(
            row.id,
            row.nom_ligne,
            row.origine,
            row.destination,
            row.distance_km,
            row.duree_trajet_min,
            row.tarif_fcfa,
            row.frequence_min,
            row.statut
        ) for row in eachrow(df)
    ]
    return lignes
end

# ==========================#Charger les arrêts#==========================

function charger_arrets(path::String)
    df = CSV.read(path, DataFrame)
    
    arrets = [
        Arret(
            row.id,
            row.nom_arret, 
            row.quartier,
            row.zone,
            row.latitude,
            row.longitude,
            row.abribus == "Oui",
            row.eclairage == "Oui",
            [parse(Int, s) for s in split(row.lignes_desservies, ',')] 
 
        ) for row in eachrow(df)
    ]
    return arrets
end

# ==========================#Charger la fréquentation#==========================

function charger_frequentation(path::String)
    df = CSV.read(path, DataFrame)
    
    freq = [
        Frequentation(
            row.id,
            row.date,
            row.heure,
            row.ligne_id,
            row.arret_id,
            row.montees,
            row.descentes,
            row.occupation_bus,
            row.capacite_bus
        ) for row in eachrow(df)
    ]
    return freq
end

# ==========================#Section code d'export#==============================

# ==========================#Exporter les lignes de bus#==========================

function exporter_lignes(lignes::Vector{LigneBus}, path::String)
    # Créer un DataFrame à partir des structures LigneBus
    df = DataFrame(
        id = [l.id for l in lignes],
        nom_ligne = [l.nom_ligne for l in lignes],
        origine = [l.origine for l in lignes],
        destination = [l.destination for l in lignes],
        distance_km = [l.distance_km for l in lignes],
        duree_trajet_min = [l.duree_trajet_min for l in lignes],
        tarif_fcfa = [l.tarif_cfa for l in lignes],
        frequence_min = [l.frequence_min for l in lignes],
        statut = [l.statut for l in lignes]
    )
    # Exporter le DataFrame vers un fichier CSV
    CSV.write(path, df)
end

# ==========================#Exporter les arrêts#==========================

function exporter_arrets(arrets::Vector{Arret}, path::String)
    df = DataFrame(
        id = [a.id for a in arrets],
        nom_arret = [a.nom_arret for a in arrets],
        quartier = [a.quartier for a in arrets],
        zone = [a.zone for a in arrets],
        latitude = [a.latitude for a in arrets],
        longitude = [a.longitude for a in arrets],
        abribus = [a.abribus ? "Oui" : "Non" for a in arrets],
        eclairage = [a.eclairage ? "Oui" : "Non" for a in arrets],
        lignes_desservies = [join(a.lignes_desservies, ",") for a in arrets]
    )
    CSV.write(path, df)
end

# ==========================#Exporter la fréquentation#==========================

function exporter_frequentation(freq::Vector{Frequentation}, path::String)
    df = DataFrame(
        id = [f.id for f in freq],
        date = [f.date for f in freq],
        heure = [f.heure for f in freq],
        ligne_id = [f.ligne_id for f in freq],
        arret_id = [f.arret_id for f in freq],
        montees = [f.montees for f in freq],
        descente = [f.descente for f in freq],
        occupation_bus = [f.occupation_bus for f in freq],
        capacite_bus = [f.capacite_bus for f in freq]
    )
    CSV.write(path, df)
end

#__________________________fin code d'exportation__________________

