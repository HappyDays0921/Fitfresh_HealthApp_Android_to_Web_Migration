# Fit-Fresh 웹 마이그레이션

식습관(탄수화물·단백질·지방)과 만성질환 위험도를 진단하고, 결과에 맞는 추천 음식을 안내하는 서비스 **Fit-Fresh**를 Java·Spring 기반 웹 서비스로 옮기는 프로젝트입니다.

- 원본: [portfolio-android-php-docker_fitfresh](https://github.com/HappyDays0921/portfolio-android-php-docker_fitfresh) (Android Java + PHP + MySQL)
- 문서: 요구사항 명세서와 API 명세서는 [`docs/`](docs)에 있습니다.

## 주요 기능

| 영역 | 내용 |
|---|---|
| 회원 | 가입, 아이디 중복 확인, 로그인, 로그아웃, 내 정보 조회 |
| 식습관 진단 | 한 끼에 먹은 음식 종류를 선택하면 탄/단/지 합계를 계산·저장하고, 하루 합계를 연령대 평균과 비교 |
| 만성질환 진단 | BMI 계산, 질환 5종(당뇨병·고지혈증·고혈압·COPD·심혈관질환) 설문 47문항 점수화, 가장 높은 질환 선정 |
| 음식 추천 | 질환별 추천 음식 3개와 구매 링크 안내 |
| 이력 | 식습관 기록과 진단 결과를 저장하고 본인 것만 조회 |

원본 앱에서 개선하려는 점은 다음과 같습니다.
- 클라이언트가 보낸 이름을 믿는 조회 → 로그인한 본인 데이터만 조회
- 하드코딩된 영양 수치·설문·추천 음식 → DB 기준 데이터로 분리
- 15개 화면에 복사된 음식 상세 코드 → 템플릿 1개 + DB

## 기술 스택

| 구분 | 사용 기술 |
|---|---|
| 언어 / 빌드 | Java 21, Gradle |
| 프레임워크 | Spring Boot 4.2.0 (Web MVC, Data JPA, Validation, Security) |
| DB | MySQL 8 |
| 기타 | Lombok |

## 데이터 모델

테이블 11개입니다. 구조는 ERD 이미지와 `db/01_schema.sql`을 참고하세요.

![ERD](img/ERD.png)

| 구분 | 테이블 |
|---|---|
| 회원 | `users_` |
| 식습관 | `food_category_`, `meal_record_`, `age_group_average_` |
| 질환 진단 | `disease_`, `survey_question_`, `diagnosis_result_`, `diagnosis_score_` |
| 음식 추천 | `food_item_`, `food_link_`, `disease_food_` |

## 패키지 구조

테이블마다 패키지를 하나씩 두고(`com.kdt.fitfresh`), 공통 설정은 `common`에 둡니다.

```
com.kdt.fitfresh
├── common             JPA Auditing 설정
├── user               회원
├── foodcategory       음식 종류와 영양소
├── mealrecord         식습관 기록
├── agegroupaverage    연령대별 평균
├── disease            질환
├── surveyquestion     설문 문항
├── diagnosisresult    진단 결과
├── diagnosisscore     질환별 점수
├── fooditem           추천 음식
├── foodlink           구매 링크
└── diseasefood        질환별 추천 음식
```

## 실행 방법

1. **DB 준비**: MySQL에 `kdt-spring` 데이터베이스를 만들고 `db/01_schema.sql`, `db/02_data.sql` 순서로 실행합니다. 스키마를 다시 실행하면 기존 데이터가 모두 지워집니다(개발용).
2. **환경 변수**: `.env.example`을 복사해 루트에 `.env`를 만들고 본인 DB 접속 정보로 고칩니다. `.env`는 Git에 올리지 않습니다.
   ```
   DB_URL=jdbc:mysql://127.0.0.1:3308/kdt-spring?allowPublicKeyRetrieval=true&sslMode=DISABLED
   DB_USERNAME=root
   DB_PASSWORD=your_password
   ```
3. **실행**
   ```
   .\gradlew bootRun
   ```

`ddl-auto`가 `none`이라 테이블은 SQL로 직접 만들어야 합니다.

## 진행 상황

- [x] 요구사항 명세서, API 명세서 초안, ERD, 시드 데이터
- [x] 엔티티 레이어 (엔티티 11개)
- [ ] Repository
- [ ] Service / Controller (API 16개: 회원 5, 식습관 4, 만성질환 5, 음식 2)
- [ ] 화면 연동

## 문서

| 문서 | 내용 |
|---|---|
| [`docs/requirements-spec.md`](docs/requirements-spec.md) | 요구사항 명세서 |
| [`docs/api-spec.md`](docs/api-spec.md) | API 명세서 (초안) |
| [`db/01_schema.sql`](db/01_schema.sql) | 테이블 정의 |
| [`db/02_data.sql`](db/02_data.sql) | 기준 데이터(질환, 설문, 음식 등) |
