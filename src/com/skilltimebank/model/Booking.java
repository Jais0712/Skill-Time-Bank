package com.skilltimebank.model;

import java.util.Date;

public class Booking {
    private int id;
    private int requesterId;
    private String requesterName;
    private int providerId;
    private String providerName;
    private String skillTitle;
    private Date bookingDate;
    private int durationHours;
    private double creditsCost;
    private String status;
    private String notes;
    private String verificationPin;
    private String requesterEmail;
    private String providerEmail;
    private String requesterUsername;
    private String providerUsername;

    public Booking() {
    }

    public Booking(int id, int requesterId, String requesterName, int providerId, String providerName,
            String skillTitle, Date bookingDate, int durationHours, double creditsCost, String status, String notes,
            String verificationPin) {
        this.id = id;
        this.requesterId = requesterId;
        this.requesterName = requesterName;
        this.providerId = providerId;
        this.providerName = providerName;
        this.skillTitle = skillTitle;
        this.bookingDate = bookingDate;
        this.durationHours = durationHours;
        this.creditsCost = creditsCost;
        this.status = status;
        this.notes = notes;
        this.verificationPin = verificationPin;
    }

    // Getters and Setters
    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public int getRequesterId() {
        return requesterId;
    }

    public void setRequesterId(int requesterId) {
        this.requesterId = requesterId;
    }

    public String getRequesterName() {
        return requesterName;
    }

    public void setRequesterName(String requesterName) {
        this.requesterName = requesterName;
    }

    public int getProviderId() {
        return providerId;
    }

    public void setProviderId(int providerId) {
        this.providerId = providerId;
    }

    public String getProviderName() {
        return providerName;
    }

    public void setProviderName(String providerName) {
        this.providerName = providerName;
    }

    public String getSkillTitle() {
        return skillTitle;
    }

    public void setSkillTitle(String skillTitle) {
        this.skillTitle = skillTitle;
    }

    public Date getBookingDate() {
        return bookingDate;
    }

    public void setBookingDate(Date bookingDate) {
        this.bookingDate = bookingDate;
    }

    public int getDurationHours() {
        return durationHours;
    }

    public void setDurationHours(int durationHours) {
        this.durationHours = durationHours;
    }

    public double getCreditsCost() {
        return creditsCost;
    }

    public void setCreditsCost(double creditsCost) {
        this.creditsCost = creditsCost;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public String getNotes() {
        return notes;
    }

    public void setNotes(String notes) {
        this.notes = notes;
    }

    public String getVerificationPin() {
        return verificationPin;
    }

    public void setVerificationPin(String verificationPin) {
        this.verificationPin = verificationPin;
    }

    public String getRequesterEmail() {
        return requesterEmail;
    }

    public void setRequesterEmail(String requesterEmail) {
        this.requesterEmail = requesterEmail;
    }

    public String getProviderEmail() {
        return providerEmail;
    }

    public void setProviderEmail(String providerEmail) {
        this.providerEmail = providerEmail;
    }

    public String getRequesterUsername() {
        return requesterUsername;
    }

    public void setRequesterUsername(String requesterUsername) {
        this.requesterUsername = requesterUsername;
    }

    public String getProviderUsername() {
        return providerUsername;
    }

    public void setProviderUsername(String providerUsername) {
        this.providerUsername = providerUsername;
    }
}
