package com.aplimath.model;

import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import jakarta.persistence.UniqueConstraint;
import jakarta.validation.constraints.NotBlank;

@Entity
@Table(name = "exercice", uniqueConstraints = @UniqueConstraint(columnNames = {"menue", "niveau1", "niveau2", "niveau3"}))
public class Exercice {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @NotBlank
    private String menue;

    @NotBlank
    private String niveau1;

    @NotBlank
    private String niveau2;

    @NotBlank
    private String niveau3;

    private Integer duree;

    public Exercice() {
    }

    public Exercice(String menue, String niveau1, String niveau2, String niveau3) {
        this.menue = menue;
        this.niveau1 = niveau1;
        this.niveau2 = niveau2;
        this.niveau3 = niveau3;
    }

    public Exercice(String menue, String niveau1, String niveau2, String niveau3, Integer duree) {
        this.menue = menue;
        this.niveau1 = niveau1;
        this.niveau2 = niveau2;
        this.niveau3 = niveau3;
        this.duree = duree;
    }

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public String getMenue() {
        return menue;
    }

    public void setMenue(String menue) {
        this.menue = menue;
    }

    public String getNiveau1() {
        return niveau1;
    }

    public void setNiveau1(String niveau1) {
        this.niveau1 = niveau1;
    }

    public String getNiveau2() {
        return niveau2;
    }

    public void setNiveau2(String niveau2) {
        this.niveau2 = niveau2;
    }

    public String getNiveau3() {
        return niveau3;
    }

    public void setNiveau3(String niveau3) {
        this.niveau3 = niveau3;
    }

    public Integer getDuree() {
        return duree;
    }

    public void setDuree(Integer duree) {
        this.duree = duree;
    }
}
