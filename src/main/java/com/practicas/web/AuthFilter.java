package com.practicas.web;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.*;
import java.io.IOException;

/** Obliga a iniciar sesión para entrar a cualquier página (excepto login y css). */
@WebFilter("/*")
public class AuthFilter implements Filter {

    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest rq = (HttpServletRequest) req;
        HttpServletResponse rs = (HttpServletResponse) res;
        rq.setCharacterEncoding("UTF-8");
        rq.setAttribute("ctx", rq.getContextPath());   // ${ctx} disponible en los JSP

        String path = rq.getRequestURI().substring(rq.getContextPath().length());
        boolean publico = path.startsWith("/login") || path.startsWith("/registro-sesion")  || path.startsWith("/css/");
        HttpSession s = rq.getSession(false);
        boolean logueado = s != null && s.getAttribute("usuario") != null;

        if (publico || logueado) chain.doFilter(req, res);
        else rs.sendRedirect(rq.getContextPath() + "/login");
    }
}
