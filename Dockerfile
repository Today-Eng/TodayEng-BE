FROM eclipse-temurin:17-jdk AS build

WORKDIR /workspace

COPY . .

RUN --mount=type=cache,target=/root/.gradle \
    sh ./gradlew --no-daemon clean bootJar

FROM eclipse-temurin:17-jre

RUN apt-get update \
    && apt-get install -y --no-install-recommends curl \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd --system todayeng && useradd --system --gid todayeng todayeng

WORKDIR /app

COPY --from=build --chown=todayeng:todayeng /workspace/build/libs/todayeng.jar app.jar

USER todayeng:todayeng

EXPOSE 8080

ENTRYPOINT ["java", "-jar", "app.jar"]
