package com.practicas.util;

import java.sql.*;
import java.util.*;

/** Acceso a MySQL en la nube (Aiven). */
public class Db {

    private static final String URL = "jdbc:mysql://mysql-22662c22-sistema-practicas.h.aivencloud.com:25663/practicas_db"
            + "?useUnicode=true&characterEncoding=UTF-8&useSSL=true&sslMode=REQUIRED"
            + "&allowPublicKeyRetrieval=true&serverTimezone=America/El_Salvador";
    private static final String USER = "avnadmin";
    private static final String PASS = "AVNS_6u0PHC0XCjsWGkq2wd1";   // Contraseña de Aiven

    static {
        try { Class.forName("com.mysql.cj.jdbc.Driver"); }
        catch (ClassNotFoundException e) { throw new RuntimeException(e); }
    }

    private static Connection get() throws SQLException {
        return DriverManager.getConnection(URL, USER, PASS);
    }

    private static void bind(PreparedStatement ps, Object[] params) throws SQLException {
        for (int i = 0; i < params.length; i++) ps.setObject(i + 1, params[i]);
    }

    /** SELECT: devuelve una lista de filas (cada fila es un Map columna -> valor). */
    public static List<Map<String, Object>> query(String sql, Object... params) {
        try (Connection c = get(); PreparedStatement ps = c.prepareStatement(sql)) {
            bind(ps, params);
            try (ResultSet rs = ps.executeQuery()) {
                ResultSetMetaData md = rs.getMetaData();
                List<Map<String, Object>> list = new ArrayList<>();
                while (rs.next()) {
                    Map<String, Object> row = new LinkedHashMap<>();
                    for (int i = 1; i <= md.getColumnCount(); i++)
                        row.put(md.getColumnLabel(i), rs.getObject(i));
                    list.add(row);
                }
                return list;
            }
        } catch (SQLException e) { throw new RuntimeException(e.getMessage(), e); }
    }

    /** SELECT de una sola fila (o null). */
    public static Map<String, Object> one(String sql, Object... params) {
        List<Map<String, Object>> l = query(sql, params);
        return l.isEmpty() ? null : l.get(0);
    }

    /** INSERT / UPDATE / DELETE. */
    public static int update(String sql, Object... params) {
        try (Connection c = get(); PreparedStatement ps = c.prepareStatement(sql)) {
            bind(ps, params);
            return ps.executeUpdate();
        } catch (SQLException e) { throw new RuntimeException(e.getMessage(), e); }
    }

    public static int toInt(String s, int def) {
        try { return Integer.parseInt(s.trim()); } catch (Exception e) { return def; }
    }
}