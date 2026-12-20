package com.kdt.fitfresh.diseasefood;

import com.kdt.fitfresh.disease.Disease;
import com.kdt.fitfresh.fooditem.FoodItem;
import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "disease_food_")
@Setter
@Getter
@NoArgsConstructor
public class DiseaseFood {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Setter(AccessLevel.NONE)
    private Long id;
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "disease_id",nullable = false)
    private Disease disease;
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "food_item_id",nullable = false)
    private FoodItem foodItem;
    @Column(name = "rank_no",nullable = false)
    private int rankNo;

}
