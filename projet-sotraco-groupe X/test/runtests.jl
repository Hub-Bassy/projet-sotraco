using Test
using CSV
using DataFrames
using Dates

# Inclure les fichiers source
include("../src/types.jl")
include("../src/io_operations.jl")
include("../src/optimisation.jl")

@testset "Tests complets du projet SOTRACO" verbose = true begin

    @testset "Module types.jl" begin
        # Test de la création des structures
        @testset "Création des structures" begin
            ligne_test = LigneBus(1, "Ligne A", "a", "b", 10.0, 30, 100, 15, "active")
            @test typeof(ligne_test) == LigneBus
            @test ligne_test.nom_ligne == "Ligne A"
            
            arret_test = Arret(1, "Arrêt Test", "Quartier", "Zone", 1.0, 1.0, true, false, [1, 2])
            @test typeof(arret_test) == Arret
        end
    end

    @testset "Module io_operations.jl" begin
        # --- Préparation des données de test ---
        test_lignes_csv_content = """id,nom_ligne,origine,destination,distance_km,duree_trajet_min,tarif_fcfa,frequence_min,statut
        1,Ligne A,Centre-ville,Kalgodin,33.0,60,300,15,active
        2,Ligne B,Plateau,Angre,25.5,45,200,20,inactive
        """
        test_arrets_csv_content = """id,nom_arret,quartier,zone,latitude,longitude,abribus,eclairage,lignes_desservies
        1,Arret 1,Cocody,Zone 1,5.32,-4.03,Oui,Oui,"1,2"
        2,Arret 2,Yopougon,Zone 2,5.35,-4.06,Non,Non,"1"
        """
        test_frequentation_csv_content = """id,date,heure,ligne_id,arret_id,montees,descentes,occupation_bus,capacite_bus
        1,2023-01-01,08:00:00,1,1,10,2,10,50
        2,2023-01-01,08:15:00,1,2,15,5,20,50
        """
        
        open("test_lignes.csv", "w") do f; write(f, test_lignes_csv_content); end
        open("test_arrets.csv", "w") do f; write(f, test_arrets_csv_content); end
        open("test_frequentation.csv", "w") do f; write(f, test_frequentation_csv_content); end

          @testset "Tests d'exportation" begin
        #_ Créer des données de test
        lignes_test = [
            LigneBus(10, "Ligne Test", "a", "b", 10.0, 20, 150, 10, "active"),
            LigneBus(11, "Ligne Exp", "c", "d", 5.0, 15, 100, 5, "active")
        ]
        
        # Exporter les lignes
        exporter_lignes(lignes_test, "test_export_lignes.csv")
        
        # Recharger les lignes exportées pour les vérifier
        lignes_rechargees = charger_lignes("test_export_lignes.csv")
        
        @test length(lignes_rechargees) == 2
        @test lignes_rechargees[1].nom_ligne == "Ligne Test"
        @test lignes_rechargees[2].frequence_min == 5
        
        # Nettoyage
        rm("test_export_lignes.csv")
    end
    
        # --- Tests d'IO ---
        @testset "Tests de chargement" begin
            lignes = charger_lignes("test_lignes.csv")
            @test length(lignes) == 2
            @test lignes[1].nom_ligne == "Ligne A"
            @test lignes[2].frequence_min == 20
    
            arrets = charger_arrets("test_arrets.csv")
            @test length(arrets) == 2
            @test arrets[1].abribus == true
    
            frequentation_data = charger_frequentation("test_frequentation.csv")
            @test length(frequentation_data) == 2
        end

        # --- Nettoyage des fichiers temporaires ---
        rm("test_lignes.csv")
        rm("test_arrets.csv")
        rm("test_frequentation.csv")
    end

    @testset "Module optimisation.jl" begin
        # Test de l'algorithme d'optimisation
        @testset "Tests d'optimisation de fréquence" begin
            ligne_test = LigneBus(1, "Ligne A", "a", "b", 10.0, 30, 100, 15, "active")
    
            nouvelle_freq_faible = optimiser_frequence(ligne_test, 500)
            @test nouvelle_freq_faible == 20
    
            nouvelle_freq_forte = optimiser_frequence(ligne_test, 1500)
            @test nouvelle_freq_forte == 10
    
            nouvelle_freq_tres_forte = optimiser_frequence(ligne_test, 2500)
            @test nouvelle_freq_tres_forte == 7
        end

        # Test des autres métriques
        @testset "Tests de métriques" begin
            @test temps_attente_moyen(10) == 5.0
            @test taux_occupation(50, 1, 50) == 1.0
        end
    end
end
