<%@ page import="java.sql.*, movie.DBConnection" %>
<!DOCTYPE html>
<html>
<head>
    <title>Booking History</title>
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
    <h2>Booking History</h2>
    <table>
        <tr>
            <th>ID</th><th>Customer</th><th>Movie</th><th>Theatre</th><th>Seats</th><th>Total</th><th>Status</th><th>Action</th>
        </tr>
        <%
            String sql = "SELECT b.booking_id, b.customer_name, m.title, t.name AS tname, b.seats, b.total_price, b.status " +
                         "FROM bookings b JOIN movies m ON b.movie_id=m.movie_id JOIN theatres t ON b.theatre_id=t.theatre_id " +
                         "ORDER BY b.booking_id DESC";
            try (Connection conn = DBConnection.getConnection();
                 ResultSet rs = conn.createStatement().executeQuery(sql)) {
                while (rs.next()) {
                    int id = rs.getInt("booking_id");
                    String status = rs.getString("status");
        %>
        <tr>
            <td>#<%= id %></td>
            <td><%= rs.getString("customer_name") %></td>
            <td><%= rs.getString("title") %></td>
            <td><%= rs.getString("tname") %></td>
            <td><%= rs.getString("seats") %></td>
            <td>Rs. <%= rs.getDouble("total_price") %></td>
            <td><%= status %></td>
            <td>
                <% if ("BOOKED".equals(status)) { %>
                    <form method="post" action="MovieServlet" style="margin:0;">
                        <input type="hidden" name="action" value="cancel">
                        <input type="hidden" name="bookingId" value="<%= id %>">
                        <button type="submit" class="btn btn-gray">Cancel</button>
                    </form>
                <% } else { %>
                    -
                <% } %>
            </td>
        </tr>
        <%
                }
            }
        %>
    </table>
</div>
</body>
</html>