package com.myorg.tracemed.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@AllArgsConstructor
@NoArgsConstructor
public class CreateColisRequest {
    private String identifiantColis;
    private Long lotId;
    private Long organisationId; // Optionnel : si l'utilisateur n'a pas d'organisation
}
