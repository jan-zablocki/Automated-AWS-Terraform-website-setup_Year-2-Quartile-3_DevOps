FROM gradle:8.7.0-jdk21

WORKDIR /usr/src/app

COPY . .

ENV DOCKER_ENV=true

RUN ./gradlew build

EXPOSE 8080

CMD ["java", "-jar", "build/libs/playlist-0.0.1-SNAPSHOT.jar"]
