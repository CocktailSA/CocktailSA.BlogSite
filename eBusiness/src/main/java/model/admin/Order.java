package model.admin;

public class Order {
    private int id;
    private int busertable_id;
    private double amount;
    private int status;
    private String orderdate;
    private String bemail;

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public int getBusertable_id() {
        return busertable_id;
    }

    public void setBusertable_id(int busertable_id) {
        this.busertable_id = busertable_id;
    }

    public double getAmount() {
        return amount;
    }

    public void setAmount(double amount) {
        this.amount = amount;
    }

    public int getStatus() {
        return status;
    }

    public void setStatus(int status) {
        this.status = status;
    }

    public String getOrderdate() {
        return orderdate;
    }

    public void setOrderdate(String orderdate) {
        this.orderdate = orderdate;
    }

    public String getBemail() {
        return bemail;
    }

    public void setBemail(String bemail) {
        this.bemail = bemail;
    }
}
