package model.bean;

import java.math.BigDecimal;
import java.sql.Date;

public class Booking {
    private int id;
    private int roomId;
    private String roomName;
    private Date checkIn;
    private Date checkOut;
    private BigDecimal totalPrice;
    private String status;

        public Booking(int id, int roomId, String roomName, Date checkIn, Date checkOut,
            BigDecimal totalPrice, String status) {
        this.id = id;
        this.roomId = roomId;
        this.roomName = roomName;
        this.checkIn = checkIn;
        this.checkOut = checkOut;
        this.totalPrice = totalPrice;
        this.status = status;
    }

    public int getId() { return id; }
    public int getRoomId() { return roomId; }
    public String getRoomName() { return roomName; }
    public Date getCheckIn() { return checkIn; }
    public Date getCheckOut() { return checkOut; }
    public BigDecimal getTotalPrice() { return totalPrice; }
    public String getStatus() { return status; }
}