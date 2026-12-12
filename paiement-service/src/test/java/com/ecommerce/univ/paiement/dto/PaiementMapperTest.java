package com.ecommerce.univ.paiement.dto;

import com.ecommerce.univ.paiement.domain.Paiement;
import org.junit.jupiter.api.Test;

import java.time.LocalDateTime;

import static org.junit.jupiter.api.Assertions.*;

/** Tests unitaires du mapper Paiement. */
class PaiementMapperTest {

    @Test
    void toDTOConvertitLesEnumsEnTexte() {
        LocalDateTime now = LocalDateTime.now();
        Paiement p = new Paiement(4L, 7L, 30.0, Paiement.ModePaiement.CARTE_BANCAIRE,
                Paiement.StatutPaiement.ACCEPTE, now);

        PaiementResponseDTO dto = new PaiementMapper().toDTO(p);

        assertEquals(4L, dto.getId());
        assertEquals(7L, dto.getCommandeId());
        assertEquals(30.0, dto.getMontant());
        assertEquals("CARTE_BANCAIRE", dto.getModePaiement());
        assertEquals("ACCEPTE", dto.getStatut());
        assertEquals(now, dto.getDatePaiement());
    }
}
