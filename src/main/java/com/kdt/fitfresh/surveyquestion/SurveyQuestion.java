package com.kdt.fitfresh.surveyquestion;

import com.kdt.fitfresh.disease.Disease;
import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "survey_question_")
@Setter
@Getter
@NoArgsConstructor
public class SurveyQuestion {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Setter(AccessLevel.NONE)
    private Long id;
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "disease_id",nullable = false)
    private Disease disease;
    @Column(nullable = false)
    private int seq;
    @Column(nullable = false,length = 255)
    private String content;
}
