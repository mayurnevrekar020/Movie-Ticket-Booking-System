<%@ page import="java.sql.*, java.util.*, movie.DBConnection" %>
<%
    int movieId = Integer.parseInt(request.getParameter("movieId"));
    int theatreId = Integer.parseInt(request.getParameter("theatreId"));
    String title = "";
    double price = 0.0;
    Set<String> booked = new HashSet<>();

    try (Connection conn = DBConnection.getConnection()) {
        PreparedStatement mPs = conn.prepareStatement("SELECT title, price FROM movies WHERE movie_id=?");
        mPs.setInt(1, movieId);
        ResultSet mRs = mPs.executeQuery();
        if (mRs.next()) {
            title = mRs.getString("title");
            price = mRs.getDouble("price");
        }

        PreparedStatement bPs = conn.prepareStatement(
            "SELECT seats FROM bookings WHERE movie_id=? AND theatre_id=? AND status='BOOKED'"
        );
        bPs.setInt(1, movieId);
        bPs.setInt(2, theatreId);
        ResultSet bRs = bPs.executeQuery();
        while (bRs.next()) {
            for (String s : bRs.getString("seats").split(",")) {
                booked.add(s.trim());
            }
        }
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Select Seats</title>
    <link rel="stylesheet" href="style.css">
    <script>
        function calcPrice() {
            const unit = <%= price %>;
            const count = document.querySelectorAll('input[name="seats"]:checked').length;
            document.getElementById("total").innerText = (count * unit).toFixed(2);
        }
    </script>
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
    <h2><%= title %> (Rs. <%= price %> / seat)</h2>
    <% if ("1".equals(request.getParameter("error"))) { %>
        <p class="err">Please select at least one seat.</p>
    <% } %>

    <form method="post" action="MovieServlet">
        <input type="hidden" name="action" value="book">
        <input type="hidden" name="movieId" value="<%= movieId %>">
        <input type="hidden" name="theatreId" value="<%= theatreId %>">
        <input type="hidden" name="price" value="<%= price %>">

        <div class="seats">
            <%
                String[] rows = {"A", "B", "C"};
                for (String r : rows) {
                    for (int c = 1; c <= 5; c++) {
                        String code = r + c;
                        if (booked.contains(code)) {
            %>
                <label class="seat taken"><%= code %></label>
            <%          } else { %>
                <label class="seat">
                    <input type="checkbox" name="seats" value="<%= code %>" onchange="calcPrice()"> <%= code %>
                </label>
            <%          }
                    }
                }
            %>
        </div>

        <p>Estimated Total: <strong>Rs. <span id="total">0.00</span></strong></p>
        <input type="text" name="customerName" placeholder="Your Name" required>
        <button type="submit" class="btn">Confirm Booking</button>
    </form>
</div>
</body>
</html>