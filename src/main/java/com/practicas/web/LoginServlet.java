package com.practicas.web;

import com.practicas.util.Db;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.Map;

@WebServlet("/login")
public class LoginServlet extends BaseServlet {

    @Override
    protected void doGet(HttpServletRequest rq, HttpServletResponse rs) throws ServletException, IOException {
        if ("salir".equals(rq.getParameter("accion"))) {
            rq.getSession().invalidate();
            rs.sendRedirect(rq.getContextPath() + "/login");
            return;
        }
        view(rq, rs, "login");
    }

    @Override
    protected void doPost(HttpServletRequest rq, HttpServletResponse rs) throws ServletException, IOException {
        String usuario = p(rq, "usuario");
        String clave = rq.getParameter("clave");
        
        // Llamada al procedimiento almacenado sp_autenticar_usuario
        Map<String, Object> u = Db.one("CALL sp_autenticar_usuario(?, ?)", usuario, clave);
        
        if (u == null || u.isEmpty()) {
            rq.setAttribute("error", "Usuario o contraseña incorrectos.");
            view(rq, rs, "login");
        } else {
            HttpSession session = rq.getSession();
            session.setAttribute("usuario", u.get("nombre"));
            session.setAttribute("usuario_id", u.get("id"));
            rs.sendRedirect(rq.getContextPath() + "/dashboard");
        }
    }
}