package com.example.registronaves.sprint9;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.core.io.ClassPathResource;

import java.io.InputStream;
import java.util.Properties;

import static org.junit.jupiter.api.Assertions.*;

// Sprint 9 · P0 Configuración por ambiente: perfiles dev y prod, y producción sin
// contraseñas ni direcciones escritas en el código (todo sale de variables de entorno).
class Sprint9ConfiguracionTest {

    private static Properties leer(String archivo) throws Exception {
        Properties p = new Properties();
        try (InputStream in = new ClassPathResource(archivo).getInputStream()) {
            p.load(in);
        }
        return p;
    }

    @Test
    @DisplayName("S9-CONF-01 La configuración común no tiene datos de conexión y usa dev por defecto")
    void comunSinCredenciales() throws Exception {
        Properties comun = leer("application.properties");
        assertEquals("dev", comun.getProperty("spring.profiles.default"));
        assertNull(comun.getProperty("spring.datasource.url"));
        assertNull(comun.getProperty("spring.datasource.username"));
        assertNull(comun.getProperty("spring.datasource.password"));
    }

    @Test
    @DisplayName("S9-CONF-02 Producción toma base, usuario, contraseña y URL de variables de entorno")
    void produccionDesdeVariables() throws Exception {
        Properties prod = leer("application-prod.properties");
        assertEquals("${DB_URL}", prod.getProperty("spring.datasource.url"));
        assertEquals("${DB_USER}", prod.getProperty("spring.datasource.username"));
        assertEquals("${DB_PASSWORD}", prod.getProperty("spring.datasource.password"));
        assertEquals("${APP_BASE_URL}", prod.getProperty("app.base-url"));
        assertEquals("${SSL_KEYSTORE_PASSWORD}", prod.getProperty("server.ssl.key-store-password"));
        for (String clave : prod.stringPropertyNames()) {
            if (clave.toLowerCase().contains("password")) {
                assertTrue(prod.getProperty(clave).startsWith("${"),
                        clave + " no puede tener un valor escrito en el archivo");
            }
        }
    }

    @Test
    @DisplayName("S9-CONF-03 Producción activa HTTPS y cookies Secure; desarrollo no")
    void httpsYCookiesSoloEnProduccion() throws Exception {
        Properties prod = leer("application-prod.properties");
        assertEquals("true", prod.getProperty("server.ssl.enabled"));
        assertEquals("true", prod.getProperty("server.servlet.session.cookie.secure"));
        assertEquals("true", prod.getProperty("app.cookies.secure"));

        Properties dev = leer("application-dev.properties");
        assertNull(dev.getProperty("server.ssl.enabled"));
        assertEquals("false", dev.getProperty("app.cookies.secure"));
    }
}
