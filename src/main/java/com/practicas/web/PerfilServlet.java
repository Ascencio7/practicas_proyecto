package com.practicas.web;

import com.practicas.util.Db;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.logging.Level;
import java.util.logging.Logger;

@WebServlet("/perfil")
public class PerfilServlet extends BaseServlet {

    private static final Logger LOGGER = Logger.getLogger(PerfilServlet.class.getName());

    @Override
    protected void doGet(HttpServletRequest rq, HttpServletResponse rs)
            throws ServletException, IOException {
        int usuarioId = usuarioId(rq);
        if (usuarioId <= 0) {
            rs.sendRedirect(rq.getContextPath() + "/login");
            return;
        }

        try {
            Map<String, Object> perfil = Db.one(
                "SELECT usuario, nombre FROM usuarios WHERE id=?", usuarioId);
            if (perfil == null) {
                rq.getSession().invalidate();
                rs.sendRedirect(rq.getContextPath() + "/login");
                return;
            }
            rq.setAttribute("perfil", perfil);
            view(rq, rs, "perfil");
        } catch (RuntimeException ex) {
            LOGGER.log(Level.SEVERE, "No se pudo cargar el perfil del usuario.", ex);
            rq.setAttribute("error", "No se pudo cargar el perfil. Intenta nuevamente.");
            rq.setAttribute("perfil", new LinkedHashMap<String, Object>());
            view(rq, rs, "perfil");
        }
    }

    @Override
    protected void doPost(HttpServletRequest rq, HttpServletResponse rs)
            throws ServletException, IOException {
        int usuarioId = usuarioId(rq);
        if (usuarioId <= 0) {
            rs.sendRedirect(rq.getContextPath() + "/login");
            return;
        }

        String usuario = p(rq, "usuario");
        String nombre = p(rq, "nombre");
        String claveActual = parameter(rq, "clave_actual");
        String claveNueva = parameter(rq, "clave_nueva");
        String confirmarClave = parameter(rq, "confirmar_clave");

        Map<String, Object> perfil = new LinkedHashMap<>();
        perfil.put("usuario", usuario);
        perfil.put("nombre", nombre);
        rq.setAttribute("perfil", perfil);

        String error = validar(usuario, nombre, claveActual, claveNueva, confirmarClave);
        if (error != null) {
            rq.setAttribute("error", error);
            view(rq, rs, "perfil");
            return;
        }

        try {
            Map<String, Object> duplicado = Db.one(
                "SELECT id FROM usuarios WHERE usuario=? AND id<>?",
                usuario, usuarioId);
            if (duplicado != null) {
                rq.setAttribute("error", "Ese nombre de usuario ya está en uso.");
                view(rq, rs, "perfil");
                return;
            }

            if (!claveNueva.isEmpty()) {
                Map<String, Object> credenciales = Db.one(
                    "SELECT id FROM usuarios WHERE id=? AND clave=SHA2(?, 256)",
                    usuarioId, claveActual);
                if (credenciales == null) {
                    rq.setAttribute("error", "La contraseña actual no es correcta.");
                    view(rq, rs, "perfil");
                    return;
                }
                Db.update(
                    "UPDATE usuarios SET usuario=?, nombre=?, clave=SHA2(?, 256) WHERE id=?",
                    usuario, nombre, claveNueva, usuarioId);
            } else {
                Db.update(
                    "UPDATE usuarios SET usuario=?, nombre=? WHERE id=?",
                    usuario, nombre, usuarioId);
            }

            rq.getSession().setAttribute("usuario", nombre);
            flash(rq, "Tu perfil se actualizó correctamente.");
            rs.sendRedirect(rq.getContextPath() + "/perfil");
        } catch (RuntimeException ex) {
            LOGGER.log(Level.SEVERE, "No se pudo actualizar el perfil del usuario.", ex);
            rq.setAttribute("error", "No se pudo actualizar el perfil. Verifica los datos e intenta nuevamente.");
            view(rq, rs, "perfil");
        }
    }

    private int usuarioId(HttpServletRequest rq) {
        HttpSession session = rq.getSession(false);
        Object id = session == null ? null : session.getAttribute("usuario_id");
        return id == null ? 0 : Db.toInt(id.toString(), 0);
    }

    private String parameter(HttpServletRequest rq, String name) {
        String value = rq.getParameter(name);
        return value == null ? "" : value;
    }

    private String validar(String usuario, String nombre, String claveActual,
            String claveNueva, String confirmarClave) {
        if (usuario.isEmpty() || nombre.isEmpty()) {
            return "El nombre y el usuario son obligatorios.";
        }
        if (usuario.length() > 40 || nombre.length() > 100) {
            return "El usuario admite hasta 40 caracteres y el nombre hasta 100.";
        }
        if (claveNueva.isEmpty()) {
            if (!confirmarClave.isEmpty() || !claveActual.isEmpty()) {
                return "Completa la nueva contraseña y su confirmación, o deja los campos vacíos para conservarla.";
            }
            return null;
        }
        if (claveActual.isEmpty()) {
            return "Ingresa tu contraseña actual para cambiarla.";
        }
        if (claveNueva.length() < 8) {
            return "La nueva contraseña debe tener al menos 8 caracteres.";
        }
        if (!claveNueva.equals(confirmarClave)) {
            return "La nueva contraseña y su confirmación no coinciden.";
        }
        return null;
    }
}
