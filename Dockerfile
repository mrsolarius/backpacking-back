FROM gradle:8.7-jdk21 AS builder
WORKDIR /app

COPY gradle/ gradle/
COPY gradlew gradlew
COPY build.gradle settings.gradle ./

RUN chmod +x ./gradlew && ./gradlew --no-daemon dependencies

COPY src/ src/
RUN ./gradlew --no-daemon clean bootJar

FROM eclipse-temurin:21-jre-jammy
WORKDIR /app

# ffmpeg produit les déclinaisons WebP (FFmpegService) ; sans lui, repli silencieux en JPG
RUN apt-get update && apt-get install -y --no-install-recommends ffmpeg && rm -rf /var/lib/apt/lists/*

RUN useradd --system --create-home --uid 10001 appuser
COPY --from=builder /app/build/libs/*.jar /app/app.jar

USER appuser
EXPOSE 8080

# La version 5760 px d'une photo en portrait demande plus de 200 Mo de tas : le quart par défaut ne suffit pas.
# Le reste de la mémoire du conteneur sert au processus ffmpeg.
ENTRYPOINT ["java", "-XX:MaxRAMPercentage=50", "-jar", "/app/app.jar"]
