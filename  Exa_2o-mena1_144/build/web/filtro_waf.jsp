<%-- 
    Document   : filtro_waf
    Created on : 14/04/2026, 11:11:46 AM
    Author     : Nayeli
--%>

<%@ page import="java.sql.*, java.util.*, java.util.regex.*" %>
<%@page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // Configuración de tu BD actual según tus capturas
    String dbUrl = "jdbc:mysql://localhost:3307/examen_apti"; // Cambiado a 3306 que es el estándar
    String dbUser = "root";
    String dbPass = "";

    // 1. Patrones de ataque
    String[] blacklistedPatterns = {
        "(?i)<script.*?>.*?</script.*?>", 
        "(?i)UNION\\s+SELECT",             
        "(?i)OR\\s+['\"]?\\d+['\"]?\\s*=\\s*['\"]?\\d+['\"]?", 
        "(?i)DROP\\s+TABLE",               
        "(?i)javascript:"                  
    };

    // 2. Análisis de parámetros
    Enumeration<String> paramNames = request.getParameterNames();
    boolean attackDetected = false;
    String offendingPayload = "";

    while (paramNames.hasMoreElements()) {
        String paramName = paramNames.nextElement();
        String paramValue = request.getParameter(paramName);

        for (String pattern : blacklistedPatterns) {
            if (paramValue != null && Pattern.compile(pattern).matcher(paramValue).find()) {
                attackDetected = true;
                offendingPayload = paramName + "=" + paramValue;
                break;
            }
        }
        if (attackDetected) break;
    }

    // 3. Bloqueo y Registro
    if (attackDetected) {
        try {
            Class.forName("com.mysql.jdbc.Driver"); // Driver actualizado para MySQL
            Connection conn = DriverManager.getConnection(dbUrl, dbUser, dbPass);
            // Asegúrate de crear la tabla t_sucesos en tu BD
            String sql = "INSERT INTO t_sucesos (ip_address, payload, attack_type) VALUES (?, ?, ?)";
            PreparedStatement pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, request.getRemoteAddr());
            pstmt.setString(2, offendingPayload);
            pstmt.setString(3, "Intento detectado en AdminSafe");
            pstmt.executeUpdate();
            conn.close();
        } catch (Exception e) {
        // CAMBIA ESTO TEMPORALMENTE para ver el error real en la página de Acceso Denegado
        out.println("<p style='color:gray;'>Error técnico para Sarahi: " + e.getMessage() + "</p>");
        e.printStackTrace(); 
    }

        out.println("<div style='text-align:center; margin-top:50px; font-family:sans-serif;'>");
        out.println("<h1 style='color:red;'>⚠️ ACCESO DENEGADO</h1>");
        out.println("<hr style='width:50%'>");
        out.println("<h3>AdminSafe: Plataforma Segura</h3>");
        out.println("<p>Tu actividad ha sido registrada por motivos de seguridad.</p>");
        out.println("</div>");
        return; 
    }
%>
