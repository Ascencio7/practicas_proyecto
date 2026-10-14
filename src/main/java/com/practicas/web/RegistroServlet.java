package com.practicas.web;

import com.practicas.util.Db;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.math.BigDecimal;
import java.sql.Date;
import java.util.Map;

/** Bitácora de horas de una práctica utilizando Procedimiento Almacenado. URL: /registros?practica=ID */
@WebServlet("/registros")
public class RegistroServlet extends BaseServlet {

    @Override
    protected void doGet(HttpServletRequest rq, HttpServletResponse rs) throws ServletException, IOException {
        int practica = Db.toInt(rq.getParameter("practica"), 0);

        if ("eliminar".equals(accion(rq))) {
            Db.update("DELETE FROM registros WHERE id=? AND practica_id=?",
                Db.toInt(rq.getParameter("id"), 0), practica);
            flash(rq, "Registro eliminado.");
            rs.sendRedirect(rq.getContextPath() + "/registros?practica=" + practica);
            return;
        }

        Map<String, Object> pr = Db.one(
            "SELECT p.*, e.nombre AS estudiante, e.carnet, m.nombre AS empresa, "
          + "COALESCE((SELECT SUM(r.horas) FROM registros r WHERE r.practica_id=p.id),0) AS horas_hechas "
          + "FROM practicas p JOIN estudiantes e ON e.id=p.estudiante_id "
          + "JOIN empresas m ON m.id=p.empresa_id WHERE p.id=?", practica);
        if (pr == null) {
            rs.sendRedirect(rq.getContextPath() + "/practicas");
            return;
        }
        rq.setAttribute("pr", pr);
        rq.setAttribute("lista", Db.query(
            "SELECT * FROM registros WHERE practica_id=? ORDER BY fecha DESC, id DESC", practica));
        view(rq, rs, "registros");
    }

    @Override
    protected void doPost(HttpServletRequest rq, HttpServletResponse rs) throws ServletException, IOException {
        int practica = Db.toInt(p(rq, "practica"), 0);
        String fecha = p(rq, "fecha"), actividad = p(rq, "actividad");
        BigDecimal horas;
        try { 
            horas = new BigDecimal(p(rq, "horas")); 
        } catch (NumberFormatException e) { 
            horas = BigDecimal.ZERO; 
        }

        if (fecha.isEmpty() || actividad.isEmpty() || horas.signum() <= 0 || horas.compareTo(new BigDecimal("24")) > 0) {
            flash(rq, "Fecha, actividad y horas (entre 0.5 y 24) son obligatorias.");
        } else {
            try {
                // Invocación al SP sp_registrar_horas creado en la base de datos
                Db.update("CALL sp_registrar_horas(?, ?, ?, ?)", practica, Date.valueOf(fecha), horas, actividad);
                flash(rq, "Horas registradas exitosamente (verifique si la práctica ha finalizado automáticamente).");
            } catch (RuntimeException ex) {
                flash(rq, "Error al registrar horas: " + ex.getMessage());
            }
        }
        rs.sendRedirect(rq.getContextPath() + "/registros?practica=" + practica);
    }
}