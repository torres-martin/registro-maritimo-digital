package com.example.registronaves.sprint9;

import com.example.registronaves.config.RedireccionHttpsFilter;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.mock.web.MockFilterChain;
import org.springframework.mock.web.MockHttpServletRequest;
import org.springframework.mock.web.MockHttpServletResponse;

import static org.junit.jupiter.api.Assertions.*;

// Sprint 9 · P0 HTTPS: lo que llega por HTTP se redirige con 301 a la misma ruta en HTTPS.
class Sprint9RedireccionHttpsTest {

    private MockHttpServletResponse pedir(RedireccionHttpsFilter filtro, MockHttpServletRequest req, MockFilterChain cadena)
            throws Exception {
        MockHttpServletResponse res = new MockHttpServletResponse();
        filtro.doFilter(req, res, cadena);
        return res;
    }

    private MockHttpServletRequest peticion(String esquema, String host, int puerto, String ruta, String query) {
        MockHttpServletRequest req = new MockHttpServletRequest("GET", ruta);
        req.setScheme(esquema);
        req.setServerName(host);
        req.setServerPort(puerto);
        req.setSecure("https".equals(esquema));
        req.setQueryString(query);
        return req;
    }

    @Test
    @DisplayName("S9-HTTPS-01 HTTP responde 301 hacia HTTPS conservando ruta y parámetros")
    void httpRedirigeCon301() throws Exception {
        MockFilterChain cadena = new MockFilterChain();
        MockHttpServletResponse res = pedir(new RedireccionHttpsFilter(8443),
                peticion("http", "localhost", 8080, "/verificar.html", "codigo=ABCD-1234"), cadena);

        assertEquals(301, res.getStatus());
        assertEquals("https://localhost:8443/verificar.html?codigo=ABCD-1234", res.getHeader("Location"));
        assertNull(cadena.getRequest(), "La petición HTTP no debe llegar a la aplicación");
    }

    @Test
    @DisplayName("S9-HTTPS-02 Con el puerto estándar 443 la dirección no lleva puerto")
    void puertoEstandarSinNumero() throws Exception {
        MockHttpServletResponse res = pedir(new RedireccionHttpsFilter(443),
                peticion("http", "registro.amp.gob.pa", 80, "/login.html", null), new MockFilterChain());

        assertEquals(301, res.getStatus());
        assertEquals("https://registro.amp.gob.pa/login.html", res.getHeader("Location"));
    }

    @Test
    @DisplayName("S9-HTTPS-03 Una petición que ya es HTTPS pasa sin redirección")
    void httpsPasa() throws Exception {
        MockFilterChain cadena = new MockFilterChain();
        MockHttpServletResponse res = pedir(new RedireccionHttpsFilter(8443),
                peticion("https", "localhost", 8443, "/login.html", null), cadena);

        assertEquals(200, res.getStatus());
        assertNull(res.getHeader("Location"));
        assertNotNull(cadena.getRequest(), "La petición HTTPS debe seguir a la aplicación");
    }
}
