# Spring PetClinic REST, built from source.
#
#   docker build -t petclinic-rest:local .
#   docker run -d --name petclinic -p 9966:9966 petclinic-rest:local
#
# Then: http://localhost:9966/petclinic/  (API under /petclinic/api/...)
#
# Self-contained by default: in-memory H2 with the seed data. To use the
# PostgreSQL profile instead (e.g. with `docker-compose --profile postgres up`):
#   docker run -e SPRING_PROFILES_ACTIVE=postgres,spring-data-jpa \
#     -e SPRING_DATASOURCE_URL=jdbc:postgresql://<host>:5432/petclinic ... petclinic-rest:local
#
# For energy measurements, pin the container's resources so runs are comparable,
# e.g. --cpus 2 --memory 1g.

FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /src
# Dependencies first, so source changes reuse this layer.
COPY pom.xml mvnw ./
COPY .mvn .mvn
RUN mvn -q -B dependency:go-offline -DskipTests || true
COPY src src
RUN mvn -q -B -DskipTests package && cp target/*.jar /app.jar

FROM eclipse-temurin:21-jre
COPY --from=build /app.jar /app/app.jar
ENV SPRING_PROFILES_ACTIVE=h2,spring-data-jpa
EXPOSE 9966
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
