package com.kdt.fitfresh.mealrecord;

import com.kdt.fitfresh.user.User;
import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.springframework.data.annotation.CreatedDate;
import org.springframework.data.jpa.domain.support.AuditingEntityListener;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Entity
@Table(name = "meal_record_")
@Setter
@Getter
@NoArgsConstructor
@EntityListeners(AuditingEntityListener.class)
public class MealRecord {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Setter(AccessLevel.NONE)
    private Long id;
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id",nullable = false)
    private User user;
    @Enumerated(EnumType.STRING)
    @Column(name = "meal_type",nullable = false)
    private MealType mealType;

    @Column(name = "eaten_date",nullable = false,updatable = false)
    private LocalDate eatenDate;
    @Column(name = "carbo",nullable = false)
    private BigDecimal carbo;
    @Column(nullable = false)
    private BigDecimal protein;
    @Column(nullable = false)
    private BigDecimal fat;
    @CreatedDate
    @Column(name = "created_at",nullable = false)
    private LocalDateTime createdAt;







}
