package com.practicas.web;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;
import java.io.IOException;

/** Utilidades comunes para todos los servlets. */
public abstract class BaseServlet extends HttpServlet {

    protected void view(HttpServletRequest rq, HttpServletResponse rs, String jsp)
            throws ServletException, IOException {
        rq.getRequestDispatcher("/WEB-INF/jsp/" + jsp + ".jsp").forward(rq, rs);
    }

    /** Mensaje que se muestra una sola vez en la siguiente página. */
    protected void flash(HttpServletRequest rq, String msg) {
        rq.getSession().setAttribute("msg", msg);
    }

    protected String accion(HttpServletRequest rq) {
        String a = rq.getParameter("accion");
        return a == null ? "listar" : a;
    }

    protected String p(HttpServletRequest rq, String name) {
        String v = rq.getParameter(name);
        return v == null ? "" : v.trim();
    }
}
