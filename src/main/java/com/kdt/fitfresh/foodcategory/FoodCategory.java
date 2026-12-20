package com.kdt.fitfresh.foodcategory;

import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.math.BigDecimal;

@Entity
@Table(name = "food_category_")
@Setter
@Getter
@NoArgsConstructor
public class FoodCategory {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Setter(AccessLevel.NONE)
    private Long id;
    @Column(name = "name",length = 50,nullable = false)
    private String name;
    @Column(name = "example",length = 100)
    private String example;
    @Column(name = "carbo",nullable = false)
    private BigDecimal carbo;
    @Column(name = "protein",nullable = false)
    private BigDecimal protein;
    @Column(name = "fat",nullable = false)
    private BigDecimal fat;
    @Column(name="sort_order",nullable = false)
    private int sortOrder;

}
