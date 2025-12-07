package com.myorg.tracemed.service;

import com.myorg.tracemed.dto.ColisDto;
import com.myorg.tracemed.dto.CreateColisRequest;
import com.myorg.tracemed.entity.*;
import com.myorg.tracemed.repository.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.List;
import java.util.stream.Collectors;

@Service
public class ColisService {

    private final ColisPhysiqueRepository colisRepo;
    private final UtilisateurRepository utilisateurRepo;
    private final OrganisationRepository organisationRepo;
    private final LotRepository lotRepo;
    private final EvenementService evenementService;

    public ColisService(
            ColisPhysiqueRepository colisRepo,
            UtilisateurRepository utilisateurRepo,
            OrganisationRepository organisationRepo,
            LotRepository lotRepo,
            EvenementService evenementService
    ) {
        this.colisRepo = colisRepo;
        this.utilisateurRepo = utilisateurRepo;
        this.organisationRepo = organisationRepo;
        this.lotRepo = lotRepo;
        this.evenementService = evenementService;
    }

    public List<ColisPhysique> getAllColis() {
        return colisRepo.findAll();
    }

    public List<ColisDto> getAllColisDto() {
        return colisRepo.findAll().stream().map(this::toDto).collect(Collectors.toList());
    }

    private ColisDto toDto(ColisPhysique colis) {
        ColisDto.ColisDtoBuilder builder = ColisDto.builder()
                .id(colis.getId())
                .identifiantColis(colis.getIdentifiantColis())
                .dateEmballage(colis.getDateEmballage())
                .statut(colis.getStatut());

        if (colis.getLot() != null) {
            ColisDto.LotInfo.LotInfoBuilder lotBuilder = ColisDto.LotInfo.builder()
                    .id(colis.getLot().getId())
                    .numeroLot(colis.getLot().getNumeroLot());

            if (colis.getLot().getMedicament() != null) {
                lotBuilder.medicament(ColisDto.MedicamentInfo.builder()
                        .id(colis.getLot().getMedicament().getId())
                        .nom(colis.getLot().getMedicament().getNom())
                        .codeGTIN(colis.getLot().getMedicament().getCodeGTIN())
                        .build());
            }

            builder.lot(lotBuilder.build());
        }

        if (colis.getProprietaireActuel() != null) {
            builder.proprietaireActuel(ColisDto.OrganisationInfo.builder()
                    .id(colis.getProprietaireActuel().getId())
                    .nom(colis.getProprietaireActuel().getNom())
                    .typeOrganisation(colis.getProprietaireActuel().getTypeOrganisation())
                    .build());
        }

        return builder.build();
    }

    public ColisPhysique getColisByIdentifiant(String identifiant) {
        return colisRepo.findByIdentifiantColis(identifiant)
                .orElseThrow(() -> new RuntimeException("Colis introuvable: " + identifiant));
    }

    @Transactional
    public ColisPhysique enregistrerReception(String identifiantColis, String username) {

        // 1) retrouver l'utilisateur
        Utilisateur user = utilisateurRepo.findByUsername(username)
                .orElseThrow(() -> new RuntimeException("Utilisateur introuvable"));

        Organisation org = user.getOrganisation();

        // 2) chercher colis existant (ou créer)
        ColisPhysique colis = colisRepo.findByIdentifiantColis(identifiantColis)
                .orElseGet(() -> {
                    ColisPhysique newColis = ColisPhysique.builder()
                            .identifiantColis(identifiantColis)
                            .dateEmballage(Instant.now())
                            .statut(StatutColis.CREE)
                            .proprietaireActuel(org)
                            .build();
                    return colisRepo.save(newColis);
                });

        // 3) mettre à jour le statut + propriétaire
        colis.setStatut(StatutColis.STOCKE);
        colis.setProprietaireActuel(org);
        colisRepo.save(colis);

        // 4) créer un événement - déléguer à EvenementService (hash + tx + sauvegarde)
        EvenementColis event = EvenementColis.builder()
                .colisPhysique(colis)
                .realisePar(user)
                .realiseParOrganisation(org)
                .typeEvenement(TypeEvenement.RECU)
                .sousType("RECEPTION_PHARMACIE")
                .detailsJson("{\"action\":\"reception\"}")
                // ne PAS définir numeroSequence ni dateEnregistrement : EvenementService gère ça
                .build();

        evenementService.createEventWithTx(event);

        return colis;
    }

    @Transactional
    public ColisPhysique createColis(CreateColisRequest request, String username) {
        // Validation de la requête
        if (request.getIdentifiantColis() == null || request.getIdentifiantColis().trim().isEmpty()) {
            throw new RuntimeException("L'identifiant du colis est requis");
        }

        // Vérifier que l'identifiant n'existe pas déjà
        if (colisRepo.findByIdentifiantColis(request.getIdentifiantColis().trim()).isPresent()) {
            throw new RuntimeException("Un colis avec cet identifiant existe déjà: " + request.getIdentifiantColis());
        }

        // Récupérer l'utilisateur et son organisation
        Utilisateur user = utilisateurRepo.findByUsername(username)
                .orElseThrow(() -> new RuntimeException("Utilisateur introuvable: " + username));

        Organisation org = user.getOrganisation();
        
        // Si l'utilisateur n'a pas d'organisation, utiliser celle fournie dans la requête
        if (org == null) {
            if (request.getOrganisationId() != null) {
                org = organisationRepo.findById(request.getOrganisationId())
                        .orElseThrow(() -> new RuntimeException("Organisation introuvable avec l'id: " + request.getOrganisationId()));
            } else {
                throw new RuntimeException("L'utilisateur doit être associé à une organisation. Veuillez sélectionner une organisation.");
            }
        }

        // Récupérer le lot si spécifié
        Lot lot = null;
        if (request.getLotId() != null) {
            lot = lotRepo.findById(request.getLotId())
                    .orElseThrow(() -> new RuntimeException("Lot introuvable avec l'id: " + request.getLotId()));
        }

        // Créer le colis
        ColisPhysique colis = ColisPhysique.builder()
                .identifiantColis(request.getIdentifiantColis().trim())
                .dateEmballage(Instant.now())
                .statut(StatutColis.CREE)
                .lot(lot)
                .proprietaireActuel(org)
                .build();

        colis = colisRepo.save(colis);

        // Créer un événement de création
        try {
            EvenementColis event = EvenementColis.builder()
                    .colisPhysique(colis)
                    .realisePar(user)
                    .realiseParOrganisation(org)
                    .typeEvenement(TypeEvenement.AUTRE)
                    .sousType("CREATION_COLIS")
                    .detailsJson("{\"action\":\"creation\",\"identifiant\":\"" + request.getIdentifiantColis() + "\"}")
                    .build();

            evenementService.createEventWithTx(event);
        } catch (Exception e) {
            // Si la création de l'événement échoue, on continue quand même
            // Le colis est déjà créé
            System.err.println("Erreur lors de la création de l'événement: " + e.getMessage());
        }

        return colis;
    }
}
