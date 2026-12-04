package model.bean;

import java.math.BigDecimal;

public class Room {
    private int id;
    private String name;
    private String type;
    private int capacity;
    private BigDecimal price;
    private String description;
    private String status;

    public Room(int id, String name, String type, int capacity, BigDecimal price,
            String description, String status) {
        this.id = id;
        this.name = name;
        this.type = type;
        this.capacity = capacity;
        this.price = price;
        this.description = description;
        this.status = status;
    }

    public int getId() { return id; }
    public String getName() { return name; }
    public String getType() { return type; }
    public int getCapacity() { return capacity; }
    public BigDecimal getPrice() { return price; }
    public String getDescription() { return description; }
    public String getStatus() { return status; }
}