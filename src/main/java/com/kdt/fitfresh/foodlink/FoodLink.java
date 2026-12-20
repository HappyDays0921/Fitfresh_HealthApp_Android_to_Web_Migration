package com.kdt.fitfresh.foodlink;

import com.kdt.fitfresh.fooditem.FoodItem;
import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "food_link_")
@Setter
@Getter
@NoArgsConstructor
public class FoodLink {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Setter(AccessLevel.NONE)
    private Long id;
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "food_item_id",nullable = false)
    private FoodItem foodItem;
    @Column(name = "title",length = 300)
    private String title;
    @Column(name = "url",length = 1000)
    private String url;
}
