FROM maven:3.9.9-eclipse-temurin-21 AS build

WORKDIR /workspace
COPY pom.xml .
COPY src ./src
RUN mvn -B -DskipTests package

FROM eclipse-temurin:21-jre

WORKDIR /app
COPY --from=build /workspace/target/mednet-api-0.1.0-SNAPSHOT.jar /app/mednet-api.jar

ENV PORT=80
EXPOSE 80

ENTRYPOINT ["java", "-XX:MaxRAMPercentage=75.0", "-jar", "/app/mednet-api.jar"]
