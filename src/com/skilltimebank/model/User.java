package com.skilltimebank.model;

import java.util.ArrayList;
import java.util.List;

public class User {
    private int id;
    private String username;
    private String fullName;
    private String email;
    private String password;
    private double credits;
    private double escrow;
    private double rating;
    private String status;
    private List<String> offeredSkills = new ArrayList<>();
    private List<String> wantedSkills = new ArrayList<>();

    public User() {
    }

    public User(int id, String username, String fullName, String email, String password, double credits, double escrow,
            double rating, String status) {
        this.id = id;
        this.username = username;
        this.fullName = fullName;
        this.email = email;
        this.password = password;
        this.credits = credits;
        this.escrow = escrow;
        this.rating = rating;
        this.status = status;
    }

    // Getters and Setters
    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        this.username = username;
    }

    public String getFullName() {
        return fullName;
    }

    public void setFullName(String fullName) {
        this.fullName = fullName;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        this.password = password;
    }

    public double getCredits() {
        return credits;
    }

    public void setCredits(double credits) {
        this.credits = credits;
    }

    public double getEscrow() {
        return escrow;
    }

    public void setEscrow(double escrow) {
        this.escrow = escrow;
    }

    public double getRating() {
        return rating;
    }

    public void setRating(double rating) {
        this.rating = rating;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public List<String> getOfferedSkills() {
        return offeredSkills;
    }

    public void setOfferedSkills(List<String> offeredSkills) {
        this.offeredSkills = offeredSkills;
    }

    public void addOfferedSkill(String skill) {
        this.offeredSkills.add(skill);
    }

    public List<String> getWantedSkills() {
        return wantedSkills;
    }

    public void setWantedSkills(List<String> wantedSkills) {
        this.wantedSkills = wantedSkills;
    }

    public void addWantedSkill(String skill) {
        this.wantedSkills.add(skill);
    }
}
