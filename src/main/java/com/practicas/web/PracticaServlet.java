package com.practicas.web;

import com.practicas.util.Db;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.Date;
import java.util.List;
import java.util.Map;

@WebServlet("/practicas")
public class PracticaServlet extends BaseServlet {

    // Consulta base adaptada para incluir la condición del campo 'activo'
    private static final String SELECT_BASE =
        "SELECT p.*, e.nombre AS estudiante, e.carnet, m.nombre AS empresa, "
      + "COALESCE((SELECT SUM(r.horas) FROM registros r WHERE r.practica_id=p.id),0) AS horas_hechas "
      + "FROM practicas p JOIN estudiantes e ON e.id=p.estudiante_id "
      + "JOIN empresas m ON m.id=p.empresa_id ";

    private void combos(HttpServletRequest rq) {
        // Incluimos también el tipo_carrera para que el front pueda usarlo si lo desea
        rq.setAttribute("estudiantes", Db.query("SELECT id, carnet, nombre, tipo_carrera FROM estudiantes WHERE activo = 1 ORDER BY nombre"));
        List<Map<String, Object>> listaEmpresas = Db.query("SELECT id, nombre, contacto, telefono FROM empresas WHERE activo = 1 ORDER BY nombre");
        rq.setAttribute("empresas", listaEmpresas);
    }

    @Override
    protected void doGet(HttpServletRequest rq, HttpServletResponse rs) throws ServletException, IOException {
        int id = Db.toInt(rq.getParameter("id"), 0);
        String tab = rq.getParameter("tab");
        if (tab == null || tab.isEmpty()) {
            tab = "activos";
        }
        rq.setAttribute("tab", tab);

        switch (accion(rq)) {
            case "nuevo":
                combos(rq);
                view(rq, rs, "practica_form");
                break;
            case "editar":
                combos(rq);
                rq.setAttribute("pr", Db.one("SELECT * FROM practicas WHERE id=?", id));
                view(rq, rs, "practica_form");
                break;
            case "eliminar":
                // Invocamos el Procedimiento Almacenado de eliminación lógica
                Db.update("CALL sp_eliminar_practica(?)", id);
                flash(rq, "Práctica desactivada correctamente.");
                rs.sendRedirect(rq.getContextPath() + "/practicas?tab=activos");
                break;
            case "restaurar":
                // Invocamos el Procedimiento Almacenado de restauración
                Db.update("CALL sp_restaurar_practica(?)", id);
                flash(rq, "Práctica restaurada correctamente.");
                rs.sendRedirect(rq.getContextPath() + "/practicas?tab=inactivos");
                break;
            default:
                String estado = p(rq, "estado");
                rq.setAttribute("estado", estado);

                // Definimos si filtramos activos (1) o inactivos (0)
                int activoVal = tab.equals("inactivos") ? 0 : 1;
                
                String sql = SELECT_BASE + "WHERE p.activo = ?";
                if (!estado.isEmpty()) {
                    sql += " AND p.estado = ?";
                    sql += " ORDER BY p.id DESC";
                    rq.setAttribute("lista", Db.query(sql, activoVal, estado));
                } else {
                    sql += " ORDER BY p.id DESC";
                    rq.setAttribute("lista", Db.query(sql, activoVal));
                }
                
                view(rq, rs, "practicas");
        }
    }

    @Override
    protected void doPost(HttpServletRequest rq, HttpServletResponse rs) throws ServletException, IOException {
        int id = Db.toInt(p(rq, "id"), 0);
        int est = Db.toInt(p(rq, "estudiante_id"), 0);
        int emp = Db.toInt(p(rq, "empresa_id"), 0);
        int horas = Db.toInt(p(rq, "horas_requeridas"), 0);
        String ini = p(rq, "fecha_inicio"), fin = p(rq, "fecha_fin");
        String tutor = p(rq, "tutor");
        String estado = p(rq, "estado");

        // LÓGICA AUTOMÁTICA DE HORAS SEGÚN TIPO DE CARRERA SI NO SE ESPECIFICÓ
        if (horas <= 0 && est > 0) {
            Map<String, Object> estudiante = Db.one("SELECT tipo_carrera FROM estudiantes WHERE id=?", est);
            if (estudiante != null && estudiante.get("tipo_carrera") != null) {
                String tipo = estudiante.get("tipo_carrera").toString();
                horas = tipo.equals("INGENIERIA") ? 650 : 480;
            } else {
                horas = 480; // Valor por defecto si es NULL
            }
        } else if (horas <= 0) {
            horas = 480; // Fallback por defecto general
        }

        if (est == 0 || emp == 0 || ini.isEmpty()) {
            flash(rq, "Completa estudiante, empresa y fecha de inicio.");
        } else if (!fin.isEmpty() && fin.compareTo(ini) < 0) {
            flash(rq, "La fecha de fin no puede ser anterior a la de inicio.");
        } else {
            try {
                Date dIni = Date.valueOf(ini);
                Date dFin = fin.isEmpty() ? null : Date.valueOf(fin);
                
                if (id == 0) {
                    Db.update("CALL sp_iniciar_practica(?, ?, ?, ?, ?)", est, emp, tutor, dIni, horas);
                    flash(rq, "Práctica iniciada correctamente.");
                } else {
                    Db.update("UPDATE practicas SET estudiante_id=?, empresa_id=?, tutor=?, fecha_inicio=?, fecha_fin=?, horas_requeridas=?, estado=? WHERE id=?",
                        est, emp, tutor, dIni, dFin, horas, estado, id);
                    flash(rq, "Práctica actualizada correctamente.");
                }
            } catch (RuntimeException ex) {
                flash(rq, "No se pudo guardar la práctica: " + ex.getMessage());
            }
        }
        rs.sendRedirect(rq.getContextPath() + "/practicas");
    }
}