-- ============================================================
-- Naftal GMAO — Schéma complet MySQL (XAMPP / phpMyAdmin)
-- Base de données : naftal_gmao
-- Interclassement  : utf8mb4_unicode_ci
-- ============================================================

CREATE DATABASE IF NOT EXISTS `naftal_gmao`
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE `naftal_gmao`;

-- ------------------------------------------------------------
-- 1. Table des 8 rôles métiers
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `roles` (
  `id` TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `code` VARCHAR(32) NOT NULL,
  `libelle` VARCHAR(100) NOT NULL,
  `description` VARCHAR(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_roles_code` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- 2. Table des stations-service (14 stations District Tlemcen)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `stations` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `code` VARCHAR(16) NOT NULL,
  `nom` VARCHAR(120) NOT NULL,
  `district` VARCHAR(80) NOT NULL DEFAULT 'Tlemcen',
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_stations_code` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- 3. Table des services de maintenance
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `services_maintenance` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `nom` VARCHAR(150) NOT NULL,
  `description` VARCHAR(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_services_maintenance_nom` (`nom`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- 4. Table des utilisateurs (liée à roles via role_id)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `users` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `matricule` VARCHAR(20) NOT NULL,
  `nom_complet` VARCHAR(120) NOT NULL,
  `email` VARCHAR(150) NOT NULL,
  `telephone` VARCHAR(30) DEFAULT NULL,
  `password_hash` VARCHAR(255) NOT NULL,
  `role_id` TINYINT UNSIGNED NOT NULL,
  `station_id` INT UNSIGNED DEFAULT NULL,
  `service_maintenance_id` INT UNSIGNED DEFAULT NULL,
  `unite_label` VARCHAR(150) DEFAULT NULL,
  `specialite` VARCHAR(100) DEFAULT NULL,
  `is_active` TINYINT(1) NOT NULL DEFAULT 1,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_users_email` (`email`),
  UNIQUE KEY `uq_users_matricule` (`matricule`),
  KEY `idx_users_role` (`role_id`),
  KEY `idx_users_station` (`station_id`),
  KEY `idx_users_service` (`service_maintenance_id`),
  CONSTRAINT `fk_users_role` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT `fk_users_station` FOREIGN KEY (`station_id`) REFERENCES `stations` (`id`)
    ON UPDATE CASCADE ON DELETE SET NULL,
  CONSTRAINT `fk_users_service` FOREIGN KEY (`service_maintenance_id`) REFERENCES `services_maintenance` (`id`)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- 5. Table des jetons d'authentification (hash SHA-256)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `auth_tokens` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` INT UNSIGNED NOT NULL,
  `token_hash` CHAR(64) NOT NULL,
  `expires_at` DATETIME NOT NULL,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_auth_tokens_hash` (`token_hash`),
  KEY `idx_auth_tokens_user` (`user_id`),
  KEY `idx_auth_tokens_expires` (`expires_at`),
  CONSTRAINT `fk_auth_tokens_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- 6. Table des biens / équipements (station_id nullable)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `biens` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `code` VARCHAR(50) NOT NULL,
  `nom` VARCHAR(150) NOT NULL,
  `station_id` INT UNSIGNED DEFAULT NULL,
  `zone` VARCHAR(120) NOT NULL DEFAULT 'Piste',
  `categorie` VARCHAR(80) NOT NULL DEFAULT 'Équipement',
  `statut` ENUM('Opérationnel', 'En maintenance', 'À l’arrêt') NOT NULL DEFAULT 'Opérationnel',
  `derniere_intervention` VARCHAR(32) NOT NULL DEFAULT '—',
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_biens_code` (`code`),
  KEY `idx_biens_station` (`station_id`),
  CONSTRAINT `fk_biens_station` FOREIGN KEY (`station_id`) REFERENCES `stations` (`id`)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- 7. Table des types de pannes (+ option « Autre »)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `types_pannes` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `nom` VARCHAR(120) NOT NULL,
  `is_autre` TINYINT(1) NOT NULL DEFAULT 0,
  `actif` TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_types_pannes_nom` (`nom`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- 8. Table des pannes
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `pannes` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `station_id` INT UNSIGNED NOT NULL,
  `bien_id` INT UNSIGNED DEFAULT NULL,
  `type_panne_id` INT UNSIGNED NOT NULL,
  `panne_autre` VARCHAR(255) DEFAULT NULL,
  `description` TEXT NOT NULL,
  `arret_securite` TINYINT(1) NOT NULL DEFAULT 0,
  `declaree_par` INT UNSIGNED NOT NULL,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_pannes_station` (`station_id`),
  KEY `idx_pannes_bien` (`bien_id`),
  KEY `idx_pannes_type` (`type_panne_id`),
  KEY `idx_pannes_declaree_par` (`declaree_par`),
  CONSTRAINT `fk_pannes_station` FOREIGN KEY (`station_id`) REFERENCES `stations` (`id`)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT `fk_pannes_bien` FOREIGN KEY (`bien_id`) REFERENCES `biens` (`id`)
    ON UPDATE CASCADE ON DELETE SET NULL,
  CONSTRAINT `fk_pannes_type` FOREIGN KEY (`type_panne_id`) REFERENCES `types_pannes` (`id`)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT `fk_pannes_user` FOREIGN KEY (`declaree_par`) REFERENCES `users` (`id`)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- 9. Table des demandes d'intervention (1:1 avec pannes, UNIQUE panne_id)
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `demandes_intervention` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `reference` VARCHAR(32) NOT NULL,
  `panne_id` INT UNSIGNED NOT NULL,
  `demandeur_id` INT UNSIGNED NOT NULL,
  `urgence` ENUM('Critique', 'Haute', 'Normale') NOT NULL DEFAULT 'Normale',
  `statut` ENUM(
    'en_attente_district',
    'refusee_district',
    'validee_district',
    'rejetee_tech',
    'transmise_maintenance',
    'en_cours_maintenance',
    'fin_a_valider',
    'cloturee'
  ) NOT NULL DEFAULT 'en_attente_district',
  `service_maintenance_id` INT UNSIGNED DEFAULT NULL,
  `motif_refus` TEXT DEFAULT NULL,
  `diagnostic_preliminaire` TEXT DEFAULT NULL,
  `pieces_prevues` TEXT DEFAULT NULL,
  `validee_district_par` INT UNSIGNED DEFAULT NULL,
  `orientee_tech_par` INT UNSIGNED DEFAULT NULL,
  `cloturee_centre_par` INT UNSIGNED DEFAULT NULL,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_demande_reference` (`reference`),
  UNIQUE KEY `uq_demande_panne` (`panne_id`),
  KEY `idx_demandes_statut` (`statut`),
  KEY `idx_demandes_urgence` (`urgence`),
  KEY `idx_demandes_demandeur` (`demandeur_id`),
  KEY `idx_demandes_service` (`service_maintenance_id`),
  CONSTRAINT `fk_demandes_panne` FOREIGN KEY (`panne_id`) REFERENCES `pannes` (`id`)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT `fk_demandes_demandeur` FOREIGN KEY (`demandeur_id`) REFERENCES `users` (`id`)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT `fk_demandes_service` FOREIGN KEY (`service_maintenance_id`) REFERENCES `services_maintenance` (`id`)
    ON UPDATE CASCADE ON DELETE SET NULL,
  CONSTRAINT `fk_demandes_district_user` FOREIGN KEY (`validee_district_par`) REFERENCES `users` (`id`)
    ON UPDATE CASCADE ON DELETE SET NULL,
  CONSTRAINT `fk_demandes_tech_user` FOREIGN KEY (`orientee_tech_par`) REFERENCES `users` (`id`)
    ON UPDATE CASCADE ON DELETE SET NULL,
  CONSTRAINT `fk_demandes_centre_user` FOREIGN KEY (`cloturee_centre_par`) REFERENCES `users` (`id`)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- 10. Table des interventions
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `interventions` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `reference` VARCHAR(32) NOT NULL,
  `demande_id` INT UNSIGNED NOT NULL,
  `service_maintenance_id` INT UNSIGNED DEFAULT NULL,
  `statut` ENUM('planifiee', 'en_cours', 'terminee', 'cloturee') NOT NULL DEFAULT 'planifiee',
  `avancement_label` VARCHAR(80) NOT NULL DEFAULT 'Démarrée (25%)',
  `date_debut` VARCHAR(40) DEFAULT NULL,
  `date_fin` VARCHAR(40) DEFAULT NULL,
  `travaux_effectues` TEXT DEFAULT NULL,
  `planifiee_par` INT UNSIGNED DEFAULT NULL,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_interventions_reference` (`reference`),
  UNIQUE KEY `uq_interventions_demande` (`demande_id`),
  KEY `idx_interventions_statut` (`statut`),
  CONSTRAINT `fk_interventions_demande` FOREIGN KEY (`demande_id`) REFERENCES `demandes_intervention` (`id`)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT `fk_interventions_service` FOREIGN KEY (`service_maintenance_id`) REFERENCES `services_maintenance` (`id`)
    ON UPDATE CASCADE ON DELETE SET NULL,
  CONSTRAINT `fk_interventions_planifiee_par` FOREIGN KEY (`planifiee_par`) REFERENCES `users` (`id`)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- 11. Table pivot N:N intervention_intervenant
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `intervention_intervenant` (
  `intervention_id` INT UNSIGNED NOT NULL,
  `intervenant_id` INT UNSIGNED NOT NULL,
  `assigned_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`intervention_id`, `intervenant_id`),
  KEY `idx_ii_intervenant` (`intervenant_id`),
  CONSTRAINT `fk_ii_intervention` FOREIGN KEY (`intervention_id`) REFERENCES `interventions` (`id`)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT `fk_ii_intervenant` FOREIGN KEY (`intervenant_id`) REFERENCES `users` (`id`)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- 12. Table des historiques / journal d'audit
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `historiques` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `demande_id` INT UNSIGNED DEFAULT NULL,
  `intervention_id` INT UNSIGNED DEFAULT NULL,
  `user_id` INT UNSIGNED DEFAULT NULL,
  `acteur_nom` VARCHAR(120) NOT NULL,
  `role_label` VARCHAR(100) NOT NULL,
  `action` VARCHAR(120) NOT NULL,
  `cible` VARCHAR(80) NOT NULL,
  `ancien_statut` VARCHAR(40) DEFAULT NULL,
  `nouveau_statut` VARCHAR(40) DEFAULT NULL,
  `details` TEXT NOT NULL,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_hist_demande` (`demande_id`),
  KEY `idx_hist_intervention` (`intervention_id`),
  KEY `idx_hist_user` (`user_id`),
  KEY `idx_hist_created` (`created_at`),
  CONSTRAINT `fk_hist_demande` FOREIGN KEY (`demande_id`) REFERENCES `demandes_intervention` (`id`)
    ON UPDATE CASCADE ON DELETE SET NULL,
  CONSTRAINT `fk_hist_intervention` FOREIGN KEY (`intervention_id`) REFERENCES `interventions` (`id`)
    ON UPDATE CASCADE ON DELETE SET NULL,
  CONSTRAINT `fk_hist_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- 13. Table des permis de travail HSE
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `permis_travail` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `reference` VARCHAR(32) NOT NULL,
  `demande_id` INT UNSIGNED NOT NULL,
  `intervention_id` INT UNSIGNED DEFAULT NULL,
  `station_id` INT UNSIGNED NOT NULL,
  `equipement` VARCHAR(150) NOT NULL,
  `risque_label` VARCHAR(80) NOT NULL,
  `risque_resume` VARCHAR(255) NOT NULL,
  `equipe_label` VARCHAR(150) NOT NULL,
  `statut` ENUM('a_verifier', 'valide', 'refuse') NOT NULL DEFAULT 'a_verifier',
  `docs_joints` TINYINT UNSIGNED NOT NULL DEFAULT 0,
  `docs_total` TINYINT UNSIGNED NOT NULL DEFAULT 3,
  `checklist_json` JSON NOT NULL,
  `observations` TEXT DEFAULT NULL,
  `valide_par` INT UNSIGNED DEFAULT NULL,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_permis_reference` (`reference`),
  KEY `idx_permis_demande` (`demande_id`),
  KEY `idx_permis_intervention` (`intervention_id`),
  KEY `idx_permis_statut` (`statut`),
  CONSTRAINT `fk_permis_demande` FOREIGN KEY (`demande_id`) REFERENCES `demandes_intervention` (`id`)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT `fk_permis_intervention` FOREIGN KEY (`intervention_id`) REFERENCES `interventions` (`id`)
    ON UPDATE CASCADE ON DELETE SET NULL,
  CONSTRAINT `fk_permis_station` FOREIGN KEY (`station_id`) REFERENCES `stations` (`id`)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT `fk_permis_user` FOREIGN KEY (`valide_par`) REFERENCES `users` (`id`)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- 14. Table des rapports d'intervention
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `rapports_intervention` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `intervention_id` INT UNSIGNED NOT NULL,
  `code_rapport` VARCHAR(50) NOT NULL,
  `date_debut` VARCHAR(40) DEFAULT NULL,
  `date_fin` VARCHAR(40) DEFAULT NULL,
  `travaux_effectues` TEXT NOT NULL,
  `auteur_id` INT UNSIGNED NOT NULL,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_rapport_intervention` (`intervention_id`),
  UNIQUE KEY `uq_rapport_code` (`code_rapport`),
  CONSTRAINT `fk_rapport_intervention` FOREIGN KEY (`intervention_id`) REFERENCES `interventions` (`id`)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT `fk_rapport_auteur` FOREIGN KEY (`auteur_id`) REFERENCES `users` (`id`)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- 15. Table des pièces de rechange
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `pieces_rechange` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `reference` VARCHAR(40) NOT NULL,
  `nom` VARCHAR(160) NOT NULL,
  `categorie` VARCHAR(100) NOT NULL,
  `stock` INT NOT NULL DEFAULT 0,
  `stock_min` INT NOT NULL DEFAULT 1,
  `unite` VARCHAR(32) NOT NULL DEFAULT 'pièce',
  `emplacement` VARCHAR(120) NOT NULL DEFAULT 'Magasin Tlemcen',
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_pieces_reference` (`reference`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- 16. Table des utilisations de pièces par intervention
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `utilisations_pieces` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `intervention_id` INT UNSIGNED NOT NULL,
  `piece_id` INT UNSIGNED NOT NULL,
  `quantite` INT UNSIGNED NOT NULL DEFAULT 1,
  `note` VARCHAR(255) DEFAULT NULL,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_up_intervention` (`intervention_id`),
  KEY `idx_up_piece` (`piece_id`),
  CONSTRAINT `fk_up_intervention` FOREIGN KEY (`intervention_id`) REFERENCES `interventions` (`id`)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT `fk_up_piece` FOREIGN KEY (`piece_id`) REFERENCES `pieces_rechange` (`id`)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- DONNÉES DE RÉFÉRENCE (SANS PANNES NI MOTS DE PASSE EN CLAIR)
-- ============================================================

-- Les 8 rôles métiers
INSERT IGNORE INTO `roles` (`code`, `libelle`, `description`) VALUES
  ('admin', 'Administrateur', 'Gestion des utilisateurs, rôles, biens et journaux'),
  ('demandeur', 'Demandeur (Tlemcen)', 'Déclaration et suivi des pannes station-service'),
  ('district', 'Responsable District', 'Validation ou refus motivé des demandes du district'),
  ('centre', 'Responsable Centre', 'Supervision, contrôle des rapports et clôture'),
  ('hse', 'Responsable HSE', 'Vérification et décision sur les permis de travail'),
  ('departement_tech', 'Département Technique', 'Instruction technique et orientation vers maintenance'),
  ('maintenance', 'Service Maintenance', 'Diagnostic, planification, pièces et affectation'),
  ('intervenant', 'Intervenant Technique', 'Réalisation terrain, avancement et rapport');

-- Les 14 stations du District Tlemcen (liste exacte fournie)
INSERT IGNORE INTO `stations` (`code`, `nom`, `district`) VALUES
  ('R1320', 'GD MAGHNIA', 'Tlemcen'),
  ('R1322', 'GD OULED MIMOUNE', 'Tlemcen'),
  ('R1323', 'GD MARSAT BEN M''HIDI', 'Tlemcen'),
  ('R1324', 'GD NEDROMA', 'Tlemcen'),
  ('R1325', 'GD SOUAHLIA', 'Tlemcen'),
  ('R1327', 'GD BAB EL ASSA', 'Tlemcen'),
  ('R1329', 'GD SABRA', 'Tlemcen'),
  ('R1330', 'GD BENSEKRANE', 'Tlemcen'),
  ('R1331', 'GD EL ARICHA', 'Tlemcen'),
  ('R1332', 'GD SIDI EL DJILLALI', 'Tlemcen'),
  ('R1333', 'GD HONAINE', 'Tlemcen'),
  ('R1334', 'GD KOUDIA', 'Tlemcen'),
  ('R1335', 'GD REMCHI', 'Tlemcen'),
  ('R1336', 'GD ZIANIDE', 'Tlemcen');

-- Services de maintenance existants dans l'application
INSERT IGNORE INTO `services_maintenance` (`nom`, `description`) VALUES
  ('Service Maintenance Électromécanique Tlemcen', 'Interventions électromécaniques générales'),
  ('Service Maintenance GPL & Pression', 'Équipements GPL, pompes et organes sous pression'),
  ('Service Maintenance Électrique & Automatisme', 'TGBT, automates et affichages électroniques');

-- Types de pannes fréquentes en station-service et option Autre.
-- INSERT IGNORE permet de rejouer ce seed sans créer de doublons.
INSERT IGNORE INTO `types_pannes` (`nom`, `is_autre`, `actif`) VALUES
  ('Panne de pompe à carburant', 0, 1),
  ('Fuite de carburant', 0, 1),
  ('Panne de moteur électrique', 0, 1),
  ('Panne de compresseur', 0, 1),
  ('Panne de groupe électrogène', 0, 1),
  ('Panne de tableau électrique', 0, 1),
  ('Court-circuit électrique', 0, 1),
  ('Coupure d’alimentation électrique', 0, 1),
  ('Problème de disjoncteur', 0, 1),
  ('Panne d’éclairage', 0, 1),
  ('Fuite d’eau', 0, 1),
  ('Panne de canalisation', 0, 1),
  ('Panne de vanne', 0, 1),
  ('Panne de robinet', 0, 1),
  ('Panne de système hydraulique', 0, 1),
  ('Panne de jauge électronique', 0, 1),
  ('Défaut de mesure de niveau', 0, 1),
  ('Problème de compteur', 0, 1),
  ('Panne de système de distribution', 0, 1),
  ('Panne de système de sécurité', 0, 1),
  ('Défaillance d’extincteur', 0, 1),
  ('Panne de détection incendie', 0, 1),
  ('Panne de climatisation', 0, 1),
  ('Panne de ventilation', 0, 1),
  ('Panne de réfrigération', 0, 1),
  ('Défaillance de porte automatique', 0, 1),
  ('Panne de système informatique', 0, 1),
  ('Problème de réseau et communication', 0, 1),
  ('Défaillance mécanique', 0, 1),
  ('Corrosion ou détérioration d’équipement', 0, 1),
  ('Autre', 1, 1);

-- Les anciens types génériques sont conservés pour les pannes historiques,
-- mais ne sont plus proposés à la création de nouvelles déclarations.
UPDATE `types_pannes`
SET `actif` = 0
WHERE `nom` IN ('Mécanique', 'Électrique', 'Hydraulique / Fuite', 'Métrologie / Jauge')
  AND `is_autre` = 0;

-- Biens / équipements existants (rattachés par défaut à R1320 GD MAGHNIA)
INSERT IGNORE INTO `biens` (`code`, `nom`, `station_id`, `zone`, `categorie`, `statut`, `derniere_intervention`)
SELECT b.code, b.nom, s.id, b.zone, b.categorie, 'Opérationnel', '—'
FROM `stations` s
CROSS JOIN (
  SELECT 'EQ-R1320-GPL02' AS code, 'Distributeur GPL #2' AS nom, 'Piste GPL' AS zone, 'Distribution' AS categorie
  UNION ALL SELECT 'EQ-R1320-GO04', 'Pompe Gasoil #4', 'Piste PL', 'Distribution'
  UNION ALL SELECT 'EQ-R1320-CUV01', 'Cuve Enterrée C1 (30 m3)', 'Stockage', 'Cuverie'
  UNION ALL SELECT 'EQ-R1320-SP01', 'Pompe Sans Plomb #1', 'Piste VL', 'Distribution'
  UNION ALL SELECT 'EQ-R1320-CMP01', 'Compresseur d''air', 'Piste gonflage PL', 'Utilités'
  UNION ALL SELECT 'EQ-R1320-GE01', 'Groupe Électrogène', 'Local technique', 'Énergie'
) b
WHERE s.code = 'R1320';

-- Pièces de rechange existantes (Magasin Tlemcen)
INSERT IGNORE INTO `pieces_rechange` (`reference`, `nom`, `categorie`, `stock`, `stock_min`, `unite`, `emplacement`) VALUES
  ('PR-GPL-012', 'Régulateur de pression GPL 12 bar', 'GPL & Pression', 4, 2, 'pièce', 'Magasin Tlemcen · A-12'),
  ('PR-JNT-044', 'Jeu de joints toriques Viton', 'Étanchéité', 18, 6, 'jeu', 'Magasin Tlemcen · B-03'),
  ('PR-CMP-108', 'Kit joints culasse compresseur', 'Utilités', 2, 3, 'kit', 'Magasin Tlemcen · C-07'),
  ('PR-LUB-100', 'Huile compresseur ISO VG 100', 'Lubrifiants', 24, 10, 'litre', 'Magasin Tlemcen · D-01'),
  ('PR-CUV-021', 'Joint d''étanchéité bride C1', 'Cuverie', 5, 2, 'pièce', 'Magasin Tlemcen · B-11'),
  ('PR-ELC-089', 'Carte afficheur volucompteur', 'Électronique', 1, 2, 'pièce', 'Magasin Tlemcen · E-04');
