package com.ecommerce.univ.catalogue.dto;

import com.ecommerce.univ.catalogue.domain.Produit;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

/** Tests unitaires du mapper Produit (sans contexte Spring ni base de données). */
class ProduitMapperTest {

    private final ProduitMapper mapper = new ProduitMapper();

    @Test
    void toDTOCopieTousLesChamps() {
        Produit p = new Produit(1L, "Clavier", "Clavier mécanique", 49.9, 10);
        ProduitResponseDTO dto = mapper.toDTO(p);
        assertEquals(1L, dto.getId());
        assertEquals("Clavier", dto.getNom());
        assertEquals("Clavier mécanique", dto.getDescription());
        assertEquals(49.9, dto.getPrix());
        assertEquals(10, dto.getQuantiteStock());
    }

    @Test
    void toEntityNeFixePasLId() {
        Produit p = mapper.toEntity(new ProduitRequestDTO("Souris", "USB", 15.0, 5));
        assertNull(p.getId());
        assertEquals("Souris", p.getNom());
        assertEquals(5, p.getQuantiteStock());
    }

    @Test
    void updateEntityRemplaceLesValeurs() {
        Produit p = new Produit(2L, "Ancien", "x", 1.0, 1);
        mapper.updateEntity(p, new ProduitRequestDTO("Nouveau", "y", 2.0, 3));
        assertEquals(2L, p.getId());
        assertEquals("Nouveau", p.getNom());
        assertEquals(2.0, p.getPrix());
        assertEquals(3, p.getQuantiteStock());
    }
}
