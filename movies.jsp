<%@ page import="java.sql.*, movie.DBConnection" %>
<!DOCTYPE html>
<html>
<head>
    <title>CineBook - Movies</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>
<div class="nav">
    <strong>CineVerse</strong>
    <div>
        <a href="movies.jsp">Movies</a>
        <a href="history.jsp">Booking History</a>
    </div>
</div>

<div class="box">
    <h2>Movies</h2>
    <form method="get" action="movies.jsp">
        <input type="text" name="search" placeholder="Search by title or genre..."
               value="<%= request.getParameter("search") != null ? request.getParameter("search") : "" %>">
        <button type="submit" class="btn">Search</button>
        <a href="movies.jsp" class="btn btn-gray">Reset</a>
    </form>

    <%
        String search = request.getParameter("search");
        try (Connection conn = DBConnection.getConnection()) {
            String sql = "SELECT * FROM movies";
            if (search != null && !search.trim().isEmpty()) {
                sql += " WHERE title LIKE ? OR genre LIKE ?";
            }
            PreparedStatement ps = conn.prepareStatement(sql);
            if (search != null && !search.trim().isEmpty()) {
                ps.setString(1, "%" + search.trim() + "%");
                ps.setString(2, "%" + search.trim() + "%");
            }
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                int movieId = rs.getInt("movie_id");
    %>
    <div class="card">
        <div>
            <strong><%= rs.getString("title") %></strong> (<%= rs.getString("genre") %>)<br>
            Price per seat: Rs. <%= rs.getDouble("price") %>
        </div>
        <form method="get" action="seats.jsp" style="margin:0;">
            <input type="hidden" name="movieId" value="<%= movieId %>">
            <select name="theatreId">
                <%
                    ResultSet tRs = conn.createStatement().executeQuery("SELECT * FROM theatres");
                    while (tRs.next()) {
                %>
                    <option value="<%= tRs.getInt("theatre_id") %>">
                        <%= tRs.getString("name") %> - <%= tRs.getString("location") %>
                    </option>
                <% } %>
            </select>
            <button type="submit" class="btn">Select Seats</button>
        </form>
    </div>
    <%
            }
        } catch (Exception e) {
            out.println("<p class='err'>Error: " + e.getMessage() + "</p>");
        }
    %>
</div>
</body>
</html>