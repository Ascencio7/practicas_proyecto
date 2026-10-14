package com.practicas.web;

import com.practicas.util.Db;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/dashboard")
public class DashboardServlet extends BaseServlet {

    @Override
    protected void doGet(HttpServletRequest rq, HttpServletResponse rs) throws ServletException, IOException {
        rq.setAttribute("t", Db.one(
            "SELECT (SELECT COUNT(*) FROM estudiantes) AS estudiantes,"
          + " (SELECT COUNT(*) FROM empresas) AS empresas,"
          + " (SELECT COUNT(*) FROM practicas WHERE estado='EN_CURSO') AS en_curso,"
          + " (SELECT COUNT(*) FROM practicas WHERE estado='FINALIZADA') AS finalizadas,"
          + " (SELECT COALESCE(SUM(horas),0) FROM registros) AS horas"));
        rq.setAttribute("recientes", Db.query(
            "SELECT r.fecha, r.horas, r.actividad, e.nombre AS estudiante, p.id AS practica_id "
          + "FROM registros r JOIN practicas p ON p.id=r.practica_id "
          + "JOIN estudiantes e ON e.id=p.estudiante_id "
          + "ORDER BY r.fecha DESC, r.id DESC LIMIT 5"));
        view(rq, rs, "dashboard");
    }
}
