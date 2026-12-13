"""
Génère les données FICTIVES du projet (seeds dbt).

Aucune donnée réelle : clients, contrats et échéances sont tirés au hasard
avec une graine fixe, pour que le résultat soit reproductible.

Usage : python scripts/generer_donnees.py
"""
import csv
import random
from datetime import date, timedelta
from pathlib import Path

random.seed(2026)
SEEDS = Path(__file__).resolve().parent.parent / "seeds"
SEEDS.mkdir(exist_ok=True)

NB_CLIENTS = 1500
DEBUT, FIN = date(2024, 1, 1), date(2026, 11, 30)

PRODUITS = [
    # code, libellé, famille, taux min, taux max, durée min, durée max, montant min, montant max
    ("PP",  "Prêt personnel",               "Amortissable", 3.5, 7.9, 12, 84, 2000, 40000),
    ("AUTO", "Crédit auto",                 "Amortissable", 2.9, 6.5, 24, 72, 5000, 45000),
    ("TRAV", "Prêt travaux",                "Amortissable", 3.2, 6.9, 12, 120, 3000, 60000),
    ("LOA", "Location avec option d'achat", "Location",     3.9, 7.5, 24, 60, 8000, 50000),
    ("REV", "Crédit renouvelable",          "Renouvelable", 9.9, 21.0, 12, 36, 500, 6000),
]
CANAUX = [("AGENCE", 0.45), ("WEB", 0.30), ("PARTENAIRE", 0.20), ("TELEPHONE", 0.05)]
AGENCES = [
    ("AG01", "Paris Centre", "Île-de-France"), ("AG02", "Lyon Part-Dieu", "Auvergne-Rhône-Alpes"),
    ("AG03", "Lille Europe", "Hauts-de-France"), ("AG04", "Marseille Prado", "Provence-Alpes-Côte d'Azur"),
    ("AG05", "Bordeaux Mériadeck", "Nouvelle-Aquitaine"), ("AG06", "Nantes Commerce", "Pays de la Loire"),
    ("AG07", "Toulouse Capitole", "Occitanie"), ("AG08", "Strasbourg Kléber", "Grand Est"),
]
CSP = ["Cadre", "Employé", "Profession intermédiaire", "Ouvrier", "Indépendant", "Retraité"]


def tirage_pondere(options):
    r, cumul = random.random(), 0
    for valeur, poids in options:
        cumul += poids
        if r <= cumul:
            return valeur
    return options[-1][0]


def mensualite(capital, taux_annuel, duree):
    t = taux_annuel / 100 / 12
    return round(capital * t / (1 - (1 + t) ** -duree), 2)


def ajouter_mois(d, n):
    m = d.month - 1 + n
    y = d.year + m // 12
    return date(y, m % 12 + 1, min(d.day, 28))


def ecrire(nom, entetes, lignes):
    with open(SEEDS / f"{nom}.csv", "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(entetes)
        w.writerows(lignes)
    print(f"{nom}.csv : {len(lignes)} lignes")


# ── Référentiels ──────────────────────────────────────────────────────────
ecrire("raw_produits", ["code_produit", "libelle_produit", "famille_produit"],
       [p[:3] for p in PRODUITS])
ecrire("raw_agences", ["code_agence", "libelle_agence", "region"], AGENCES)

# ── Clients ───────────────────────────────────────────────────────────────
clients = []
for i in range(1, NB_CLIENTS + 1):
    naissance = date(random.randint(1950, 2004), random.randint(1, 12), random.randint(1, 28))
    revenu = int(random.lognormvariate(7.75, 0.35) // 10 * 10)
    entree = DEBUT - timedelta(days=random.randint(0, 3650))
    clients.append([f"CLI{i:05d}", naissance.isoformat(), random.choice(CSP), revenu,
                    random.choice(AGENCES)[0], entree.isoformat()])
# Quelques défauts de qualité volontaires, que la couche staging doit traiter
clients[10][3] = ""            # revenu manquant
clients[20][2] = " cadre "     # CSP mal saisie
clients.append(clients[30][:])  # doublon exact
ecrire("raw_clients", ["id_client", "date_naissance", "csp", "revenu_mensuel_net",
                       "code_agence", "date_entree_relation"], clients)

# ── Contrats et échéances ─────────────────────────────────────────────────
contrats, echeances = [], []
nb_jours = (FIN - DEBUT).days
for i in range(1, 3001):
    client = random.choice(clients[:NB_CLIENTS])
    code, _, _, tmin, tmax, dmin, dmax, mmin, mmax = random.choice(PRODUITS)
    date_signature = DEBUT + timedelta(days=random.randint(0, nb_jours - 35))
    montant = round(random.uniform(mmin, mmax) / 100) * 100
    taux = round(random.uniform(tmin, tmax), 2)
    duree = random.randrange(dmin, dmax + 1, 12) if code != "REV" else 36
    canal = tirage_pondere(CANAUX)
    revenu = int(client[3]) if client[3] else 2300
    # Risque plus élevé pour le renouvelable et les forts taux d'effort
    mens = mensualite(montant, taux, duree)
    effort = mens / max(revenu, 800)
    proba_incident = 0.03 + (0.06 if code == "REV" else 0) + (0.08 if effort > 0.33 else 0)
    id_contrat = f"CTR{i:06d}"
    contrats.append([id_contrat, client[0], code, canal, client[4], date_signature.isoformat(),
                     montant, taux, duree])

    incident = random.random() < proba_incident
    debut_incident = random.randint(3, max(4, duree - 1)) if incident else None
    capital_restant = montant
    for n in range(1, duree + 1):
        date_ech = ajouter_mois(date_signature, n)
        if date_ech > FIN:
            break
        interets = round(capital_restant * taux / 100 / 12, 2)
        principal = round(min(mens - interets, capital_restant), 2)
        capital_restant = round(capital_restant - principal, 2)
        if incident and n >= debut_incident:
            retard = min(30 * (n - debut_incident + 1) + random.randint(0, 9), 360)
            date_paiement = "" if retard > 90 else (date_ech + timedelta(days=retard)).isoformat()
        else:
            retard = random.choice([0] * 18 + [random.randint(1, 12)])
            date_paiement = (date_ech + timedelta(days=retard)).isoformat()
        echeances.append([id_contrat, n, date_ech.isoformat(), round(principal + interets, 2),
                          principal, interets, capital_restant, date_paiement])

ecrire("raw_contrats", ["id_contrat", "id_client", "code_produit", "canal", "code_agence",
                        "date_signature", "montant_finance", "taux_nominal", "duree_mois"], contrats)
ecrire("raw_echeances", ["id_contrat", "num_echeance", "date_echeance", "montant_echeance",
                         "part_capital", "part_interets", "capital_restant_du", "date_paiement"],
       echeances)
