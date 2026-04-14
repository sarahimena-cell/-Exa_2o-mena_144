<%-- 
    Document   : eliminar
    Created on : 14/04/2026, 11:08:31 AM
    Author     : Nayeli
--%>

<%@ page import="java.sql.*" %>
<%@ include file="conexion.jsp" %>
<%
    String id = request.getParameter("id");
    try {
        PreparedStatement ps = con.prepareStatement("DELETE FROM recursos_seguridad WHERE id_recurso = ?");
        ps.setString(1, id);
        ps.executeUpdate();
        response.sendRedirect("index.jsp");
    } catch (Exception e) {
        out.print("Error al eliminar: " + e.getMessage());
    }
%>
