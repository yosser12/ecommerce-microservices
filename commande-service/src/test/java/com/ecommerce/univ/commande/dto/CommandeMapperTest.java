package com.ecommerce.univ.commande.dto;

import com.ecommerce.univ.commande.domain.Commande;
import com.ecommerce.univ.commande.domain.LigneCommande;
import org.junit.jupiter.api.Test;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

/** Tests unitaires du mapper Commande. */
class CommandeMapperTest {

    private final CommandeMapper mapper = new CommandeMapper();

    @Test
    void toDTOConvertitStatutEtLignes() {
        Commande c = new Commande(7L, LocalDateTime.now(), Commande.StatutCommande.EN_ATTENTE, 30.0, new ArrayList<>());
        c.getLignes().add(new LigneCommande(1L, 3L, "Stylo", 3, 10.0, c));

        CommandeResponseDTO dto = mapper.toDTO(c);

        assertEquals(7L, dto.getId());
        assertEquals("EN_ATTENTE", dto.getStatut());
        assertEquals(30.0, dto.getMontantTotal());
        List<LigneCommandeResponseDTO> lignes = dto.getLignes();
        assertEquals(1, lignes.size());
        assertEquals(3L, lignes.get(0).getProduitId());
        assertEquals("Stylo", lignes.get(0).getProduitNom());
        assertEquals(3, lignes.get(0).getQuantite());
    }
}
