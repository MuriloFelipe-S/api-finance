# syntax=docker/dockerfile:1.7

# ==============================================================================
# Stage 1: Build (Maven + JDK 21 Alpine - descartado no build final)
# ==============================================================================
FROM maven:3.9-eclipse-temurin-21-alpine AS build
WORKDIR /app

# Baixa dependencias primeiro para aproveitar cache de layers do Docker
COPY pom.xml .
RUN --mount=type=cache,target=/root/.m2 \
    mvn -B -ntp dependency:go-offline

# Compila apenas o codigo-fonte (testes rodam no CI ou localmente)
COPY src ./src
RUN --mount=type=cache,target=/root/.m2 \
    mvn -B -ntp clean package -DskipTests && \
    JAR_FILE=$(find target -maxdepth 1 -type f -name '*.jar' ! -name '*.original' ! -name '*-plain.jar' | head -n 1) && \
    cp "$JAR_FILE" /app/app.jar

# ==============================================================================
# Stage 2: Runtime (~215 MB total com JRE 21 Alpine + usuario nao-root)
# ==============================================================================
FROM eclipse-temurin:21-jre-alpine AS runtime
WORKDIR /app

# Usuario sem privilegios de root
RUN addgroup -S appgroup && adduser -S appuser -G appgroup

COPY --from=build --chown=appuser:appgroup /app/app.jar /app/app.jar

# Limites conservadores para container pequeno (evita JVM alocar 1-2 GB de RAM)
ENV JAVA_TOOL_OPTIONS="-XX:InitialRAMPercentage=20.0 -XX:MaxRAMPercentage=65.0 -XX:+UseG1GC -XX:+ExitOnOutOfMemoryError -Djava.security.egd=file:/dev/urandom"

USER appuser
EXPOSE 8080

# Quando adicionar spring-boot-starter-actuator, pode trocar por:
# wget -qO- http://127.0.0.1:8080/actuator/health >/dev/null || exit 1
HEALTHCHECK --interval=30s --timeout=3s --start-period=25s --retries=3 \
  CMD nc -z 127.0.0.1 8080 || exit 1

ENTRYPOINT ["java", "-jar", "/app/app.jar"]