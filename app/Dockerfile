FROM gradle:8.10.2-jdk17 AS build
WORKDIR /src
COPY build.gradle settings.gradle ./
COPY src ./src
RUN gradle --no-daemon bootJar

FROM eclipse-temurin:17-jre-alpine
WORKDIR /app
RUN addgroup -S shop && adduser -S -G shop shop
COPY --from=build /src/build/libs/shoplite.jar /app/shoplite.jar
ARG APP_VERSION=dev
ENV APP_VERSION=${APP_VERSION}
USER shop
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/shoplite.jar"]
