/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package com.practicas.web;

import com.practicas.util.Db;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;
import java.util.Map;

/**
 *
 * @author Emir Alvarado
 */

/**
 * URLs soportadas:
 *   /reportes?tipo=general                          -> Reporte general de prácticas
 *   /reportes?tipo=general&estado=EN_CURSO          -> Filtrado por estado
 *   /reportes?tipo=general&tipo_carrera=INGENIERIA  -> Filtrado por tipo de carrera
 *   /reportes?tipo=avance&practica=ID               -> Reporte de avance de una práctica
 *   /reportes?tipo=empresa&empresa=ID               -> Reporte de pasantes por empresa
 *   /reportes?tipo=bitacora&practica=ID             -> Bitácora detallada de una práctica
 *   /reportes?formato=pdf&tipo=...                  -> Descarga PDF del reporte solicitado
 *   /reportes                                       -> Menú principal de reportes
 */
@WebServlet("/reportes")
public class ReporteServlet extends BaseServlet {

    @Override
    protected void doGet(HttpServletRequest rq, HttpServletResponse rs)
            throws ServletException, IOException {

        if ("pdf".equals(p(rq, "formato"))) {
            new ReportePdfGenerator().generate(rq, rs);
            return;
        }

        String tipo = p(rq, "tipo");

        try {
            switch (tipo) {

              
                // Reporte General de Prácticas con filtros

                case "general": {
                    String estado      = p(rq, "estado");
                    String tipoCarrera = p(rq, "tipo_carrera");

                    /*Se envían cadenas vacías cuando no hay filtro: el SP las
                     interpreta como "sin filtro" (p_estado = '' OR ...). */
                    List<Map<String, Object>> datos = Db.query(
                        "CALL sp_reporte_general_practicas(?, ?)",
                        estado, tipoCarrera
                    );

                    rq.setAttribute("reporte", datos);
                    rq.setAttribute("estado", estado);
                    rq.setAttribute("tipoCarrera", tipoCarrera);
                    rq.setAttribute("titulo", "Reporte General de Prácticas");
                    view(rq, rs, "reporte_general");
                    break;
                }

               
                // Reporte: Avance de una práctica específica
                case "avance": {
                    int practicaId = Db.toInt(p(rq, "practica"), 0);
                    if (practicaId <= 0) {
                        flash(rq, "Debe indicar una práctica válida para el reporte de avance.");
                        rs.sendRedirect(rq.getContextPath() + "/reportes");
                        return;
                    }

                    // Encabezado — mismo SP que el reporte
                    Map<String, Object> encabezado = Db.one(
                        "CALL sp_reporte_avance_practica(?)", practicaId);
                    if (encabezado == null) {
                        flash(rq, "No se encontró la práctica seleccionada.");
                        rs.sendRedirect(rq.getContextPath() + "/reportes");
                        return;
                    }

                    // Detalle de la bitácora para complementar la vista
                    List<Map<String, Object>> bitacora = Db.query(
                        "CALL sp_reporte_bitacora_detallada(?)", practicaId);

                    rq.setAttribute("reporte", encabezado);
                    rq.setAttribute("bitacora", bitacora);
                    rq.setAttribute("titulo", "Reporte de Avance de Práctica");
                    view(rq, rs, "reporte_avance");
                    break;
                }

 
                // Reporte: Prácticas / pasantes por empresa
               
                case "empresa": {
                    int empresaId = Db.toInt(p(rq, "empresa"), 0);
                    if (empresaId <= 0) {
                        flash(rq, "Debe indicar una empresa válida para el reporte.");
                        rs.sendRedirect(rq.getContextPath() + "/reportes");
                        return;
                    }

                    List<Map<String, Object>> datos = Db.query(
                        "CALL sp_reporte_practicas_por_empresa(?)", empresaId);

                    // Nombre de la empresa para el encabezado
                    Map<String, Object> empresa = Db.one(
                        "SELECT id, nombre, contacto, correo, telefono, direccion "
                      + "FROM empresas WHERE id=?", empresaId);
                    if (empresa == null) {
                        flash(rq, "No se encontró la empresa seleccionada.");
                        rs.sendRedirect(rq.getContextPath() + "/reportes");
                        return;
                    }

                    rq.setAttribute("reporte", datos);
                    rq.setAttribute("empresa", empresa);
                    rq.setAttribute("titulo", "Reporte de Prácticas por Empresa");
                    view(rq, rs, "reporte_empresa");
                    break;
                }


                //Reporte Bitácora detallada de una práctica

                case "bitacora": {
                    int practicaId = Db.toInt(p(rq, "practica"), 0);
                    if (practicaId <= 0) {
                        flash(rq, "Debe indicar una práctica válida para la bitácora.");
                        rs.sendRedirect(rq.getContextPath() + "/reportes");
                        return;
                    }

                    List<Map<String, Object>> datos = Db.query(
                        "CALL sp_reporte_bitacora_detallada(?)", practicaId);

                    // Datos de la práctica para el encabezado
                    Map<String, Object> practica = Db.one(
                        "SELECT p.id, p.fecha_inicio, p.fecha_fin, p.horas_requeridas, "
                      + "       p.estado, p.tutor, e.nombre AS estudiante, e.carnet, "
                      + "       m.nombre AS empresa "
                      + "FROM practicas p "
                      + "JOIN estudiantes e ON e.id = p.estudiante_id "
                      + "JOIN empresas   m ON m.id = p.empresa_id "
                      + "WHERE p.id = ?", practicaId);
                    if (practica == null) {
                        flash(rq, "No se encontró la práctica seleccionada.");
                        rs.sendRedirect(rq.getContextPath() + "/reportes");
                        return;
                    }

                    rq.setAttribute("reporte", datos);
                    rq.setAttribute("practica", practica);
                    rq.setAttribute("titulo", "Bitácora Detallada de Práctica");
                    view(rq, rs, "reporte_bitacora");
                    break;
                }

                //Menú de reportes (con combos de apoyo)

                default: {
                    rq.setAttribute("practicas", Db.query(
                        "SELECT p.id, p.estado, e.nombre AS estudiante, e.carnet, "
                      + "       m.nombre AS empresa "
                      + "FROM practicas p "
                      + "JOIN estudiantes e ON e.id = p.estudiante_id "
                      + "JOIN empresas   m ON m.id = p.empresa_id "
                      + "WHERE p.activo = 1 "
                      + "ORDER BY p.id DESC"));

                    rq.setAttribute("empresas", Db.query(
                        "SELECT id, nombre FROM empresas WHERE activo = 1 ORDER BY nombre"));

                    rq.setAttribute("titulo", "Centro de Reportes");
                    view(rq, rs, "reportes");
                }
            }

        } catch (RuntimeException ex) {
            ex.printStackTrace();
            flash(rq, "Error al generar el reporte: " + ex.getMessage());
            rs.sendRedirect(rq.getContextPath() + "/dashboard");
        }
    }
}