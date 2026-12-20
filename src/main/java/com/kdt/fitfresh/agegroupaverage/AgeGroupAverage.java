package com.kdt.fitfresh.agegroupaverage;

import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.math.BigDecimal;

@Entity
@Table(name = "age_group_average_")
@NoArgsConstructor
@Setter
@Getter
public class AgeGroupAverage {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Setter(AccessLevel.NONE)
    private Long id;
    @Column(name = "age_min",nullable = false)
    private int ageMin;
    @Column(name = "age_max",nullable = false)
    private int ageMax;
    @Column(nullable = false)
    private BigDecimal carbo;
    @Column(nullable = false)
    private BigDecimal protein;
    @Column(nullable = false)
    private BigDecimal fat;


}
