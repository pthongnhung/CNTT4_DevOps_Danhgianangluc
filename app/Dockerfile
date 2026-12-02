FROM gradle:8.10.2-jdk17 AS build
WORKDIR /src
COPY build.gradle settings.gradle ./
COPY src ./src
RUN gradle --no-daemon bootJar

FROM eclipse-temurin:17-jdk-alpine AS runtime
RUN jlink --add-modules java.se,jdk.unsupported,jdk.crypto.ec,jdk.naming.dns,jdk.zipfs,jdk.management \
    --strip-debug --compress=2 --no-header-files --no-man-pages --output /opt/jre

FROM alpine:3.23
RUN apk add --no-cache libstdc++ ca-certificates && addgroup -S shop && adduser -S -G shop shop
COPY --from=runtime /opt/jre /opt/jre
ENV PATH="/opt/jre/bin:$PATH"
WORKDIR /app
COPY --from=build /src/build/libs/shoplite.jar /app/shoplite.jar
ARG APP_VERSION=dev
ENV APP_VERSION=${APP_VERSION}
USER shop
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/shoplite.jar"]
