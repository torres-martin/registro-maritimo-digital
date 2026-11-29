package com.example.registronaves.sprint9;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.web.server.LocalServerPort;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;

import static org.junit.jupiter.api.Assertions.*;

// Sprint 9 · P0 HTTPS: con app.cookies.secure=true (como en producción) la cookie del
// token CSRF sale marcada Secure y SameSite=Lax, y sigue legible por csrf.js.
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT,
        properties = "app.cookies.secure=true")
class Sprint9CookiesTest {

    @LocalServerPort
    int puerto;

    @Test
    @DisplayName("S9-COOKIE-01 La cookie XSRF-TOKEN sale con Secure y SameSite=Lax, sin HttpOnly")
    void cookieCsrfSegura() throws Exception {
        HttpResponse<Void> r = HttpClient.newHttpClient().send(
                HttpRequest.newBuilder(URI.create("http://localhost:" + puerto + "/api/csrf")).GET().build(),
                HttpResponse.BodyHandlers.discarding());

        String cookie = r.headers().allValues("Set-Cookie").stream()
                .filter(c -> c.startsWith("XSRF-TOKEN=")).findFirst().orElse(null);
        assertNotNull(cookie, "/api/csrf debe entregar la cookie XSRF-TOKEN");
        String minus = cookie.toLowerCase();
        assertTrue(minus.contains("secure"), "La cookie debe llevar la marca Secure: " + cookie);
        assertTrue(minus.contains("samesite=lax"), "La cookie debe llevar SameSite=Lax: " + cookie);
        assertFalse(minus.contains("httponly"), "csrf.js debe poder leer la cookie: " + cookie);
    }
}
