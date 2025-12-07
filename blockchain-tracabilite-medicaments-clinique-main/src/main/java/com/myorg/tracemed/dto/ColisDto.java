package com.myorg.tracemed.dto;

import com.myorg.tracemed.entity.StatutColis;
import lombok.*;

import java.time.Instant;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ColisDto {
    private Long id;
    private String identifiantColis;
    private Instant dateEmballage;
    private StatutColis statut;
    private LotInfo lot;
    private OrganisationInfo proprietaireActuel;

    @Getter
    @Setter
    @NoArgsConstructor
    @AllArgsConstructor
    @Builder
    public static class LotInfo {
        private Long id;
        private String numeroLot;
        private MedicamentInfo medicament;
    }

    @Getter
    @Setter
    @NoArgsConstructor
    @AllArgsConstructor
    @Builder
    public static class MedicamentInfo {
        private Long id;
        private String nom;
        private String codeGTIN;
    }

    @Getter
    @Setter
    @NoArgsConstructor
    @AllArgsConstructor
    @Builder
    public static class OrganisationInfo {
        private Long id;
        private String nom;
        private String typeOrganisation;
    }
}
