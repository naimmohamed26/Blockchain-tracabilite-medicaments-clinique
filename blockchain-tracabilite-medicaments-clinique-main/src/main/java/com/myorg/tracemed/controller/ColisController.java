package com.myorg.tracemed.controller;

import com.myorg.tracemed.dto.ColisDto;
import com.myorg.tracemed.dto.CreateColisRequest;
import com.myorg.tracemed.entity.ColisPhysique;
import com.myorg.tracemed.service.ColisService;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/colis")
public class ColisController {

    private final ColisService colisService;

    public ColisController(ColisService colisService) {
        this.colisService = colisService;
    }

    @GetMapping
    public ResponseEntity<List<ColisDto>> getAllColis() {
        return ResponseEntity.ok(colisService.getAllColisDto());
    }

    @GetMapping("/{identifiant}")
    public ResponseEntity<ColisPhysique> getColisByIdentifiant(@PathVariable String identifiant) {
        return ResponseEntity.ok(colisService.getColisByIdentifiant(identifiant));
    }

    @PostMapping
    public ResponseEntity<?> createColis(@RequestBody CreateColisRequest request,
                                         Authentication authentication) {
        try {
            // Validation de base
            if (request == null) {
                return ResponseEntity.badRequest().body(
                    Map.of("error", "La requête est vide")
                );
            }
            
            if (request.getIdentifiantColis() == null || request.getIdentifiantColis().trim().isEmpty()) {
                return ResponseEntity.badRequest().body(
                    Map.of("error", "L'identifiant du colis est requis")
                );
            }
            
            // Vérifier l'authentification
            if (authentication == null) {
                return ResponseEntity.status(401).body(
                    Map.of("error", "Utilisateur non authentifié")
                );
            }
            
            String username = authentication.getName();
            if (username == null || username.isEmpty()) {
                return ResponseEntity.status(401).body(
                    Map.of("error", "Nom d'utilisateur manquant")
                );
            }
            
            // Appeler le service
            ColisPhysique colis = colisService.createColis(request, username);
            return ResponseEntity.ok(colis);
            
        } catch (RuntimeException e) {
            e.printStackTrace();
            return ResponseEntity.badRequest().body(
                Map.of("error", e.getMessage() != null ? e.getMessage() : "Erreur lors de la création")
            );
        } catch (Exception e) {
            e.printStackTrace();
            String errorMsg = e.getMessage() != null ? e.getMessage() : "Erreur inconnue";
            return ResponseEntity.status(500).body(
                Map.of("error", "Erreur serveur: " + errorMsg + " (" + e.getClass().getSimpleName() + ")")
            );
        }
    }

    @PostMapping("/reception")
    public ColisPhysique reception(@RequestParam String identifiant,
                                   @RequestParam String username) {
        return colisService.enregistrerReception(identifiant, username);
    }
}
