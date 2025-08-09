FROM ghcr.io/cirruslabs/flutter

WORKDIR /build

ADD . .

RUN sudo apt update
RUN sudo apt install -y nginx

RUN echo "SCHEME=http\nAPI_URL=localhost:8080" > dotenv_prod
RUN echo "SCHEME=http\nAPI_URL=localhost:8080" > dotenv_dev

RUN flutter pub get
RUN dart run build_runner build --delete-conflicting-outputs
RUN flutter build web -t lib/main_prod.dart

RUN cp -r -f ./build/web/* /var/www/html

EXPOSE 80/tcp

CMD ["/usr/sbin/nginx", "-g", "daemon off;"]

# Run Command: docker run -d --name frontend -p 80:80 frontend