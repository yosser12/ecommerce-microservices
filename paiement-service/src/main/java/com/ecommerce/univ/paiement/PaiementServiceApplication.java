package com.ecommerce.univ.paiement;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.cloud.openfeign.EnableFeignClients;

/** Paiement Service : microservice métier indépendant avec sa propre base PostgreSQL. */
@SpringBootApplication
@EnableFeignClients
public class PaiementServiceApplication {

    public static void main(String[] args) {
        SpringApplication.run(PaiementServiceApplication.class, args);
    }
}
