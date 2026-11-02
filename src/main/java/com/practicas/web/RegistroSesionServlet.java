/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package com.practicas.web;
import com.practicas.util.Db;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.Map;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
/**
 *
 * @author Emir Alvarado
 */

@WebServlet("/registro-sesion")
public class RegistroSesionServlet extends BaseServlet {

    private static final Logger LOGGER = Logger.getLogger(RegistroSesionServlet.class.getName());

    @Override
    protected void doGet(HttpServletRequest rq, HttpServletResponse rs)
            throws ServletException, IOException {
        view(rq, rs, "registro_sesion");
    }

    @Override
    protected void doPost(HttpServletRequest rq, HttpServletResponse rs)
            throws ServletException, IOException {
        String usuario = p(rq, "usuario");
        String nombre  = p(rq, "nombre");
        String clave   = rq.getParameter("clave");
        String confirm = rq.getParameter("confirmar_clave");

        // Repoblar el formulario si hay error
        rq.setAttribute("usuario", usuario);
        rq.setAttribute("nombre", nombre);

        String error = validar(usuario, nombre, clave, confirm);
        if (error != null) {
            rq.setAttribute("error", error);
            view(rq, rs, "registro_sesion");
            return;
        }

        try {
            // ¿Ya existe el usuario?
            Map<String, Object> dup = Db.one(
                "SELECT id FROM usuarios WHERE usuario=?", usuario);
            if (dup != null) {
                rq.setAttribute("error", "Ese nombre de usuario ya está en uso.");
                view(rq, rs, "registro_sesion");
                return;
            }

            // Insertar con el MISMO hash que usa LoginServlet (SHA2 256)
            Db.update(
                "INSERT INTO usuarios (usuario, clave, nombre) VALUES (?, SHA2(?, 256), ?)",
                usuario, clave, nombre);

            // Auto-login: recuperar el id recién creado
            Map<String, Object> creado = Db.one(
                "SELECT id, usuario, nombre FROM usuarios WHERE usuario=?", usuario);

            HttpSession session = rq.getSession();
            session.setAttribute("usuario_id", creado.get("id"));
            session.setAttribute("usuario", creado.get("nombre"));

            flash(rq, "¡Cuenta creada! Bienvenido/a, " + creado.get("nombre") + ".");
            rs.sendRedirect(rq.getContextPath() + "/dashboard");
        } catch (RuntimeException ex) {
            LOGGER.log(Level.SEVERE, "Error al registrar usuario.", ex);
            rq.setAttribute("error", "No se pudo crear la cuenta. Intenta nuevamente.");
            view(rq, rs, "registro_sesion");
        }
    }

    private String validar(String usuario, String nombre, String clave, String confirm) {
        if (usuario.isEmpty() || nombre.isEmpty() || clave == null || clave.isEmpty()) {
            return "Nombre, usuario y contraseña son obligatorios.";
        }
        if (usuario.length() > 40 || nombre.length() > 100) {
            return "El usuario admite hasta 40 caracteres y el nombre hasta 100.";
        }
        if (!usuario.matches("^[A-Za-z0-9._-]{3,40}$")) {
            return "El usuario solo permite letras, números, punto, guion y guion bajo (3–40).";
        }
        if (clave.length() < 8) {
            return "La contraseña debe tener al menos 8 caracteres.";
        }
        if (!clave.equals(confirm)) {
            return "La contraseña y su confirmación no coinciden.";
        }
        return null;
    }
}
