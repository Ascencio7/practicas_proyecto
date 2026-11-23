package com.practicas.web;

import com.practicas.util.Db;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;
import java.util.Locale;
import java.util.Map;

@WebServlet("/estudiantes")
public class EstudianteServlet extends BaseServlet {

    @Override
    protected void doGet(HttpServletRequest rq, HttpServletResponse rs) throws ServletException, IOException {
        int id = Db.toInt(rq.getParameter("id"), 0);
        String accionStr = accion(rq);
        
        // Capturamos la pestaña actual ("activos" por defecto)
        String tab = rq.getParameter("tab");
        if (tab == null || tab.isEmpty()) {
            tab = "activos";
        }
        rq.setAttribute("tab", tab);
        
        try {
            switch (accionStr) {
                case "nuevo":
                    view(rq, rs, "estudiante_form");
                    break;
                    
                case "editar":
                    Map<String, Object> estudiante = Db.one("SELECT * FROM estudiantes WHERE id=?", id);
                    if (estudiante == null || estudiante.isEmpty()) {
                        flash(rq, "El estudiante solicitado no existe.");
                        rs.sendRedirect(rq.getContextPath() + "/estudiantes");
                        return;
                    }
                    rq.setAttribute("e", estudiante);
                    view(rq, rs, "estudiante_form");
                    break;
                    
                case "eliminar":
                    try {
                        // Invocamos el SP de eliminación lógica
                        Db.update("CALL sp_eliminar_estudiante(?)", id);
                        flash(rq, "Estudiante desactivado exitosamente.");
                    } catch (Exception ex) {
                        flash(rq, "No se pudo desactivar el estudiante.");
                    }
                    rs.sendRedirect(rq.getContextPath() + "/estudiantes?tab=activos");
                    break;
                    
                case "restaurar":
                    try {
                        // Invocamos el SP de restauración
                        Db.update("CALL sp_restaurar_estudiante(?)", id);
                        flash(rq, "Estudiante restaurado exitosamente.");
                    } catch (Exception ex) {
                        flash(rq, "No se pudo restaurar el estudiante.");
                    }
                    rs.sendRedirect(rq.getContextPath() + "/estudiantes?tab=inactivos");
                    break;
                    
                default:
                    String q = p(rq, "q");
                    rq.setAttribute("q", q);
                    
                    int activoVal = tab.equals("inactivos") ? 0 : 1;
                    String sql = "SELECT * FROM estudiantes WHERE activo = ?";
                    List<Map<String, Object>> lista;
                    
                    if (q != null && !q.isEmpty()) {
                        sql += " AND (nombre LIKE ? OR carnet LIKE ?) ORDER BY nombre";
                        lista = Db.query(sql, activoVal, "%" + q + "%", "%" + q + "%");
                    } else {
                        sql += " ORDER BY nombre";
                        lista = Db.query(sql, activoVal);
                    }
                    
                    rq.setAttribute("lista", lista);
                    view(rq, rs, "estudiantes");
            }
        } catch (Exception e) {
            e.printStackTrace();
            flash(rq, "Ocurrió un error en el sistema.");
            rs.sendRedirect(rq.getContextPath() + "/estudiantes");
        }
    }

    @Override
    protected void doPost(HttpServletRequest rq, HttpServletResponse rs) throws ServletException, IOException {
        int id = Db.toInt(p(rq, "id"), 0);
        String carnet = p(rq, "carnet");
        String nombre = p(rq, "nombre");
        String carrera = p(rq, "carrera");
        String tipoCarrera = p(rq, "tipo_carrera").trim().toUpperCase(Locale.ROOT);
        String correo = p(rq, "correo");
        String telefono = p(rq, "telefono");

        if (carnet.isEmpty() || nombre.isEmpty() || tipoCarrera.isEmpty()) {
            flash(rq, "El carnet, el nombre y el nivel de carrera son obligatorios.");
            rs.sendRedirect(rq.getContextPath() + "/estudiantes?accion=" + (id == 0 ? "nuevo" : "editar&id=" + id));
            return;
        }
        if (!tipoCarrera.equals("TECNICO") && !tipoCarrera.equals("INGENIERIA")) {
            flash(rq, "Seleccione un nivel de carrera válido.");
            rs.sendRedirect(rq.getContextPath() + "/estudiantes?accion=" + (id == 0 ? "nuevo" : "editar&id=" + id));
            return;
        }

        try {
            if (id == 0) {
                // Invocamos el Procedimiento Almacenado de registro con tipo_carrera
                Db.update("CALL sp_registrar_estudiante(?, ?, ?, ?, ?, ?)",
                    carnet, nombre, carrera, tipoCarrera, correo, telefono);
                flash(rq, "Estudiante registrado exitosamente.");
            } else {
                // Invocamos el Procedimiento Almacenado de actualización con tipo_carrera
                Db.update("CALL sp_actualizar_estudiante(?, ?, ?, ?, ?, ?, ?)",
                    id, carnet, nombre, carrera, tipoCarrera, correo, telefono);
                flash(rq, "Estudiante actualizado exitosamente.");
            }
            rs.sendRedirect(rq.getContextPath() + "/estudiantes");
      } catch (Exception ex) {
    ex.printStackTrace();
    // Esto te mostrará en pantalla el error exacto de MySQL, no el mensaje genérico
    flash(rq, "Error: " + ex.getMessage()); 
    rs.sendRedirect(rq.getContextPath() + "/estudiantes");
}
    }
}