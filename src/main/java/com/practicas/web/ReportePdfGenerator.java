package com.practicas.web;

import com.lowagie.text.Chunk;
import com.lowagie.text.Document;
import com.lowagie.text.DocumentException;
import com.lowagie.text.Font;
import com.lowagie.text.FontFactory;
import com.lowagie.text.PageSize;
import com.lowagie.text.Paragraph;
import com.lowagie.text.Phrase;
import com.lowagie.text.pdf.PdfPCell;
import com.lowagie.text.pdf.PdfPTable;
import com.lowagie.text.pdf.PdfWriter;
import com.practicas.util.Db;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.awt.Color;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.text.DecimalFormat;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Map;
import java.util.logging.Level;
import java.util.logging.Logger;

public class ReportePdfGenerator {

    private static final Logger LOGGER = Logger.getLogger(ReportePdfGenerator.class.getName());
    private static final Color NAVY = new Color(23, 37, 84);
    private static final Color MUTED = new Color(100, 116, 139);
    private static final Color HEADER_BACKGROUND = new Color(239, 246, 255);

    public void generate(HttpServletRequest rq, HttpServletResponse rs)
            throws IOException {
        String tipo = parameter(rq, "tipo");
        if (!List.of("general", "avance", "empresa", "bitacora").contains(tipo)) {
            rs.sendError(HttpServletResponse.SC_BAD_REQUEST, "Tipo de reporte no válido.");
            return;
        }

        try {
            ByteArrayOutputStream output = new ByteArrayOutputStream();
            Document document = new Document(
                    "general".equals(tipo) || "empresa".equals(tipo)
                            ? PageSize.A4.rotate() : PageSize.A4,
                    32, 32, 34, 34);
            PdfWriter.getInstance(document, output);
            document.open();
            addHeading(document, reportTitle(tipo));

            switch (tipo) {
                case "general" -> addGeneralReport(document, rq);
                case "avance" -> addProgressReport(document, rq, rs);
                case "empresa" -> addCompanyReport(document, rq, rs);
                case "bitacora" -> addActivityReport(document, rq, rs);
                default -> throw new IllegalStateException("Tipo de reporte no soportado.");
            }

            if (rs.getStatus() != HttpServletResponse.SC_OK) {
                document.close();
                return;
            }
            if (rs.isCommitted()) {
                document.close();
                return;
            }
            document.close();
            byte[] pdf = output.toByteArray();
            String filename = "reporte-" + tipo + "-"
                    + LocalDate.now().format(DateTimeFormatter.BASIC_ISO_DATE) + ".pdf";
            rs.setContentType("application/pdf");
            rs.setHeader("Content-Disposition", "attachment; filename=\"" + filename + "\"");
            rs.setContentLength(pdf.length);
            rs.getOutputStream().write(pdf);
        } catch (RuntimeException ex) {
            LOGGER.log(Level.SEVERE, "No se pudo generar el reporte PDF.", ex);
            if (!rs.isCommitted()) {
                rs.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                        "No fue posible generar el reporte PDF.");
            }
        }
    }

    private void addGeneralReport(Document document, HttpServletRequest rq)
            throws DocumentException {
        String estado = parameter(rq, "estado");
        String tipoCarrera = parameter(rq, "tipo_carrera");
        document.add(new Paragraph("Estado: " + (estado.isEmpty() ? "Todos" : estado)
                + "    |    Nivel: " + (tipoCarrera.isEmpty() ? "Todos" : tipoCarrera),
                font(10, Font.NORMAL, MUTED)));

        List<Map<String, Object>> rows = Db.query(
                "CALL sp_reporte_general_practicas(?, ?)", estado, tipoCarrera);
        PdfPTable table = table(new float[]{1.05f, 1.15f, 1.1f, 1f, 1.05f, 1f, .65f, .8f});
        addHeader(table, "Carnet / Estudiante", "Carrera", "Empresa", "Tutor",
                "Periodo", "Horas hechas / requeridas", "Avance", "Estado");
        for (Map<String, Object> row : rows) {
            addCell(table, value(row, "carnet") + "\n" + value(row, "estudiante"));
            addCell(table, value(row, "tipo_carrera") + "\n" + value(row, "carrera"));
            addCell(table, value(row, "empresa"));
            addCell(table, value(row, "tutor"));
            addCell(table, value(row, "fecha_inicio") + " - "
                    + (row.get("fecha_fin") == null ? "En curso" : value(row, "fecha_fin")));
            addCell(table, hours(row.get("horas_hechas")) + " / "
                    + hours(row.get("horas_requeridas")) + " h\nFaltan "
                    + hours(row.get("horas_faltantes")) + " h");
            addCell(table, hours(row.get("porcentaje_avance")) + "%");
            addCell(table, value(row, "estado"));
        }
        addTableOrEmpty(document, table, rows.size(), "No hay prácticas para los filtros seleccionados.");
    }

    private void addProgressReport(Document document, HttpServletRequest rq, HttpServletResponse rs)
            throws DocumentException, IOException {
        int practicaId = Db.toInt(parameter(rq, "practica"), 0);
        if (practicaId <= 0) {
            rs.sendError(HttpServletResponse.SC_BAD_REQUEST, "Debe indicar una práctica válida.");
            return;
        }

        Map<String, Object> report = Db.one(
                "CALL sp_reporte_avance_practica(?)", practicaId);
        if (report == null) {
            rs.sendError(HttpServletResponse.SC_NOT_FOUND, "No se encontró la práctica solicitada.");
            return;
        }
        addInfoTable(document,
                "Práctica", value(report, "practica_id"),
                "Estudiante", value(report, "estudiante") + " (" + value(report, "carnet") + ")",
                "Tipo de carrera", value(report, "tipo_carrera"),
                "Correo / teléfono", value(report, "correo_estudiante") + " / "
                        + value(report, "telefono_estudiante"),
                "Empresa / contacto", value(report, "empresa") + " / "
                        + value(report, "contacto_empresa"),
                "Tutor / teléfono empresa", value(report, "tutor") + " / "
                        + value(report, "telefono_empresa"),
                "Periodo", period(report),
                "Estado", value(report, "estado"),
                "Horas realizadas", hours(report.get("horas_hechas")) + " h",
                "Horas pendientes", hours(report.get("horas_faltantes")) + " h",
                "Horas requeridas", hours(report.get("horas_requeridas")) + " h",
                "Avance", hours(report.get("porcentaje_avance")) + "%");

        document.add(Chunk.NEWLINE);
        addSectionTitle(document, "Historial de horas");
        List<Map<String, Object>> rows = Db.query(
                "CALL sp_reporte_bitacora_detallada(?)", practicaId);
        PdfPTable table = table(new float[]{1, .7f, 4});
        addHeader(table, "Fecha", "Horas", "Actividad");
        double total = 0;
        for (Map<String, Object> row : rows) {
            addCell(table, value(row, "fecha"));
            addCell(table, hours(row.get("horas")));
            addCell(table, value(row, "actividad"));
            total += number(row.get("horas"));
        }
        if (!rows.isEmpty()) {
            addCell(table, "Total registrado", true);
            addCell(table, hours(total) + " h", true);
            addCell(table, "", true);
        }
        addTableOrEmpty(document, table, rows.size(), "Esta práctica todavía no tiene horas registradas.");
    }

    private void addCompanyReport(Document document, HttpServletRequest rq, HttpServletResponse rs)
            throws DocumentException, IOException {
        int empresaId = Db.toInt(parameter(rq, "empresa"), 0);
        if (empresaId <= 0) {
            rs.sendError(HttpServletResponse.SC_BAD_REQUEST, "Debe indicar una empresa válida.");
            return;
        }
        Map<String, Object> company = Db.one(
                "SELECT id, nombre, contacto, correo, telefono, direccion FROM empresas WHERE id=?",
                empresaId);
        if (company == null) {
            rs.sendError(HttpServletResponse.SC_NOT_FOUND, "No se encontró la empresa solicitada.");
            return;
        }

        addInfoTable(document,
                "Empresa", value(company, "nombre"),
                "Contacto", value(company, "contacto"),
                "Correo", value(company, "correo"),
                "Teléfono", value(company, "telefono"),
                "Dirección", value(company, "direccion"));

        List<Map<String, Object>> rows = Db.query(
                "CALL sp_reporte_practicas_por_empresa(?)", empresaId);
        PdfPTable table = table(new float[]{.65f, 1.3f, 1, 1, 1, 1.1f, .8f});
        addHeader(table, "Práctica", "Carnet / Estudiante", "Nivel", "Tutor",
                "Inicio", "Horas hechas / requeridas", "Estado");
        for (Map<String, Object> row : rows) {
            addCell(table, "#" + value(row, "practica_id"));
            addCell(table, value(row, "carnet") + "\n" + value(row, "estudiante"));
            addCell(table, value(row, "tipo_carrera"));
            addCell(table, value(row, "tutor"));
            addCell(table, value(row, "fecha_inicio"));
            addCell(table, hours(row.get("horas_hechas")) + " / "
                    + hours(row.get("horas_requeridas")) + " h");
            addCell(table, value(row, "estado"));
        }
        addTableOrEmpty(document, table, rows.size(),
                "No hay prácticas activas registradas para esta empresa.");
    }

    private void addActivityReport(Document document, HttpServletRequest rq, HttpServletResponse rs)
            throws DocumentException, IOException {
        int practicaId = Db.toInt(parameter(rq, "practica"), 0);
        if (practicaId <= 0) {
            rs.sendError(HttpServletResponse.SC_BAD_REQUEST, "Debe indicar una práctica válida.");
            return;
        }
        Map<String, Object> practice = Db.one(
                "SELECT p.id, p.fecha_inicio, p.fecha_fin, p.horas_requeridas, "
              + "p.estado, p.tutor, e.nombre AS estudiante, e.carnet, m.nombre AS empresa "
              + "FROM practicas p "
              + "JOIN estudiantes e ON e.id = p.estudiante_id "
              + "JOIN empresas m ON m.id = p.empresa_id WHERE p.id = ?", practicaId);
        if (practice == null) {
            rs.sendError(HttpServletResponse.SC_NOT_FOUND, "No se encontró la práctica solicitada.");
            return;
        }
        addInfoTable(document,
                "Práctica", "#" + value(practice, "id"),
                "Estudiante", value(practice, "estudiante") + " (" + value(practice, "carnet") + ")",
                "Empresa", value(practice, "empresa"),
                "Periodo", period(practice),
                "Estado", value(practice, "estado"),
                "Tutor", value(practice, "tutor"));

        List<Map<String, Object>> rows = Db.query(
                "CALL sp_reporte_bitacora_detallada(?)", practicaId);
        PdfPTable table = table(new float[]{1, .7f, 4});
        addHeader(table, "Fecha", "Horas", "Actividad");
        double total = 0;
        for (Map<String, Object> row : rows) {
            addCell(table, value(row, "fecha"));
            addCell(table, hours(row.get("horas")));
            addCell(table, value(row, "actividad"));
            total += number(row.get("horas"));
        }
        if (!rows.isEmpty()) {
            addCell(table, "Total registrado", true);
            addCell(table, hours(total) + " h", true);
            addCell(table, "", true);
        }
        addTableOrEmpty(document, table, rows.size(),
                "Esta práctica todavía no tiene registros en su bitácora.");
    }

    private void addHeading(Document document, String title) throws DocumentException {
        Paragraph heading = new Paragraph(title, font(18, Font.BOLD, NAVY));
        heading.setSpacingAfter(5);
        document.add(heading);
        Paragraph generated = new Paragraph(
                "Generado el " + LocalDate.now().format(DateTimeFormatter.ISO_LOCAL_DATE),
                font(9, Font.NORMAL, MUTED));
        generated.setSpacingAfter(14);
        document.add(generated);
    }

    private void addSectionTitle(Document document, String title) throws DocumentException {
        Paragraph section = new Paragraph(title, font(12, Font.BOLD, NAVY));
        section.setSpacingAfter(7);
        document.add(section);
    }

    private void addInfoTable(Document document, String... pairs) throws DocumentException {
        PdfPTable table = table(new float[]{1, 2.6f});
        for (int i = 0; i + 1 < pairs.length; i += 2) {
            addCell(table, pairs[i], true);
            addCell(table, pairs[i + 1]);
        }
        table.setSpacingAfter(12);
        document.add(table);
    }

    private void addHeader(PdfPTable table, String... labels) {
        for (String label : labels) {
            PdfPCell cell = new PdfPCell(new Phrase(label, font(9, Font.BOLD, NAVY)));
            cell.setBackgroundColor(HEADER_BACKGROUND);
            cell.setPadding(7);
            table.addCell(cell);
        }
        table.setHeaderRows(1);
    }

    private void addCell(PdfPTable table, String text) {
        addCell(table, text, false);
    }

    private void addCell(PdfPTable table, String text, boolean emphasized) {
        PdfPCell cell = new PdfPCell(new Phrase(text, font(
                9, emphasized ? Font.BOLD : Font.NORMAL, NAVY)));
        cell.setPadding(6);
        table.addCell(cell);
    }

    private void addTableOrEmpty(Document document, PdfPTable table, int rowCount, String emptyMessage)
            throws DocumentException {
        if (rowCount == 0) {
            Paragraph empty = new Paragraph(emptyMessage, font(10, Font.NORMAL, MUTED));
            empty.setSpacingBefore(5);
            document.add(empty);
        } else {
            document.add(table);
        }
    }

    private PdfPTable table(float[] widths) throws DocumentException {
        PdfPTable table = new PdfPTable(widths);
        table.setWidthPercentage(100);
        table.setSplitRows(true);
        table.setSpacingBefore(10);
        return table;
    }

    private Font font(float size, int style, Color color) {
        return FontFactory.getFont(FontFactory.HELVETICA, size, style, color);
    }

    private String reportTitle(String tipo) {
        return switch (tipo) {
            case "general" -> "Reporte General de Prácticas";
            case "avance" -> "Reporte de Avance de Práctica";
            case "empresa" -> "Reporte de Prácticas por Empresa";
            case "bitacora" -> "Bitácora Detallada de Práctica";
            default -> "Reporte";
        };
    }

    private String value(Map<String, Object> row, String key) {
        Object value = row.get(key);
        return value == null ? "—" : value.toString();
    }

    private String period(Map<String, Object> row) {
        return value(row, "fecha_inicio") + " - "
                + (row.get("fecha_fin") == null ? "En curso" : value(row, "fecha_fin"));
    }

    private String hours(Object value) {
        return new DecimalFormat("0.#").format(number(value));
    }

    private double number(Object value) {
        return value instanceof Number number ? number.doubleValue() : 0;
    }

    private String parameter(HttpServletRequest request, String name) {
        String value = request.getParameter(name);
        return value == null ? "" : value.trim();
    }
}
