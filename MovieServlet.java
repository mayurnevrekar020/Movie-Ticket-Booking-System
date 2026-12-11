package movie;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/MovieServlet")
public class MovieServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String action = req.getParameter("action");

        try (Connection conn = DBConnection.getConnection()) {
            if ("book".equals(action)) {
                String name = req.getParameter("customerName");
                int movieId = Integer.parseInt(req.getParameter("movieId"));
                int theatreId = Integer.parseInt(req.getParameter("theatreId"));
                double unitPrice = Double.parseDouble(req.getParameter("price"));
                String[] seats = req.getParameterValues("seats");

                if (seats == null || seats.length == 0) {
                    resp.sendRedirect("seats.jsp?movieId=" + movieId + "&theatreId=" + theatreId + "&error=1");
                    return;
                }

                // Price calculation: selected seats count * ticket price
                double totalPrice = seats.length * unitPrice;
                String seatList = String.join(", ", seats);

                PreparedStatement ps = conn.prepareStatement(
                    "INSERT INTO bookings (customer_name, movie_id, theatre_id, seats, total_price, status) VALUES (?,?,?,?,?,'BOOKED')"
                );
                ps.setString(1, name);
                ps.setInt(2, movieId);
                ps.setInt(3, theatreId);
                ps.setString(4, seatList);
                ps.setDouble(5, totalPrice);
                ps.executeUpdate();

                resp.sendRedirect("history.jsp");

            } else if ("cancel".equals(action)) {
                int bookingId = Integer.parseInt(req.getParameter("bookingId"));
                PreparedStatement ps = conn.prepareStatement(
                    "UPDATE bookings SET status='CANCELLED' WHERE booking_id=?"
                );
                ps.setInt(1, bookingId);
                ps.executeUpdate();

                resp.sendRedirect("history.jsp");
            }
        } catch (Exception e) {
            throw new ServletException(e);
        }
    }
}