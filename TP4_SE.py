# --- Partie 1 : Modélisation des faits et règles ---

# Représentation des règles
# Une règle est un dictionnaire avec une liste de conditions et une conclusion
regles = [
    {
        "conditions": ["fievre", "toux"],
        "conclusion": "grippe"
    },  # R1
    {
        "conditions": ["grippe", "douleurs_thoraciques"],
        "conclusion": "infection_respiratoire"
    },  # R2
    {
        "conditions": ["infection_respiratoire", "essoufflement"],
        "conclusion": "hospitalisation_conseillee"
    }   # R3
]

# --- Partie 2 : Moteur d'inférence (Chaînage Avant) ---

def chainage_avant(faits_initiaux, regles):
    # On travaille sur une copie pour ne pas modifier la liste originale
    # L'utilisation d'un 'set' (ensemble) évite les doublons automatiquement
    base_de_faits = set(faits_initiaux)
    
    nouveaux_faits_ajoutes = True
    
    # Boucle "Tant que" l'on découvre de nouveaux faits
    while nouveaux_faits_ajoutes:
        nouveaux_faits_ajoutes = False
        
        for regle in regles:
            conditions = regle["conditions"]
            conclusion = regle["conclusion"]
            
            # Si la conclusion est déjà connue, on ignore cette règle
            if conclusion in base_de_faits:
                continue
            
            # Vérifier si TOUTES les conditions sont présentes dans la base de faits
            # On utilise une compréhension de liste ou la fonction all()
            conditions_remplies = True
            for cond in conditions:
                if cond not in base_de_faits:
                    conditions_remplies = False
                    break
            
            # Si la règle se déclenche
            if conditions_remplies:
                base_de_faits.add(conclusion)
                nouveaux_faits_ajoutes = True
                print(f"Règle déclenchée ! Nouveau fait déduit : {conclusion}")
                
    return list(base_de_faits)

# --- Partie 3 : Interaction ---

def peut_on_deduire(fait_cible, faits_initiaux, regles):
    print(f"\n--- Test pour cible : {fait_cible} ---")
    faits_finaux = chainage_avant(faits_initiaux, regles)
    
    if fait_cible in faits_finaux:
        print(f"OUI, '{fait_cible}' est déduit.")
        return True
    else:
        print(f"NON, le système ne peut pas conclure '{fait_cible}'.")
        return False

# --- Tests demandés dans le TP ---

if __name__ == "__main__":
    print("=== CAS 1 ===")
    cas1_faits = ["fievre", "toux"]
    resultat_1 = chainage_avant(cas1_faits, regles)
    print(f"Faits finaux Cas 1 : {resultat_1}")

    print("\n=== CAS 2 ===")
    cas2_faits = ["fievre", "toux", "douleurs_thoraciques", "essoufflement"]
    resultat_2 = chainage_avant(cas2_faits, regles)
    print(f"Faits finaux Cas 2 : {resultat_2}")

    print("\n=== CAS 3 (Interaction) ===")
    cas3_faits = ["fievre"] # Manque la toux, donc pas de grippe
    peut_on_deduire("infection_respiratoire", cas3_faits, regles)