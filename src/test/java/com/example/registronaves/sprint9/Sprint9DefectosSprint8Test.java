package com.example.registronaves.sprint9;

import com.example.registronaves.Model.Rol;
import com.example.registronaves.Model.Usuario;
import com.example.registronaves.repository.UsuarioRepository;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.http.MediaType;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.web.servlet.MockMvc;

import java.time.LocalDateTime;

import static org.hamcrest.Matchers.containsString;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.csrf;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

// Sprint 9 · P1 Defectos del Sprint 8: SonarQube marcó en AuthController el cálculo de la
// duración del bloqueo con fechas sin zona horaria. Ahora se calcula con ZonedDateTime.
@SpringBootTest
@AutoConfigureMockMvc
class Sprint9DefectosSprint8Test {

    @Autowired
    MockMvc mvc;
    @Autowired
    UsuarioRepository usuarios;
    @Autowired
    PasswordEncoder encoder;

    @Test
    @DisplayName("S9-DEF-01 Una cuenta bloqueada informa los minutos que faltan (cálculo con zona horaria)")
    void bloqueoInformaMinutosRestantes() throws Exception {
        String correo = "bloqueo.s9." + System.nanoTime() + "@amp.com";
        Usuario u = new Usuario(correo, "Bloqueo Sprint 9", encoder.encode("1234567"), Rol.ASEGURADORA);
        u.setBloqueadoHasta(LocalDateTime.now().plusMinutes(10));
        usuarios.save(u);

        mvc.perform(post("/api/auth/login").with(csrf())
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"correo\":\"" + correo + "\",\"password\":\"1234567\"}"))
                .andExpect(status().isLocked())
                .andExpect(jsonPath("$.mensaje", containsString("Intenta de nuevo en 10 minuto(s)")));
    }
}
