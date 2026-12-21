# Fit-Fresh API 명세

- 작성일: 2026-12-15
- 기준 문서: `docs/requirements-spec.md`, `src/main/resources/schema.sql` (테이블 11개: USERS_, FOOD_CATEGORY_, MEAL_RECORD_, AGE_GROUP_AVERAGE_, DISEASE_, SURVEY_QUESTION_, DIAGNOSIS_RESULT_, DIAGNOSIS_SCORE_, FOOD_ITEM_, FOOD_LINK_, DISEASE_FOOD_)
- 범위: 엔드포인트 16개 (회원 5, 식습관 4, 만성질환 5, 음식 2)
- 상태: 초안. 0절의 가정을 확정하면 0-1로 옮기고 해당 절을 고친다.

## 0. 가정한 것 (확정 필요)

아래 항목은 아직 정해지지 않아 임의로 정했다. 번호는 처음 매긴 그대로 두며, 확정되면 0-1로 옮긴다.

| # | 항목 | 이 문서의 가정 | 관련 절 |
|---|---|---|---|
| 1 | 화면 방식 | 요구사항 명세서 10절 #1(Thymeleaf vs REST)이 미정이라 **REST + JSON**으로 가정한다. 화면은 `static`의 HTML/JS가 이 API를 호출한다. Thymeleaf를 고르면 같은 Service를 쓰되 응답만 뷰로 바뀐다 | 전체 |
| 2 | 인증 방식 | 세션 쿠키(`JSESSIONID`, `HttpOnly`, `Path=/`)로 로그인 상태를 유지한다. 유효 시간은 30분(마지막 요청 기준). 화면과 API가 같은 출처라서 CORS 설정은 하지 않는다. CSRF 보호는 켜 둔다(쿠키 `XSRF-TOKEN`, 요청 헤더 `X-XSRF-TOKEN`) | 1, 3.3 |
| 3 | 가입 입력 규칙 | 아이디 영문·숫자 4~20자, 비밀번호 8~64자, 이름 1~50자, 나이 1~120 | 3.1 |
| 4 | 같은 날 같은 끼니 재진단 | 새 기록을 추가한다(덮어쓰지 않는다). 하루 합계에는 모두 더한다 | 4.2, 4.3 |
| 5 | 부족·적정·과다 기준 | `섭취량 ÷ 평균 × 100`이 90 미만이면 `LOW`, 90 이상 110 이하이면 `PROPER`, 110 초과이면 `HIGH` | 4.3 |
| 6 | 연령대 평균이 없는 나이 | 가장 가까운 연령대를 쓴다. 현재 데이터는 12~120세를 모두 덮으므로 12세 미만만 해당(12~18세 행 사용) | 4.3 |
| 7 | 음식 이미지 | 원본 앱의 drawable 파일을 `src/main/resources/static/images/foods/`에 복사해 쓴다. 응답의 `imageUrl`은 `/images/foods/{imageName}` 형식이다 | 6 |
| 8 | 비회원 허용 범위 | 음식 목록·상세(6.1, 6.2), 아이디 중복확인(3.2), 가입(3.1), 로그인(3.3)만 공개한다. 나머지는 로그인 필요 | 2 |
| 9 | 남의 기록 접근 | 다른 회원의 진단 결과를 요청하면 403이 아니라 **404**로 응답한다. 존재 여부를 알려 주지 않기 위해서다 | 5.5 |
| 10 | BMI 입력 범위 | 키 50~250(cm), 몸무게 10~500(kg). 소수 첫째 자리까지 허용 | 5.2, 5.3 |
| 11 | 비율 표시 | 질환 점수의 "전체 대비 비율", 영양소 평균 대비 비율은 소수 첫째 자리까지 반올림한다 | 4.3, 5.3 |
| 12 | 식습관 요약의 날짜 | `date`를 보내지 않으면 오늘(서울 시간 기준)이다. 그날 기록이 하나도 없으면 404 `MEAL_RECORD_NOT_FOUND` | 4.3 |
| 13 | 안내 문구 | "평균보다 부족합니다" 같은 문장은 서버가 만들지 않는다. 서버는 `status`(`LOW`/`PROPER`/`HIGH`)와 수치를 주고, 문장은 화면이 만든다 | 4.3 |

## 0-1. 확정한 결정

요구사항 명세서와 ERD 작업에서 정한 것이다. `FR`은 요구사항 명세서의 기능 요구사항 번호다.

| # | 항목 | 결정 | 관련 절 |
|---|---|---|---|
| 1 | 공통 응답 포맷 | 성공 응답은 `status`와 `data`만 담는다. `message`는 에러 응답에만 둔다. 페이지 포맷은 1.3 | 1.1~1.3 |
| 2 | 사용자 식별 | 모든 회원 데이터는 **세션의 로그인 사용자 기준**으로 읽고 쓴다. 요청 본문이나 URL로 `userId`를 받지 않는다 (NFR-S3) | 전체 |
| 3 | 비밀번호 | BCrypt 해시로 저장한다. 어떤 응답, 로그, 에러 메시지에도 담지 않는다 (FR-103) | 3.1, 3.3 |
| 4 | 로그인 실패 메시지 | 아이디가 없는 경우와 비밀번호가 틀린 경우를 구분하지 않는다 (FR-105) | 3.3 |
| 5 | 영양소 계산 | 선택한 음식의 탄/단/지를 **서버가** `food_category_` 값으로 합산한다. 클라이언트가 보낸 합계를 받지 않는다 (FR-203) | 4.2 |
| 6 | 끼니 선택 | 끼니는 필수이며 `BREAKFAST`, `LUNCH`, `DINNER` 중 하나다. 선택하지 않으면 400 (FR-201) | 4.2 |
| 7 | 질환 점수 | `percentage = 체크한 문항 수 × 100 ÷ 그 질환의 문항 수` (정수 나눗셈, 소수 버림). 문항 수는 당뇨 10, 고지혈증 8, 고혈압 8, COPD 14, 심혈관 7 (FR-304) | 5.3 |
| 8 | 최고 질환 선택 | 점수가 가장 높은 질환. 동점이면 당뇨 > 고지혈증 > 고혈압 > COPD > 심혈관 순 (FR-308). 5개가 모두 0이면 `topDisease`는 null이고 추천 음식도 없다 (FR-309) | 5.3 |
| 9 | 전체 대비 비율 | `해당 질환 점수 ÷ 5개 점수 합 × 100`. 합이 0이면 null (FR-307) | 5.3 |
| 10 | 추천 음식 | 최고 질환의 `disease_food_` 3개를 `rank_no` 순으로 돌려준다 (FR-310) | 5.3, 5.5 |
| 11 | 진단 이력 | 진단 결과는 `diagnosis_result_`, `diagnosis_score_`에 저장한다. 문항 수(`totalCount`)는 진단 당시 값을 보존한다 (FR-305, NFR-D3) | 5.3 |
| 12 | 숫자 표현 | 영양소(g)는 소수 둘째 자리까지의 JSON 숫자다. DB는 `DECIMAL`, 서버는 `BigDecimal`로 계산한다 (NFR-D1) | 4, 5 |
| 13 | 삭제 | 이번 범위에는 삭제·수정 API가 없다. 기록은 쌓기만 한다 | 전체 |

## 0-2. 임시 적용 사항 (Spring Security 도입 전)

다른 API 구현이 끝난 뒤 Spring Security를 붙이기로 하여, 그 전까지는 아래처럼 구현한다. 0-1의 결정을 바꾸는 것이 아니라 **나중에 적용할 것을 미뤄 둔 것**이다. Security 도입 후 이 절을 지우고 본문을 원래대로 적용한다.

| # | 항목 | 임시 적용 | 도입 후 |
|---|---|---|---|
| 1 | 로그인 구현 | Security 없이 `HttpSession`에 로그인 사용자 id를 저장한다. 로그인 확인은 `HandlerInterceptor`로 한다 | Spring Security 세션 로그인 |
| 2 | 비밀번호 | **평문으로 저장·비교한다.** 응답·로그·에러 메시지에 담지 않는 규칙(0-1의 3번)은 그대로 지킨다 | BCrypt 해시 (FR-103) |
| 3 | CSRF | 검사하지 않는다. 요청 헤더 `X-XSRF-TOKEN`이 없어도 된다 | 검사한다 (1절) |
| 4 | 403 `FORBIDDEN` | CSRF 검사가 없으므로 발생하지 않는다 | CSRF 토큰 누락·불일치 시 403 |
| 5 | 401 `UNAUTHORIZED` | 인터셉터가 `BusinessException`으로 던지고, 공통 예외 핸들러가 1.2절 형식으로 응답한다 | Security의 `AuthenticationEntryPoint`가 같은 형식으로 응답하도록 연결 |

각 API의 에러 목록에 적힌 403은 이 때문에 임시로 나오지 않는다.

## 1. 공통

- Base URL: `/api`
- 요청·응답 본문: JSON, 필드명은 camelCase (DB 컬럼은 snake_case)
- 인증: 로그인하면 서버가 세션 쿠키를 내려 주고, 브라우저가 이후 요청에 자동으로 보낸다. 권한이 `공개`인 API는 쿠키가 필요 없다.
- CSRF: `POST` 요청(로그인, 가입 포함)에는 헤더 `X-XSRF-TOKEN`에 쿠키 `XSRF-TOKEN` 값을 넣는다. 없으면 403 `FORBIDDEN` **[임시]** Security 도입 전에는 검사하지 않는다(0-2절)
- 날짜: `YYYY-MM-DD`, 일시: ISO 8601 (`2026-12-15T14:00:00`), 서울 시간 기준
- 영양소 단위: g

**권한 표기**

| 표기 | 의미 |
|---|---|
| 공개 | 로그인 불필요 |
| 로그인 | 로그인한 회원만 가능. 아니면 401 `UNAUTHORIZED` |
| 본인 | 로그인했고 해당 리소스의 소유자만 가능 |

### 1.1 성공 응답

```json
{
  "status": 200,
  "data": { }
}
```

돌려줄 내용이 없으면 `data`는 null이다.

### 1.2 에러 응답

```json
{
  "status": 404,
  "error": "FOOD_NOT_FOUND",
  "message": "음식을 찾을 수 없습니다.",
  "timestamp": "2026-12-15T14:00:00"
}
```

입력값 검증 실패(`INVALID_INPUT`)는 어떤 필드가 틀렸는지 `errors` 배열로 함께 알려준다.

```json
{
  "status": 400,
  "error": "INVALID_INPUT",
  "message": "입력값이 올바르지 않습니다.",
  "errors": [
    { "field": "loginId", "reason": "아이디는 영문·숫자 4~20자여야 합니다." }
  ],
  "timestamp": "2026-12-15T14:00:00"
}
```

### 1.3 페이지 응답

목록 API는 쿼리 파라미터 `page`(기본 0), `size`(기본 20, 1~100)를 받고, `data`를 아래 구조로 돌려준다.

```json
{
  "content": [ ],
  "page": 0,
  "size": 20,
  "totalElements": 135,
  "totalPages": 7,
  "hasNext": true
}
```

### 1.4 상태 코드

| 코드 | 쓰는 경우 |
|---|---|
| 200 | 조회, 로그인, 로그아웃 성공 |
| 201 | 생성 성공 |
| 400 | 입력값 검증 실패, 조건 불충족 |
| 401 | 로그인하지 않음, 로그인 실패 |
| 403 | CSRF 토큰 누락·불일치 (**[임시]** Security 도입 전에는 발생하지 않음, 0-2절) |
| 404 | 대상 없음 (남의 기록 포함) |
| 409 | 현재 상태와 충돌 (아이디 중복) |
| 500 | 서버 내부 오류 (기준 데이터 누락 등) |

### 1.5 에러 코드

| 영역 | HTTP | 코드 | 발생 조건 |
|---|---|---|---|
| 공통 | 400 | `INVALID_INPUT` | 필수 값 누락, 길이·범위 위반, 허용되지 않은 enum 값, 날짜·숫자 형식 오류 |
| 공통 | 401 | `UNAUTHORIZED` | 로그인하지 않았거나 세션이 만료됨 |
| 공통 | 403 | `FORBIDDEN` | CSRF 토큰이 없거나 틀림 (**[임시]** Security 도입 전에는 발생하지 않음, 0-2절) |
| 인증 | 401 | `LOGIN_FAILED` | 아이디 또는 비밀번호 불일치 |
| 인증 | 409 | `DUPLICATE_LOGIN_ID` | 이미 사용 중인 아이디 |
| 식습관 | 400 | `INVALID_FOOD_CATEGORY` | 없는 음식 종류 ID이거나 같은 ID를 중복해서 보냄 |
| 식습관 | 400 | `FUTURE_DATE_NOT_ALLOWED` | 섭취 날짜가 오늘보다 뒤 |
| 식습관 | 404 | `MEAL_RECORD_NOT_FOUND` | 요청한 날짜에 내 식습관 기록이 없음 |
| 식습관 | 500 | `AGE_GROUP_NOT_FOUND` | 연령대 평균 기준 데이터가 하나도 없음. 서버 오류이며 정상 흐름에서는 나오지 않는다 |
| 질환 | 400 | `INVALID_QUESTION` | 없는 문항 ID이거나 같은 ID를 중복해서 보냄 |
| 질환 | 404 | `DIAGNOSIS_NOT_FOUND` | 진단 결과가 없거나 다른 회원의 것 |
| 음식 | 404 | `FOOD_NOT_FOUND` | 음식 코드가 없음 |

### 1.6 Enum 값

DB에는 VARCHAR로 저장하고, 요청과 응답에서도 같은 대문자 문자열을 쓴다. 정의되지 않은 값을 보내면 400 `INVALID_INPUT`이다.

| 구분 | API 필드 | 값 |
|---|---|---|
| `meal_record_.meal_type` | `mealType` | `BREAKFAST`(아침), `LUNCH`(점심), `DINNER`(저녁) |
| 영양소 판정 | `status` | `LOW`(부족), `PROPER`(적정), `HIGH`(과다) |
| `disease_.code` | `code` | `DANG`(당뇨병), `GOJI`(고지혈증), `HIGHBLOOD`(고혈압), `COPD`(만성 폐쇄성 폐질환), `SIMHYAL`(심혈관질환) |

## 2. 엔드포인트 요약

| # | Method | URI | 설명 | 권한 | 요구사항 |
|---|---|---|---|---|---|
| 3.1 | POST | `/api/auth/signup` | 회원가입 | 공개 | FR-101, 103 |
| 3.2 | GET | `/api/auth/check-login-id` | 아이디 중복 확인 | 공개 | FR-102 |
| 3.3 | POST | `/api/auth/login` | 로그인 | 공개 | FR-104, 105 |
| 3.4 | POST | `/api/auth/logout` | 로그아웃 | 로그인 | FR-106 |
| 3.5 | GET | `/api/users/me` | 내 정보 조회 | 로그인 | FR-107 |
| 4.1 | GET | `/api/food-categories` | 음식 종류 19종과 영양소 | 로그인 | FR-202 |
| 4.2 | POST | `/api/meals` | 식습관 기록(끼니 합계 계산·저장) | 로그인 | FR-201, 203, 204, 208 |
| 4.3 | GET | `/api/meals/summary` | 하루 합계와 연령대 평균 비교 | 로그인 | FR-205~207 |
| 4.4 | GET | `/api/meals/me` | 내 식습관 기록 목록 | 로그인 | FR-501 |
| 5.1 | GET | `/api/diseases` | 질환 5종과 설문 47문항 | 로그인 | FR-302, 303 |
| 5.2 | GET | `/api/diagnoses/bmi` | BMI 계산 | 로그인 | FR-301 |
| 5.3 | POST | `/api/diagnoses` | 질환 진단 제출(점수 계산·저장·추천) | 로그인 | FR-304~310 |
| 5.4 | GET | `/api/diagnoses/me` | 내 진단 이력 목록 | 로그인 | FR-502 |
| 5.5 | GET | `/api/diagnoses/{id}` | 진단 결과 상세 | 본인 | FR-502, 503 |
| 6.1 | GET | `/api/foods` | 추천 음식 목록 | 공개 | FR-401, 402 |
| 6.2 | GET | `/api/foods/{code}` | 음식 상세와 구매 링크 | 공개 | FR-403, 404 |

`/api/diagnoses/bmi`는 `/api/diagnoses/{id}`와 경로가 겹친다. `{id}`를 숫자 타입으로 받으면 Spring이 고정 경로 `bmi`를 먼저 매칭하므로 충돌하지 않는다. `/api/diagnoses/me`, `/api/meals/me`도 같다.

## 3. 인증·회원

### 3.1 회원가입

`POST /api/auth/signup` · 권한: 공개

**요청 본문**

| 필드 | 타입 | 필수 | 검증 |
|---|---|---|---|
| `loginId` | string | 필수 | 영문·숫자 4~20자. 중복 불가 |
| `password` | string | 필수 | 8~64자 |
| `passwordConfirm` | string | 필수 | `password`와 정확히 일치(대소문자 구분) |
| `name` | string | 필수 | 공백 제외 1~50자 |
| `age` | int | 필수 | 1~120 |

```json
{
  "loginId": "fitfresh01",
  "password": "pass1234word",
  "passwordConfirm": "pass1234word",
  "name": "김건강",
  "age": 25
}
```

**응답 201**

```json
{
  "status": 201,
  "data": { "userId": 1 }
}
```

비밀번호는 BCrypt 해시로 저장하고 어떤 응답에도 담지 않는다. **[임시]** Security 도입 전에는 평문으로 저장한다(0-2절). 응답에 담지 않는 규칙은 그대로 지킨다. `passwordConfirm`은 검증에만 쓰고 저장하지 않는다.

**에러**: 400 `INVALID_INPUT`, 403 `FORBIDDEN`, 409 `DUPLICATE_LOGIN_ID`

### 3.2 아이디 중복 확인

`GET /api/auth/check-login-id` · 권한: 공개

**쿼리 파라미터**

| 이름 | 타입 | 필수 | 설명 |
|---|---|---|---|
| `loginId` | string | 필수 | 확인할 아이디. 3.1의 `loginId` 형식 |

**응답 200** `data`

| 필드 | 타입 | 설명 |
|---|---|---|
| `available` | boolean | 사용할 수 있으면 true. 이미 쓰는 아이디면 false |

```json
{
  "status": 200,
  "data": { "available": true }
}
```

중복이어도 에러가 아니라 200이다. 확인한 뒤 가입 사이에 다른 사람이 같은 아이디로 가입할 수 있으므로, 최종 중복 검사는 3.1이 다시 한다(409).

**에러**: 400 `INVALID_INPUT`

### 3.3 로그인

`POST /api/auth/login` · 권한: 공개

**요청 본문**

| 필드 | 타입 | 필수 |
|---|---|---|
| `loginId` | string | 필수 |
| `password` | string | 필수 |

**응답 200** `data`

| 필드 | 타입 | 설명 |
|---|---|---|
| `userId` | long | 사용자 ID |
| `name` | string | 이름 |
| `age` | int | 나이 |

```json
{
  "status": 200,
  "data": { "userId": 1, "name": "김건강", "age": 25 }
}
```

**응답 헤더**: 세션 쿠키를 내려 준다. 로그인 성공 시 세션 ID를 새로 발급한다(세션 고정 공격 방지).

```
Set-Cookie: JSESSIONID=3F2A...; Path=/; HttpOnly; SameSite=Lax
```

아이디와 비밀번호 중 어느 쪽이 틀렸는지는 알려주지 않는다. 비밀번호는 응답에 담지 않는다.

**에러**: 400 `INVALID_INPUT`, 401 `LOGIN_FAILED`, 403 `FORBIDDEN`

### 3.4 로그아웃

`POST /api/auth/logout` · 권한: 로그인

서버의 세션을 무효화한다. 요청 본문은 없다.

**응답 200**: `data`는 null. 쿠키 `JSESSIONID`를 지운다.

```
Set-Cookie: JSESSIONID=; Path=/; Max-Age=0; HttpOnly
```

**에러**: 401 `UNAUTHORIZED`, 403 `FORBIDDEN`

### 3.5 내 정보 조회

`GET /api/users/me` · 권한: 로그인

화면이 로그인 상태와 나이(연령대 비교에 쓰임)를 확인하는 데 쓴다.

**응답 200** `data`

| 필드 | 타입 | 설명 |
|---|---|---|
| `userId` | long | 사용자 ID |
| `loginId` | string | 아이디 |
| `name` | string | 이름 |
| `age` | int | 나이 |
| `createdAt` | datetime | 가입 일시 |

```json
{
  "status": 200,
  "data": {
    "userId": 1,
    "loginId": "fitfresh01",
    "name": "김건강",
    "age": 25,
    "createdAt": "2026-12-15T10:00:00"
  }
}
```

**에러**: 401 `UNAUTHORIZED`

## 4. 식습관 진단

### 4.1 음식 종류 목록

`GET /api/food-categories` · 권한: 로그인

식습관 입력 화면에 체크박스로 보여 줄 음식 종류 19종을 `sort_order` 순서로 돌려준다. 페이징하지 않는다.

**응답 200** `data[]`

| 필드 | 타입 | 설명 |
|---|---|---|
| `foodCategoryId` | long | 음식 종류 ID. 4.2에 이 값을 보낸다 |
| `name` | string | 이름 (밥류, 면류 …) |
| `example` | string, null | 예시 (백미, 현미, 콩밥 등). 없으면 null |
| `carbo` | number | 1회 기준 탄수화물(g) |
| `protein` | number | 1회 기준 단백질(g) |
| `fat` | number | 1회 기준 지방(g) |

```json
{
  "status": 200,
  "data": [
    { "foodCategoryId": 1, "name": "밥류", "example": "백미, 현미, 콩밥 등", "carbo": 43.36, "protein": 5.12, "fat": 0.84 },
    { "foodCategoryId": 2, "name": "어류", "example": "고등어, 갈치 등", "carbo": 0.05, "protein": 11.99, "fat": 5.07 }
  ]
}
```

**에러**: 401 `UNAUTHORIZED`

### 4.2 식습관 기록

`POST /api/meals` · 권한: 로그인

한 끼에 먹은 음식 종류를 보내면 서버가 탄/단/지 합계를 계산해 저장한다.

**요청 본문**

| 필드 | 타입 | 필수 | 검증 |
|---|---|---|---|
| `mealType` | enum | 필수 | `BREAKFAST`, `LUNCH`, `DINNER` |
| `eatenDate` | date | 필수 | 오늘 또는 그 이전 |
| `foodCategoryIds` | long 배열 | 필수 | 1개 이상. 존재하는 ID. 중복 불가 |

```json
{
  "mealType": "BREAKFAST",
  "eatenDate": "2026-12-15",
  "foodCategoryIds": [1, 2, 6]
}
```

**처리 규칙**

- 합계는 `food_category_`의 값을 서버가 더해 구한다. 위 예시(밥류, 어류, 찌개류)는 탄수화물 60.96, 단백질 35.11, 지방 16.81이다.
- 같은 날 같은 끼니를 다시 기록하면 새 행으로 추가한다(가정 4).
- `user_id`는 요청으로 받지 않고 로그인한 사용자로 저장한다.

**응답 201** `data`

| 필드 | 타입 | 설명 |
|---|---|---|
| `mealRecordId` | long | 기록 ID |
| `mealType` | enum | 끼니 |
| `eatenDate` | date | 섭취 날짜 |
| `carbo` | number | 이 끼니의 탄수화물 합계(g) |
| `protein` | number | 이 끼니의 단백질 합계(g) |
| `fat` | number | 이 끼니의 지방 합계(g) |
| `createdAt` | datetime | 기록 일시 |

```json
{
  "status": 201,
  "data": {
    "mealRecordId": 1,
    "mealType": "BREAKFAST",
    "eatenDate": "2026-12-15",
    "carbo": 60.96,
    "protein": 35.11,
    "fat": 16.81,
    "createdAt": "2026-12-15T08:30:00"
  }
}
```

**에러**: 400 `INVALID_INPUT`, 400 `INVALID_FOOD_CATEGORY`, 400 `FUTURE_DATE_NOT_ALLOWED`, 401 `UNAUTHORIZED`, 403 `FORBIDDEN`

### 4.3 하루 합계와 연령대 평균 비교

`GET /api/meals/summary` · 권한: 로그인

지정한 날짜에 내가 기록한 끼니를 모두 더해 내 나이의 연령대 평균과 비교한다.

**쿼리 파라미터**

| 이름 | 타입 | 필수 | 기본값 | 설명 |
|---|---|---|---|---|
| `date` | date | 선택 | 오늘 | 조회할 섭취 날짜 |

**처리 규칙**

- 그날 내 `meal_record_`의 탄/단/지를 모두 더한다.
- 연령대는 **현재 로그인한 회원의 나이**로 `age_group_average_`에서 찾는다. 해당 행이 없으면 가장 가까운 연령대를 쓴다(가정 6).
- `ratio = 합계 ÷ 평균 × 100`(소수 첫째 자리 반올림)이고, 90 미만은 `LOW`, 90 이상 110 이하는 `PROPER`, 110 초과는 `HIGH`다(가정 5).
- 평균은 하루 기준이므로 끼니가 하나뿐이면 대부분 `LOW`로 나온다. 화면은 `mealCount`를 함께 보여 준다.

**응답 200** `data`

| 필드 | 타입 | 설명 |
|---|---|---|
| `date` | date | 조회한 날짜 |
| `mealCount` | int | 그날 기록된 끼니 수 |
| `mealTypes` | array | 그날 기록된 끼니 종류(중복 없음). 아침, 점심, 저녁 순 |
| `ageGroup.ageMin`, `ageGroup.ageMax` | int | 비교에 쓴 연령대 |
| `intake.carbo`, `intake.protein`, `intake.fat` | number | 그날 합계(g) |
| `average.carbo`, `average.protein`, `average.fat` | number | 연령대 하루 평균(g) |
| `comparison.carbo`, `comparison.protein`, `comparison.fat` | object | 영양소별 비교 |
| `comparison.*.ratio` | number | 평균 대비 비율(%) |
| `comparison.*.status` | enum | `LOW`, `PROPER`, `HIGH` |

```json
{
  "status": 200,
  "data": {
    "date": "2026-12-15",
    "mealCount": 1,
    "mealTypes": ["BREAKFAST"],
    "ageGroup": { "ageMin": 19, "ageMax": 29 },
    "intake": { "carbo": 60.96, "protein": 35.11, "fat": 16.81 },
    "average": { "carbo": 250.99, "protein": 80.81, "fat": 65.79 },
    "comparison": {
      "carbo": { "ratio": 24.3, "status": "LOW" },
      "protein": { "ratio": 43.4, "status": "LOW" },
      "fat": { "ratio": 25.6, "status": "LOW" }
    }
  }
}
```

**에러**: 400 `INVALID_INPUT`, 401 `UNAUTHORIZED`, 404 `MEAL_RECORD_NOT_FOUND`, 500 `AGE_GROUP_NOT_FOUND`

### 4.4 내 식습관 기록 목록

`GET /api/meals/me` · 권한: 로그인

내 기록을 섭취 날짜 내림차순으로 돌려준다. 날짜가 같으면 기록 ID가 큰 것이 먼저다.

**쿼리 파라미터**

| 이름 | 타입 | 필수 | 설명 |
|---|---|---|---|
| `date` | date | 선택 | 이 날짜의 기록만 조회 |
| `page`, `size` | int | 선택 | 1.3 참고 |

**응답 200** `data.content[]`

| 필드 | 타입 | 설명 |
|---|---|---|
| `mealRecordId` | long | 기록 ID |
| `mealType` | enum | 끼니 |
| `eatenDate` | date | 섭취 날짜 |
| `carbo`, `protein`, `fat` | number | 끼니 합계(g) |
| `createdAt` | datetime | 기록 일시 |

```json
{
  "status": 200,
  "data": {
    "content": [
      {
        "mealRecordId": 1,
        "mealType": "BREAKFAST",
        "eatenDate": "2026-12-15",
        "carbo": 60.96,
        "protein": 35.11,
        "fat": 16.81,
        "createdAt": "2026-12-15T08:30:00"
      }
    ],
    "page": 0,
    "size": 20,
    "totalElements": 1,
    "totalPages": 1,
    "hasNext": false
  }
}
```

**에러**: 400 `INVALID_INPUT`, 401 `UNAUTHORIZED`

## 5. 만성질환 진단

진단 순서는 화면이 정한다. 원본과 같이 BMI → 당뇨 → 고지혈증 → 고혈압 → COPD → 심혈관 순으로 보여 주되, 서버에는 마지막에 **한 번에 제출**(5.3)한다. 단계별 중간 저장은 없다.

### 5.1 질환과 설문 목록

`GET /api/diseases` · 권한: 로그인

질환 5종과 각 질환의 설문 문항 47개를 한 번에 돌려준다. 질환은 설문 진행 순서(당뇨 → 고지혈증 → 고혈압 → COPD → 심혈관)로, 문항은 `seq` 오름차순으로 정렬한다.

**응답 200** `data[]`

| 필드 | 타입 | 설명 |
|---|---|---|
| `diseaseId` | long | 질환 ID |
| `code` | enum | 질환 코드 |
| `name` | string | 질환명 |
| `questions[]` | array | 이 질환의 설문 문항 |
| `questions[].questionId` | long | 문항 ID. 5.3에 이 값을 보낸다 |
| `questions[].seq` | int | 전체 문항 번호(1~47) |
| `questions[].content` | string | 문항 내용 |

```json
{
  "status": 200,
  "data": [
    {
      "diseaseId": 1,
      "code": "DANG",
      "name": "당뇨병",
      "questions": [
        { "questionId": 1, "seq": 1, "content": "과거에 비해 많은 양의 물을 마시게 되었나요?" },
        { "questionId": 2, "seq": 2, "content": "물을 다량 마셔도 입안이 계속 마르고 혀가 건조한 듯한 느낌을 받으시나요?" }
      ]
    }
  ]
}
```

원인 문구(`cause_1~3`)는 이 응답에 넣지 않는다. 결과 화면(5.3, 5.5)에서만 쓴다.

**에러**: 401 `UNAUTHORIZED`

### 5.2 BMI 계산

`GET /api/diagnoses/bmi` · 권한: 로그인

저장하지 않고 계산만 한다. BMI 입력 화면에서 바로 결과를 보여 줄 때 쓴다.

**쿼리 파라미터**

| 이름 | 타입 | 필수 | 검증 |
|---|---|---|---|
| `height` | number | 필수 | 50~250 (cm) |
| `weight` | number | 필수 | 10~500 (kg) |

**응답 200** `data`

| 필드 | 타입 | 설명 |
|---|---|---|
| `bmi` | number | `몸무게 ÷ (키/100)²`, 소수 첫째 자리 반올림 |

```json
{
  "status": 200,
  "data": { "bmi": 22.5 }
}
```

**에러**: 400 `INVALID_INPUT`, 401 `UNAUTHORIZED`

### 5.3 질환 진단 제출

`POST /api/diagnoses` · 권한: 로그인

키·몸무게와 해당되는 설문 문항을 제출하면 서버가 점수를 계산해 저장하고, 결과와 추천 음식을 돌려준다.

**요청 본문**

| 필드 | 타입 | 필수 | 검증 |
|---|---|---|---|
| `height` | number | 필수 | 50~250 (cm) |
| `weight` | number | 필수 | 10~500 (kg) |
| `checkedQuestionIds` | long 배열 | 필수 | **체크한(해당되는) 문항**의 ID만 보낸다. 빈 배열 가능. 존재하는 ID. 중복 불가 |

```json
{
  "height": 170.0,
  "weight": 65.0,
  "checkedQuestionIds": [1, 2, 5, 12, 20, 21, 41, 44]
}
```

**처리 규칙** (한 트랜잭션)

1. `bmi`를 5.2와 같은 식으로 계산한다.
2. 질환별로 `checkedCount`(체크한 문항 수)와 `totalCount`(그 질환의 전체 문항 수), `percentage = checkedCount × 100 ÷ totalCount`(정수 나눗셈, 소수 버림)를 구한다.
3. 최고 점수 질환을 고른다. 동점이면 질환 ID가 작은 쪽(당뇨 > 고지혈증 > 고혈압 > COPD > 심혈관)이다.
4. 5개 점수가 모두 0이면 `topDisease`는 null, `recommendedFoods`는 빈 배열이다.
5. `diagnosis_result_`와 질환별 `diagnosis_score_` 5행을 저장한다. `user_id`는 로그인한 사용자로 저장한다.

**응답 201** `data`

| 필드 | 타입 | 설명 |
|---|---|---|
| `diagnosisResultId` | long | 진단 결과 ID |
| `height`, `weight` | number | 입력한 키·몸무게 |
| `bmi` | number | BMI |
| `scores[]` | array | 질환별 점수 5개. 설문 진행 순서 |
| `scores[].diseaseId`, `scores[].code`, `scores[].name` | | 질환 정보 |
| `scores[].checkedCount` | int | 체크한 문항 수 |
| `scores[].totalCount` | int | 그 질환의 전체 문항 수 |
| `scores[].percentage` | int | 점수(0~100) |
| `scores[].ratioOfTotal` | number, null | 5개 점수 합 대비 비율(%). 합이 0이면 null |
| `topDisease` | object, null | 점수가 가장 높은 질환. 모두 0이면 null |
| `topDisease.diseaseId`, `topDisease.code`, `topDisease.name` | | 질환 정보 |
| `topDisease.causes` | string 배열 | 원인 문구 3줄 |
| `recommendedFoods[]` | array | 추천 음식 3개. `rankNo` 오름차순. 없으면 빈 배열 |
| `recommendedFoods[].rankNo` | int | 추천 순서(1~3) |
| `recommendedFoods[].foodItemId`, `.code`, `.name`, `.imageUrl` | | 음식 정보. 6.1과 같은 형식 |
| `createdAt` | datetime | 진단 일시 |

```json
{
  "status": 201,
  "data": {
    "diagnosisResultId": 1,
    "height": 170.0,
    "weight": 65.0,
    "bmi": 22.5,
    "scores": [
      { "diseaseId": 1, "code": "DANG", "name": "당뇨병", "checkedCount": 3, "totalCount": 10, "percentage": 30, "ratioOfTotal": 31.6 },
      { "diseaseId": 2, "code": "GOJI", "name": "고지혈증", "checkedCount": 1, "totalCount": 8, "percentage": 12, "ratioOfTotal": 12.6 },
      { "diseaseId": 3, "code": "HIGHBLOOD", "name": "고혈압", "checkedCount": 2, "totalCount": 8, "percentage": 25, "ratioOfTotal": 26.3 },
      { "diseaseId": 4, "code": "COPD", "name": "만성 폐쇄성 폐질환", "checkedCount": 0, "totalCount": 14, "percentage": 0, "ratioOfTotal": 0.0 },
      { "diseaseId": 5, "code": "SIMHYAL", "name": "심혈관질환", "checkedCount": 2, "totalCount": 7, "percentage": 28, "ratioOfTotal": 29.5 }
    ],
    "topDisease": {
      "diseaseId": 1,
      "code": "DANG",
      "name": "당뇨병",
      "causes": [
        "-운동량 부족",
        "-약물(스테로이드제제, 면역억제제, 이뇨제) 복용",
        "-노화, 스트레스, 과식, 비만, 유전 등"
      ]
    },
    "recommendedFoods": [
      { "rankNo": 1, "foodItemId": 15, "code": "watermelon", "name": "수박", "imageUrl": "/images/foods/watermelon.png" },
      { "rankNo": 2, "foodItemId": 2, "code": "bam", "name": "밤", "imageUrl": "/images/foods/bam.png" },
      { "rankNo": 3, "foodItemId": 3, "code": "blueberry", "name": "블루베리", "imageUrl": "/images/foods/blueberry.png" }
    ],
    "createdAt": "2026-12-15T11:00:00"
  }
}
```

**에러**: 400 `INVALID_INPUT`, 400 `INVALID_QUESTION`, 401 `UNAUTHORIZED`, 403 `FORBIDDEN`

### 5.4 내 진단 이력 목록

`GET /api/diagnoses/me` · 권한: 로그인

내 진단 결과를 최신순으로 돌려준다. 쿼리 파라미터는 `page`, `size`다.

**응답 200** `data.content[]`

| 필드 | 타입 | 설명 |
|---|---|---|
| `diagnosisResultId` | long | 진단 결과 ID |
| `bmi` | number | BMI |
| `topDisease` | object, null | 최고 점수 질환(`code`, `name`). 모두 0이면 null |
| `topPercentage` | int | 최고 점수. 모두 0이면 0 |
| `createdAt` | datetime | 진단 일시 |

```json
{
  "status": 200,
  "data": {
    "content": [
      {
        "diagnosisResultId": 1,
        "bmi": 22.5,
        "topDisease": { "code": "DANG", "name": "당뇨병" },
        "topPercentage": 30,
        "createdAt": "2026-12-15T11:00:00"
      }
    ],
    "page": 0,
    "size": 20,
    "totalElements": 1,
    "totalPages": 1,
    "hasNext": false
  }
}
```

**에러**: 400 `INVALID_INPUT`, 401 `UNAUTHORIZED`

### 5.5 진단 결과 상세

`GET /api/diagnoses/{id}` · 권한: 본인

**경로 변수**

| 이름 | 타입 | 설명 |
|---|---|---|
| `id` | long | 진단 결과 ID |

**응답 200** `data`: 5.3의 응답과 같은 구조다.

- `scores`의 `checkedCount`, `totalCount`, `percentage`는 진단 당시 저장된 값이다.
- `topDisease.causes`와 `recommendedFoods`는 **조회 시점의** 기준 데이터(`disease_`, `disease_food_`)로 만든다. 나중에 기준 데이터가 바뀌면 이전 진단 결과에도 바뀐 내용이 보인다.
- 다른 회원의 결과이거나 없는 ID면 같은 404로 응답한다(가정 9).

**에러**: 401 `UNAUTHORIZED`, 404 `DIAGNOSIS_NOT_FOUND`

## 6. 음식

### 6.1 추천 음식 목록

`GET /api/foods` · 권한: 공개

음식 15종을 ID 오름차순으로 돌려준다. 페이징하지 않는다. 메인 화면의 대표 음식 7종(버섯, 토마토, 사과, 복숭아, 수박, 블루베리, 쌀)과 영양 결과의 추천 9종(빵, 쌀, 고구마, 고기, 생선, 밤, 우유, 견과류, 연어)은 화면이 `code`로 골라 보여 준다. 서버에는 그룹 정보가 없다.

**응답 200** `data[]`

| 필드 | 타입 | 설명 |
|---|---|---|
| `foodItemId` | long | 음식 ID |
| `code` | string | 고유 코드 (`apple`, `mushroom` …). 6.2의 경로에 쓴다 |
| `name` | string | 이름 |
| `imageUrl` | string, null | 이미지 URL. 이미지 파일이 없으면 null |

```json
{
  "status": 200,
  "data": [
    { "foodItemId": 1, "code": "apple", "name": "사과", "imageUrl": "/images/foods/apple.png" },
    { "foodItemId": 2, "code": "bam", "name": "밤", "imageUrl": "/images/foods/bam.png" }
  ]
}
```

### 6.2 음식 상세

`GET /api/foods/{code}` · 권한: 공개

화면 템플릿 1개로 모든 음식을 보여 준다. 음식 정보와 구매 링크 목록을 돌려준다.

**경로 변수**

| 이름 | 타입 | 설명 |
|---|---|---|
| `code` | string | 음식 코드 (`apple` 등) |

**응답 200** `data`

| 필드 | 타입 | 설명 |
|---|---|---|
| `foodItemId` | long | 음식 ID |
| `code`, `name`, `imageUrl` | | 6.1과 같다 |
| `links[]` | array | 구매 링크. ID 오름차순. 없으면 빈 배열 |
| `links[].linkId` | long | 링크 ID |
| `links[].title` | string | 상품명 |
| `links[].url` | string | 구매 페이지 주소. 화면에서 새 탭으로 연다 |

```json
{
  "status": 200,
  "data": {
    "foodItemId": 1,
    "code": "apple",
    "name": "사과",
    "imageUrl": "/images/foods/apple.png",
    "links": [
      { "linkId": 1, "title": "사과 샘플 상품 1", "url": "https://example.com/shop/apple/1" },
      { "linkId": 2, "title": "사과 샘플 상품 2", "url": "https://example.com/shop/apple/2" }
    ]
  }
}
```

링크 데이터는 더미다. 돌아가기 목적지(메인 / 영양 결과 / 질환 결과)는 서버가 아니라 화면이 정한다(FR-405).

**에러**: 404 `FOOD_NOT_FOUND`

## 7. 확인 요청

0절의 가정을 확정하면 0-1로 옮기고 본문을 고친다.

| 확인할 내용 | 관련 |
|---|---|
| 화면 방식(REST + 정적 화면 vs Thymeleaf). 이 문서 전체가 REST를 가정한다 | 가정 1 |
| 세션 + CSRF 방식 사용 여부, 세션 유효 시간 | 가정 2 |
| 가입 입력 규칙(아이디·비밀번호·나이) | 가정 3 |
| 같은 날 같은 끼니 재진단: 추가 / 덮어쓰기 | 가정 4 |
| 부족·적정·과다 기준(±10%) | 가정 5 |
| 12세 미만 사용자 처리 | 가정 6 |
| 비회원 허용 범위(음식 목록·상세만 공개) | 가정 8 |
| 남의 진단 결과 접근 시 403 대신 404 | 가정 9 |
| 안내 문구를 서버가 아니라 화면이 만드는 방식 | 가정 13 |
| 이력 API(4.4, 5.4, 5.5)를 이번 범위에 포함할지 | 요구사항 FR-5xx |
