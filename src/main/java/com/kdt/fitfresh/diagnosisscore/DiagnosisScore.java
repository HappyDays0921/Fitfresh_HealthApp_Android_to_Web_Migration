package com.kdt.fitfresh.diagnosisscore;


import com.kdt.fitfresh.diagnosisresult.DiagnosisResult;
import com.kdt.fitfresh.disease.Disease;
import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "diagnosis_score_")
@Setter
@Getter
@NoArgsConstructor
public class DiagnosisScore {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Setter(AccessLevel.NONE)
    private Long id;
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "result_id",nullable = false)
    private DiagnosisResult diagnosisResult;
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "disease_id",nullable = false)
    private Disease disease;
    @Column(name = "checked_count",nullable = false)
    private int checkedCount;
    @Column(name = "total_count",nullable = false)
    private int totalCount;
    @Column(name = "percentage",nullable = false)
    private int percentage;

}
