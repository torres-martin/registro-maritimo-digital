package com.example.registronaves.config;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.core.Ordered;
import org.springframework.core.annotation.Order;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;

// Sprint 9 · Toda petición que llega por HTTP recibe 301 (Moved Permanently) hacia
// la misma ruta con https://. Va primero que cualquier otro filtro, así ninguna
// cookie ni dato se entrega por HTTP. Solo existe en el perfil "prod" (HttpsConfig).
@Order(Ordered.HIGHEST_PRECEDENCE)
public class RedireccionHttpsFilter extends OncePerRequestFilter {

    private final int puertoHttps;

    public RedireccionHttpsFilter(int puertoHttps) {
        this.puertoHttps = puertoHttps;
    }

    @Override
    protected boolean shouldNotFilter(HttpServletRequest req) {
        return req.isSecure();
    }

    @Override
    protected void doFilterInternal(HttpServletRequest req, HttpServletResponse res, FilterChain chain)
            throws ServletException, IOException {
        res.setStatus(HttpServletResponse.SC_MOVED_PERMANENTLY);
        res.setHeader("Location", destino(req));
        res.setHeader("Connection", "close");
    }

    String destino(HttpServletRequest req) {
        StringBuilder url = new StringBuilder("https://").append(req.getServerName());
        if (puertoHttps != 443) {
            url.append(':').append(puertoHttps);
        }
        url.append(req.getRequestURI());
        if (req.getQueryString() != null) {
            url.append('?').append(req.getQueryString());
        }
        return url.toString();
    }
}
