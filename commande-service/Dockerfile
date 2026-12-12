# ---------- Étape 1 : build Maven ----------
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /app
# Les dépendances sont téléchargées dans une couche séparée (mise en cache tant que le pom ne change pas)
COPY pom.xml .
RUN mvn -B -q dependency:go-offline || true
COPY src ./src
RUN mvn -B -q package -DskipTests

# ---------- Étape 2 : image d'exécution légère ----------
FROM eclipse-temurin:21-jre-alpine
LABEL org.opencontainers.image.title="commande-service" \
      org.opencontainers.image.description="Microservice commande-service - projet e-commerce"
WORKDIR /app
# Exécution avec un utilisateur non root
RUN addgroup -S spring && adduser -S spring -G spring
COPY --from=build /app/target/commande-service.jar app.jar
USER spring
EXPOSE 8082
ENTRYPOINT ["java", "-XX:MaxRAMPercentage=75", "-jar", "/app/app.jar"]
