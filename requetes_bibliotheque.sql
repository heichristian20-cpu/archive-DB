

-- Niveau 1 : une seule table 

-- 1. Livres de la catégorie Informatique parus après 2000, du plus ancien au plus récent
SELECT *
FROM livre
WHERE id_categorie = 3
  AND annee_parution > 2000
ORDER BY annee_parution, id_livre;

-- 2. Adhérents dont l'e-mail commence par m (casse ignorée)
SELECT *
FROM adherent
WHERE email ILIKE 'm%';

-- 3. Emprunts effectués en octobre 2026, triés par date
SELECT *
FROM emprunt
WHERE date_emprunt >= DATE '2026-10-01'
  AND date_emprunt <  DATE '2026-11-01'
ORDER BY date_emprunt, id_emprunt;

-- Niveau 2 : jointures 

-- 4. Exemplaires en mauvais état : code-barres, titre du livre et catégorie
SELECT e.code_barre, l.titre, c.libelle AS categorie
FROM exemplaire e
JOIN livre l      ON l.id_livre = e.id_livre
JOIN categorie c  ON c.id_categorie = l.id_categorie
WHERE e.etat = 'mauvais'
ORDER BY e.code_barre;

-- 5. Livres d'Albert Camus avec leur catégorie
SELECT l.titre, c.libelle AS categorie
FROM auteur a
JOIN ecrire w     ON w.id_auteur = a.id_auteur
JOIN livre l      ON l.id_livre = w.id_livre
JOIN categorie c  ON c.id_categorie = l.id_categorie
WHERE a.nom ILIKE 'Camus'
  AND a.prenom ILIKE 'Albert'
ORDER BY l.titre;

-- 6. Historique des emprunts de Lova Rasoanaivo, du plus récent au plus ancien
SELECT m.date_emprunt, l.titre, m.date_retour
FROM adherent a
JOIN emprunt m    ON m.id_adherent = a.id_adherent
JOIN exemplaire x ON x.id_exemplaire = m.id_exemplaire
JOIN livre l      ON l.id_livre = x.id_livre
WHERE a.nom = 'Rasoanaivo'
  AND a.prenom = 'Lova'
ORDER BY m.date_emprunt DESC, m.id_emprunt DESC;

-- 7. Filleuls d'Andrianina Rakotomalala
SELECT f.*
FROM adherent p
JOIN adherent f ON f.id_parrain = p.id_adherent
WHERE p.nom = 'Rakotomalala'
  AND p.prenom = 'Andrianina'
ORDER BY f.nom, f.prenom;

-- 8. Livres jamais empruntés (par aucun de leurs exemplaires)
SELECT l.id_livre, l.titre
FROM livre l
LEFT JOIN exemplaire x ON x.id_livre = l.id_livre
LEFT JOIN emprunt m    ON m.id_exemplaire = x.id_exemplaire
GROUP BY l.id_livre, l.titre
HAVING COUNT(m.id_emprunt) = 0
ORDER BY l.titre;

-- Niveau 3 : agrégation 

-- 9. Auteurs ayant écrit ou co-écrit au moins deux livres
SELECT a.id_auteur, a.nom, a.prenom, COUNT(*) AS nb_livres
FROM auteur a
JOIN ecrire w ON w.id_auteur = a.id_auteur
GROUP BY a.id_auteur, a.nom, a.prenom
HAVING COUNT(*) >= 2
ORDER BY nb_livres DESC, a.nom, a.prenom;

-- 10. Les cinq livres les plus empruntés, tous exemplaires confondus
SELECT l.titre, COUNT(m.id_emprunt) AS nb_emprunts
FROM livre l
JOIN exemplaire x ON x.id_livre = l.id_livre
JOIN emprunt m    ON m.id_exemplaire = x.id_exemplaire
GROUP BY l.id_livre, l.titre
ORDER BY nb_emprunts DESC, l.titre
LIMIT 5;

-- 11. Pour chaque adhérent, nombre d'emprunts rendus après la date prévue
SELECT a.id_adherent, a.nom, a.prenom,
       COUNT(m.id_emprunt) FILTER (WHERE m.date_retour > m.date_retour_prevue) AS nb_retards
FROM adherent a
LEFT JOIN emprunt m ON m.id_adherent = a.id_adherent
GROUP BY a.id_adherent, a.nom, a.prenom
ORDER BY nb_retards DESC, a.nom, a.prenom;

-- 12. Nombre de filleuls de chaque parrain
SELECT p.id_adherent, p.nom, p.prenom, COUNT(f.id_adherent) AS nb_filleuls
FROM adherent p
JOIN adherent f ON f.id_parrain = p.id_adherent
GROUP BY p.id_adherent, p.nom, p.prenom
ORDER BY nb_filleuls DESC, p.nom, p.prenom;

-- 13. Durée moyenne (en jours) des emprunts rendus, par catégorie
SELECT c.libelle AS categorie,
       ROUND(AVG(m.date_retour - m.date_emprunt)::numeric, 1) AS duree_moyenne
FROM emprunt m
JOIN exemplaire x ON x.id_exemplaire = m.id_exemplaire
JOIN livre l      ON l.id_livre = x.id_livre
JOIN categorie c  ON c.id_categorie = l.id_categorie
WHERE m.date_retour IS NOT NULL
GROUP BY c.id_categorie, c.libelle
ORDER BY c.libelle;

-- Niveau 4 : synthèse 

-- 14. Adhérents ayant actuellement plus d'un emprunt en cours
SELECT a.id_adherent, a.nom, a.prenom, COUNT(*) AS nb_en_cours
FROM emprunt m
JOIN adherent a ON a.id_adherent = m.id_adherent
WHERE m.date_retour IS NULL
GROUP BY a.id_adherent, a.nom, a.prenom
HAVING COUNT(*) > 1
ORDER BY nb_en_cours DESC, a.nom, a.prenom;

-- 15. Par catégorie : nombre de livres, d'exemplaires et d'emprunts
SELECT c.libelle AS categorie,
       COUNT(DISTINCT l.id_livre)      AS nb_livres,
       COUNT(DISTINCT x.id_exemplaire) AS nb_exemplaires,
       COUNT(m.id_emprunt)             AS nb_emprunts
FROM categorie c
LEFT JOIN livre l      ON l.id_categorie = c.id_categorie
LEFT JOIN exemplaire x ON x.id_livre = l.id_livre
LEFT JOIN emprunt m    ON m.id_exemplaire = x.id_exemplaire
GROUP BY c.id_categorie, c.libelle
ORDER BY c.libelle;
