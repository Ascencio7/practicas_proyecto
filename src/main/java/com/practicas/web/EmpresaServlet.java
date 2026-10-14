package com.practicas.web;

import com.practicas.util.Db;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;
import java.util.Map;

@WebServlet("/empresas")
public class EmpresaServlet extends BaseServlet {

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
                    view(rq, rs, "empresa_form");
                    break;
                    
                case "editar":
                    Map<String, Object> empresa = Db.one("SELECT * FROM empresas WHERE id=?", id);
                    if (empresa == null || empresa.isEmpty()) {
                        flash(rq, "La empresa solicitada no existe.");
                        rs.sendRedirect(rq.getContextPath() + "/empresas");
                        return;
                    }
                    rq.setAttribute("e", empresa);
                    view(rq, rs, "empresa_form");
                    break;
                    
                case "eliminar":
                    try {
                        // Invocamos el SP de eliminación lógica
                        Db.update("CALL sp_eliminar_empresa(?)", id);
                        flash(rq, "Empresa desactivada exitosamente.");
                    } catch (Exception ex) {
                        flash(rq, "No se pudo desactivar la empresa.");
                    }
                    rs.sendRedirect(rq.getContextPath() + "/empresas?tab=activos");
                    break;
                    
                case "restaurar":
                    try {
                        // Invocamos el SP de restauración
                        Db.update("CALL sp_restaurar_empresa(?)", id);
                        flash(rq, "Empresa restaurada exitosamente.");
                    } catch (Exception ex) {
                        flash(rq, "No se pudo restaurar la empresa.");
                    }
                    rs.sendRedirect(rq.getContextPath() + "/empresas?tab=inactivos");
                    break;
                    
                default:
                    String q = p(rq, "q");
                    rq.setAttribute("q", q);
                    
                    int activoVal = tab.equals("inactivos") ? 0 : 1;
                    String sql = "SELECT * FROM empresas WHERE activo = ?";
                    List<Map<String, Object>> lista;
                    
                    if (q != null && !q.isEmpty()) {
                        sql += " AND nombre LIKE ? ORDER BY nombre";
                        lista = Db.query(sql, activoVal, "%" + q + "%");
                    } else {
                        sql += " ORDER BY nombre";
                        lista = Db.query(sql, activoVal);
                    }
                    
                    rq.setAttribute("lista", lista);
                    view(rq, rs, "empresas");
            }
        } catch (Exception e) {
            e.printStackTrace();
            flash(rq, "Ocurrió un error en el sistema.");
            rs.sendRedirect(rq.getContextPath() + "/dashboard");
        }
    }

    @Override
    protected void doPost(HttpServletRequest rq, HttpServletResponse rs) throws ServletException, IOException {
        int id = Db.toInt(p(rq, "id"), 0);
        String nombre = p(rq, "nombre");
        String contacto = p(rq, "contacto");
        String correo = p(rq, "correo");
        String telefono = p(rq, "telefono");
        String direccion = p(rq, "direccion");

        if (nombre.isEmpty()) {
            flash(rq, "El nombre de la empresa es obligatorio.");
            rs.sendRedirect(rq.getContextPath() + "/empresas?accion=" + (id == 0 ? "nuevo" : "editar&id=" + id));
            return;
        }

        try {
            if (id == 0) {
                Db.update("INSERT INTO empresas (nombre, contacto, correo, telefono, direccion, activo) VALUES (?, ?, ?, ?, ?, TRUE)",
                    nombre, contacto, correo, telefono, direccion);
                flash(rq, "Empresa registrada exitosamente.");
            } else {
                Db.update("UPDATE empresas SET nombre=?, contacto=?, correo=?, telefono=?, direccion=? WHERE id=?",
                    nombre, contacto, correo, telefono, direccion, id);
                flash(rq, "Empresa actualizada exitosamente.");
            }
            rs.sendRedirect(rq.getContextPath() + "/empresas");
        } catch (Exception ex) {
            ex.printStackTrace();
            flash(rq, "No se pudo guardar la empresa: verifique los datos ingresados.");
            rs.sendRedirect(rq.getContextPath() + "/empresas");
        }
    }
}