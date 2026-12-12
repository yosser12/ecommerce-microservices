package com.ecommerce.univ.paiement.dto;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;


public class PaiementRequestDTO {


    @NotNull(message = "L'identifiant de la commande est obligatoire")
    private Long commandeId;

    @NotNull(message = "Le mode de paiement est obligatoire")
    @Pattern(regexp = "CARTE_BANCAIRE|VIREMENT|PAYPAL|ESPECES",
             message = "Mode de paiement accepté : CARTE_BANCAIRE, VIREMENT, PAYPAL ou ESPECES")
    private String modePaiement;

    public PaiementRequestDTO() {}

    public PaiementRequestDTO(Long commandeId, String modePaiement) {
        this.commandeId = commandeId;
        this.modePaiement = modePaiement;
    }

    public Long getCommandeId() { return commandeId; }
    public void setCommandeId(Long commandeId) { this.commandeId = commandeId; }
    public String getModePaiement() { return modePaiement; }
    public void setModePaiement(String modePaiement) { this.modePaiement = modePaiement; }
}
