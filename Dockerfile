# Runs the online chess server (java ... Main online) on a container host such as Render.
# Build stage: compile and package with the project's Maven wrapper (JDK 25, as pom.xml requires).
FROM eclipse-temurin:25-jdk AS build
WORKDIR /app
COPY .mvn .mvn
COPY mvnw pom.xml ./
# A Windows checkout can give mvnw CRLF line endings, which sh cannot run.
RUN sed -i 's/\r$//' mvnw && chmod +x mvnw
COPY src src
RUN ./mvnw -q -B -DskipTests package

# Run stage: only the JRE and the jar.
FROM eclipse-temurin:25-jre
WORKDIR /app
COPY --from=build /app/target/chess-1.0-SNAPSHOT.jar chess.jar
# Listen on all interfaces; the host supplies PORT. Set CHESS_ORIGIN to the Vercel page's address.
ENV CHESS_BIND=0.0.0.0
EXPOSE 10000
CMD ["java", "-XX:MaxRAMPercentage=70", "-jar", "chess.jar", "online"]
