package com.ecommerce.univ.gateway;

import org.junit.jupiter.api.Test;
import org.springframework.boot.autoconfigure.SpringBootApplication;

import java.lang.reflect.Method;
import java.lang.reflect.Modifier;

import static org.junit.jupiter.api.Assertions.*;

/** Test structurel : ne démarre ni Eureka, ni PostgreSQL, ni le Config Server. */
class GatewayServiceApplicationTests {

    @Test
    void estUneApplicationSpringBoot() {
        assertNotNull(GatewayServiceApplication.class.getAnnotation(SpringBootApplication.class));
    }

    @Test
    void possedeUneMethodeMainStatique() throws Exception {
        Method main = GatewayServiceApplication.class.getMethod("main", String[].class);
        assertTrue(Modifier.isStatic(main.getModifiers()));
    }
}
