# Sprint 9 · Imagen de la aplicación para el despliegue de pruebas (docker-compose.yml).
# Etapa 1: compila el JAR con Maven. Etapa 2: solo el JRE y el JAR, con un usuario sin privilegios.

FROM maven:3.9-eclipse-temurin-17 AS compilacion
WORKDIR /fuente
COPY pom.xml .
RUN mvn -B -q dependency:go-offline
COPY src ./src
RUN mvn -B -q -DskipTests package

FROM eclipse-temurin:17-jre
WORKDIR /app
# Los PDF de las solicitudes se guardan en /app/uploads (volumen en docker-compose.yml).
RUN useradd --system --uid 1001 registro && mkdir -p /app/uploads && chown registro /app/uploads
COPY --from=compilacion /fuente/target/registronaves-0.0.1-SNAPSHOT.jar /app/app.jar
USER registro
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
