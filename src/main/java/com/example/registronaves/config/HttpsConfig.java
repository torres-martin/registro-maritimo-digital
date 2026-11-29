package com.example.registronaves.config;

import org.apache.catalina.connector.Connector;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.tomcat.servlet.TomcatServletWebServerFactory;
import org.springframework.boot.web.server.WebServerFactoryCustomizer;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Profile;

// Sprint 9 · HTTPS en producción.
// Spring Boot atiende HTTPS en server.port (8443) con el certificado de server.ssl.*.
// Aquí se agrega un segundo puerto HTTP (app.http-port, 8080) que no sirve páginas:
// RedireccionHttpsFilter responde 301 hacia la misma dirección con https://.
@Configuration
@Profile("prod")
public class HttpsConfig {

    @Bean
    public WebServerFactoryCustomizer<TomcatServletWebServerFactory> puertoHttp(
            @Value("${app.http-port:8080}") int puertoHttp,
            @Value("${server.port:8443}") int puertoHttps) {
        return fabrica -> {
            Connector http = new Connector(TomcatServletWebServerFactory.DEFAULT_PROTOCOL);
            http.setScheme("http");
            http.setPort(puertoHttp);
            http.setSecure(false);
            http.setRedirectPort(puertoHttps);
            fabrica.addAdditionalConnectors(http);
        };
    }

    @Bean
    public RedireccionHttpsFilter redireccionHttps(@Value("${server.port:8443}") int puertoHttps) {
        return new RedireccionHttpsFilter(puertoHttps);
    }
}
