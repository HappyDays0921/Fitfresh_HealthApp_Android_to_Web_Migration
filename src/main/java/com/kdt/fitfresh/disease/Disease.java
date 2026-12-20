package com.kdt.fitfresh.disease;

import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "disease_")
@Setter
@Getter
@NoArgsConstructor
public class Disease {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Setter(AccessLevel.NONE)
    private Long id;
    @Enumerated(EnumType.STRING)
    @Column(name = "code",nullable = false,length = 20,unique = true)
    private CodeType code;
    @Column(name = "name",nullable = false,length = 50)
    private String name;
    @Column(name = "cause_1",nullable = false,length = 255)
    private String cause1;
    @Column(name = "cause_2",nullable = false,length = 255)
    private String cause2;
    @Column(name = "cause_3",nullable = false,length = 255)
    private String cause3;



}
