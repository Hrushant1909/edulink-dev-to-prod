# 1. Build React
FROM node:22-alpine AS frontend
WORKDIR /app
COPY edulink-frontend/package*.json ./
RUN npm ci
COPY edulink-frontend/ .
RUN npm run build

# 2. Build Spring Boot with React inside it
FROM maven:3.9-eclipse-temurin-17 AS backend
WORKDIR /app
COPY ["Edulink Backend/EdLink/pom.xml", "./"]
RUN mvn -B dependency:go-offline
COPY ["Edulink Backend/EdLink/src", "./src"]
# use /app/build instead of /app/dist for Create React App
COPY --from=frontend /app/dist ./src/main/resources/static
RUN mvn -B clean package -DskipTests


# 3. Run
FROM eclipse-temurin:17-jre
WORKDIR /app
COPY --from=backend /app/target/*.jar app.jar
RUN mkdir uploads && useradd -r appuser && chown appuser uploads
USER appuser
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
