package com.ecommerce.univ.paiement;

import org.junit.jupiter.api.Test;
import org.springframework.boot.autoconfigure.SpringBootApplication;

import java.lang.reflect.Method;
import java.lang.reflect.Modifier;

import static org.junit.jupiter.api.Assertions.*;

/** Test structurel : ne démarre ni Eureka, ni PostgreSQL, ni le Config Server. */
class PaiementServiceApplicationTests {

    @Test
    void estUneApplicationSpringBoot() {
        assertNotNull(PaiementServiceApplication.class.getAnnotation(SpringBootApplication.class));
    }

    @Test
    void possedeUneMethodeMainStatique() throws Exception {
        Method main = PaiementServiceApplication.class.getMethod("main", String[].class);
        assertTrue(Modifier.isStatic(main.getModifiers()));
    }
}
