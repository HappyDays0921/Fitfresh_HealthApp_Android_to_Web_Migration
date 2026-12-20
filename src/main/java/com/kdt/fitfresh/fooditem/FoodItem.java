package com.kdt.fitfresh.fooditem;

import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "food_item_")
@Setter
@Getter
@NoArgsConstructor
public class FoodItem {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Setter(AccessLevel.NONE)
    private Long id;
    @Column(name = "code",length = 30,nullable = false,unique = true)
    private String code;
    @Column(name = "name",length = 50,nullable = false)
    private String name;
    @Column(name = "image_name",length = 100)
    private String imageName;

}
