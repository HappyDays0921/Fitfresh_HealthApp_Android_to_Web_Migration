
-- 식습관: 음식 종류별 탄/단/지 (원본 healthdata_2.java 값. 과일류만 지방 20.8 -> 0.3, 탄수화물 5 -> 14로 보정)
INSERT INTO food_category_ (name, example, carbo, protein, fat, sort_order) VALUES
('밥류', '백미, 현미, 콩밥 등', 43.36, 5.12, 0.84, 1),
('어류', '고등어, 갈치 등', 0.05, 11.99, 5.07, 2),
('면류', '칼국수, 우동, 짜장면, 라면, 컵라면 등', 91.25, 14.5, 16.5, 3),
('빵류', '식빵 등', 19.9, 3.6, 7, 4),
('패스트푸드', '피자, 햄버거, 떡볶이', 92.94, 18.13, 16.45, 5),
('찌개류', '된장찌개, 김치찌개, 미역국', 17.55, 18, 10.9, 6),
('달걀, 두부류', NULL, 5.84, 17.59, 4.8, 7),
('볶음류', '제육, 불고기 등', 4.8, 14.1, 15.1, 8),
('튀김류', '치킨, 돈까스, 새우튀김, 부침개 등', 16.51, 9.34, 12.81, 9),
('채소류', '시금치, 콩나물, 쌈채소류 등', 3.58, 4.19, 2.91, 10),
('장류', '고추장, 된장, 쌈장 등', 36.62, 9.09, 4.48, 11),
('쌈채소류', '상추, 깻잎 등', 3.5, 2, 0.5, 12),
('발효식품', '김치, 장아찌 등', 6.5, 1.42, 0.2, 13),
('알코올', NULL, 1.86, 0.5, 0, 14),
('스낵류', NULL, 5.81, 0.87, 2.32, 15),
('구황작물류', '고구마, 감자 등', 18.8, 1.8, 0.1, 16),
('유제품류', '요거트, 우유, 치즈 등', 4.17, 4.69, 5.1, 17),
('과일류', '사과, 배, 귤, 포도, 망고 등', 14, 0.71, 0.3, 18),
('카페인류', '커피, 초코, 녹차 등', 40.66, 4.76, 20.8, 19);

-- 연령대별 1일 평균 섭취량 g (출처: KHIDI 국민영양통계 2023, 남녀 전체 평균. 65세 이상은 age_max 120)
INSERT INTO age_group_average_ (age_min, age_max, carbo, protein, fat) VALUES
(12, 18, 266.37, 76.53, 60.87),
(19, 29, 250.99, 80.81, 65.79),
(30, 49, 256.29, 74.46, 58.19),
(50, 64, 265.28, 68.44, 46.54),
(65, 120, 254.16, 58.84, 35.02);

-- 질환 5종 (원인 문구는 원본 healthdata_symptom_result.java, 오타 수정)
INSERT INTO disease_ (code, name, cause_1, cause_2, cause_3) VALUES
('DANG', '당뇨병', '-운동량 부족', '-약물(스테로이드제제, 면역억제제, 이뇨제) 복용', '-노화, 스트레스, 과식, 비만, 유전 등'),
('GOJI', '고지혈증', '-유전적 요인', '-비만, 잦은 음주, 야식/폭식, 과로, 운동 부족', '-당뇨병'),
('HIGHBLOOD', '고혈압', '-유전, 음주, 흡연, 고령', '-운동 부족, 짜게 먹는 식습관, 스트레스', '-약물 요인(경구 피임약, 제산제, 항염제, 식욕억제제) 복용'),
('COPD', '만성 폐쇄성 폐질환', '-흡연, 유해물질 노출(유기물, 무기물, 화학물질, 가스, 매연 등)', '-환기가 되지 않는 주거지에서 조리와 난방으로 사용하는 유기물 에너지의 연소로 인한 실내 공기 오염', '-비만, 나트륨, 설탕 및 지방이 많은 식단, 약물의 남용, 알코올 남용, 자간전증 또는 독소혈증'),
('SIMHYAL', '심혈관질환', '-고혈압, 높은 콜레스테롤, 담배사용', '-당뇨병, 가족력, 심장병, 신체 활동 부족', '-노화, 스트레스, 과식, 비만, 유전 등');

-- 설문 47문항 (원본 레이아웃 XML 문구, 오타 수정)
INSERT INTO survey_question_ (disease_id, seq, content) SELECT d.id, v.seq, v.content FROM disease_ d, (
SELECT 1 AS seq, '과거에 비해 많은 양의 물을 마시게 되었나요?' AS content
 UNION ALL SELECT 2 AS seq, '물을 다량 마셔도 입안이 계속 마르고 혀가 건조한 듯한 느낌을 받으시나요?' AS content
 UNION ALL SELECT 3 AS seq, '자다 깨서 화장실을 갈 정도로 소변량이 늘었나요?' AS content
 UNION ALL SELECT 4 AS seq, '소변에서 평소와 다른 냄새가 나거나 거품이 오랫동안 사라지지 않나요?' AS content
 UNION ALL SELECT 5 AS seq, '식사를 마친 뒤 얼마 지나지 않아 새로운 음식을 찾게 되나요?' AS content
 UNION ALL SELECT 6 AS seq, '섭취량에 비해 살이 많이 빠지거나 쪘나요?' AS content
 UNION ALL SELECT 7 AS seq, '충분한 휴식을 취해도 지속적으로 피로감을 느끼나요?' AS content
 UNION ALL SELECT 8 AS seq, '사물을 보는데 초점이 어긋나고 시야가 침침해진 것을 느끼셨나요?' AS content
 UNION ALL SELECT 9 AS seq, '손발저림을 자주 느끼나요?' AS content
 UNION ALL SELECT 10 AS seq, '전에 비해 상처 회복 속도가 느리거나 염증이 잘 생기는 증상이 있나요?' AS content
) v WHERE d.code = 'DANG';
INSERT INTO survey_question_ (disease_id, seq, content) SELECT d.id, v.seq, v.content FROM disease_ d, (
SELECT 11 AS seq, '충분한 휴식을 취해도 지속적으로 피로감을 느끼나요?' AS content
 UNION ALL SELECT 12 AS seq, '과거에 비해 피부가 건조해지고 탄력이 떨어지며, 칙칙해졌다고 느끼나요?' AS content
 UNION ALL SELECT 13 AS seq, '가슴이 답답하며 불편감과 함께 가슴 통증이 발생하나요?' AS content
 UNION ALL SELECT 14 AS seq, '호흡곤란을 겪은 적이 있나요?' AS content
 UNION ALL SELECT 15 AS seq, '전에 비해 심장 박동이 불규칙해졌다고 느끼나요?' AS content
 UNION ALL SELECT 16 AS seq, '눈꺼풀 가장자리의 살점이 노랗게 튀어나왔나요?' AS content
 UNION ALL SELECT 17 AS seq, '눈의 각막 가장자리가 백색을 띠고 있나요?' AS content
 UNION ALL SELECT 18 AS seq, '손등과 무릎 등에 황색의 살갗이 돋아나는 발진이 있나요?' AS content
) v WHERE d.code = 'GOJI';
INSERT INTO survey_question_ (disease_id, seq, content) SELECT d.id, v.seq, v.content FROM disease_ d, (
SELECT 19 AS seq, '뒤통수 부위에 두통이 발생하나요?' AS content
 UNION ALL SELECT 20 AS seq, '주로 아침에 발생하여 몇시간 후에 사라지나요?' AS content
 UNION ALL SELECT 21 AS seq, '두통, 코피, 안면홍조 증상이 있나요?' AS content
 UNION ALL SELECT 22 AS seq, '수면 무호흡증이 있나요?' AS content
 UNION ALL SELECT 23 AS seq, '어지럼증이 자주, 반복적으로 나타나나요?' AS content
 UNION ALL SELECT 24 AS seq, '뒷목이 뻣뻣한 증상이 있나요?' AS content
 UNION ALL SELECT 25 AS seq, '화가 날 때마다 목덜미가 당기는 증상이 있나요?' AS content
 UNION ALL SELECT 26 AS seq, '스트레스나 불안 때문에 가슴 두근거림, 두통, 어지러움증이 발생하나요?' AS content
) v WHERE d.code = 'HIGHBLOOD';
INSERT INTO survey_question_ (disease_id, seq, content) SELECT d.id, v.seq, v.content FROM disease_ d, (
SELECT 27 AS seq, '간헐적인 기침이 나오다 점점 잦은 기침이 온종일 지속되나요?' AS content
 UNION ALL SELECT 28 AS seq, '기침 이후에 소량의 끈끈한 가래가 발생하나요?' AS content
 UNION ALL SELECT 29 AS seq, '호흡곤란 증상이 나타나나요?' AS content
 UNION ALL SELECT 30 AS seq, '가슴을 꽉 조여오는 듯한 답답함을 느끼나요?' AS content
 UNION ALL SELECT 31 AS seq, '흡연자의 경우 첫 담배를 필 때 기침이 잦게 나나요?' AS content
 UNION ALL SELECT 32 AS seq, '온도차가 많이 나는 곳에서 기침이 많이 나오나요?' AS content
 UNION ALL SELECT 33 AS seq, '피로감을 느끼나요?' AS content
 UNION ALL SELECT 34 AS seq, '과거에 비해 심하게 체중이 감소했나요?' AS content
 UNION ALL SELECT 35 AS seq, '숨을 쉴 때 목 쉰 소리를 내나요?' AS content
 UNION ALL SELECT 36 AS seq, '식욕이 과거에 비해 심각하게 줄어들었나요?' AS content
 UNION ALL SELECT 37 AS seq, '근래에 체중이 급격히 감소했나요?' AS content
 UNION ALL SELECT 38 AS seq, '흉부가 맥주통처럼 부풀어 오르나요?' AS content
 UNION ALL SELECT 39 AS seq, '입술이나 안면이 파랗게 변했나요?' AS content
 UNION ALL SELECT 40 AS seq, '손가락 끝이 둥글게 변형되었나요?' AS content
) v WHERE d.code = 'COPD';
INSERT INTO survey_question_ (disease_id, seq, content) SELECT d.id, v.seq, v.content FROM disease_ d, (
SELECT 41 AS seq, '크게 힘든 일을 하지 않았음에도 가슴이 답답하고 통증, 불편함을 느끼나요?' AS content
 UNION ALL SELECT 42 AS seq, '숨쉬기에 어려움이 있나요?' AS content
 UNION ALL SELECT 43 AS seq, '피로감을 느끼나요?' AS content
 UNION ALL SELECT 44 AS seq, '손, 발, 발목, 다리, 복부에 부종이 있나요?' AS content
 UNION ALL SELECT 45 AS seq, '심장박동의 변화가 있나요?' AS content
 UNION ALL SELECT 46 AS seq, '현기증을 느끼거나 기절을 한 적이 있나요?' AS content
 UNION ALL SELECT 47 AS seq, '심장에 콕콕 찌르는 통증 혹은 묵직한 통증이 반복되나요?' AS content
) v WHERE d.code = 'SIMHYAL';

-- 추천 음식 15종 (image_name은 원본 drawable 파일명)
INSERT INTO food_item_ (code, name, image_name) VALUES
('apple', '사과', 'apple.png'),
('bam', '밤', 'bam.png'),
('blueberry', '블루베리', 'blueberry.png'),
('bread', '빵', 'bread.png'),
('fish', '생선', 'fish.png'),
('meat', '고기', 'meat.png'),
('milk', '우유', 'milk.png'),
('mushroom', '버섯', 'mushroom.png'),
('nut', '견과류', 'nut.png'),
('peach', '복숭아', 'peach.png'),
('rice', '쌀', 'rice.png'),
('salmon', '연어', 'salmon.png'),
('sweetpotato', '고구마', 'sweetpotato.png'),
('tomato', '토마토', 'tomato.png'),
('watermelon', '수박', 'watermelon.png');

-- 음식별 구매 링크 (더미 데이터: 음식당 3개)
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '사과 샘플 상품 1', 'https://example.com/shop/apple/1' FROM food_item_ WHERE code = 'apple';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '사과 샘플 상품 2', 'https://example.com/shop/apple/2' FROM food_item_ WHERE code = 'apple';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '사과 샘플 상품 3', 'https://example.com/shop/apple/3' FROM food_item_ WHERE code = 'apple';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '밤 샘플 상품 1', 'https://example.com/shop/bam/1' FROM food_item_ WHERE code = 'bam';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '밤 샘플 상품 2', 'https://example.com/shop/bam/2' FROM food_item_ WHERE code = 'bam';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '밤 샘플 상품 3', 'https://example.com/shop/bam/3' FROM food_item_ WHERE code = 'bam';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '블루베리 샘플 상품 1', 'https://example.com/shop/blueberry/1' FROM food_item_ WHERE code = 'blueberry';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '블루베리 샘플 상품 2', 'https://example.com/shop/blueberry/2' FROM food_item_ WHERE code = 'blueberry';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '블루베리 샘플 상품 3', 'https://example.com/shop/blueberry/3' FROM food_item_ WHERE code = 'blueberry';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '빵 샘플 상품 1', 'https://example.com/shop/bread/1' FROM food_item_ WHERE code = 'bread';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '빵 샘플 상품 2', 'https://example.com/shop/bread/2' FROM food_item_ WHERE code = 'bread';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '빵 샘플 상품 3', 'https://example.com/shop/bread/3' FROM food_item_ WHERE code = 'bread';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '생선 샘플 상품 1', 'https://example.com/shop/fish/1' FROM food_item_ WHERE code = 'fish';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '생선 샘플 상품 2', 'https://example.com/shop/fish/2' FROM food_item_ WHERE code = 'fish';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '생선 샘플 상품 3', 'https://example.com/shop/fish/3' FROM food_item_ WHERE code = 'fish';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '고기 샘플 상품 1', 'https://example.com/shop/meat/1' FROM food_item_ WHERE code = 'meat';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '고기 샘플 상품 2', 'https://example.com/shop/meat/2' FROM food_item_ WHERE code = 'meat';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '고기 샘플 상품 3', 'https://example.com/shop/meat/3' FROM food_item_ WHERE code = 'meat';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '우유 샘플 상품 1', 'https://example.com/shop/milk/1' FROM food_item_ WHERE code = 'milk';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '우유 샘플 상품 2', 'https://example.com/shop/milk/2' FROM food_item_ WHERE code = 'milk';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '우유 샘플 상품 3', 'https://example.com/shop/milk/3' FROM food_item_ WHERE code = 'milk';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '버섯 샘플 상품 1', 'https://example.com/shop/mushroom/1' FROM food_item_ WHERE code = 'mushroom';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '버섯 샘플 상품 2', 'https://example.com/shop/mushroom/2' FROM food_item_ WHERE code = 'mushroom';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '버섯 샘플 상품 3', 'https://example.com/shop/mushroom/3' FROM food_item_ WHERE code = 'mushroom';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '견과류 샘플 상품 1', 'https://example.com/shop/nut/1' FROM food_item_ WHERE code = 'nut';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '견과류 샘플 상품 2', 'https://example.com/shop/nut/2' FROM food_item_ WHERE code = 'nut';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '견과류 샘플 상품 3', 'https://example.com/shop/nut/3' FROM food_item_ WHERE code = 'nut';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '복숭아 샘플 상품 1', 'https://example.com/shop/peach/1' FROM food_item_ WHERE code = 'peach';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '복숭아 샘플 상품 2', 'https://example.com/shop/peach/2' FROM food_item_ WHERE code = 'peach';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '복숭아 샘플 상품 3', 'https://example.com/shop/peach/3' FROM food_item_ WHERE code = 'peach';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '쌀 샘플 상품 1', 'https://example.com/shop/rice/1' FROM food_item_ WHERE code = 'rice';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '쌀 샘플 상품 2', 'https://example.com/shop/rice/2' FROM food_item_ WHERE code = 'rice';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '쌀 샘플 상품 3', 'https://example.com/shop/rice/3' FROM food_item_ WHERE code = 'rice';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '연어 샘플 상품 1', 'https://example.com/shop/salmon/1' FROM food_item_ WHERE code = 'salmon';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '연어 샘플 상품 2', 'https://example.com/shop/salmon/2' FROM food_item_ WHERE code = 'salmon';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '연어 샘플 상품 3', 'https://example.com/shop/salmon/3' FROM food_item_ WHERE code = 'salmon';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '고구마 샘플 상품 1', 'https://example.com/shop/sweetpotato/1' FROM food_item_ WHERE code = 'sweetpotato';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '고구마 샘플 상품 2', 'https://example.com/shop/sweetpotato/2' FROM food_item_ WHERE code = 'sweetpotato';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '고구마 샘플 상품 3', 'https://example.com/shop/sweetpotato/3' FROM food_item_ WHERE code = 'sweetpotato';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '토마토 샘플 상품 1', 'https://example.com/shop/tomato/1' FROM food_item_ WHERE code = 'tomato';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '토마토 샘플 상품 2', 'https://example.com/shop/tomato/2' FROM food_item_ WHERE code = 'tomato';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '토마토 샘플 상품 3', 'https://example.com/shop/tomato/3' FROM food_item_ WHERE code = 'tomato';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '수박 샘플 상품 1', 'https://example.com/shop/watermelon/1' FROM food_item_ WHERE code = 'watermelon';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '수박 샘플 상품 2', 'https://example.com/shop/watermelon/2' FROM food_item_ WHERE code = 'watermelon';
INSERT INTO food_link_ (food_item_id, title, url) SELECT id, '수박 샘플 상품 3', 'https://example.com/shop/watermelon/3' FROM food_item_ WHERE code = 'watermelon';

-- 질환별 추천 음식 1~3순위 (원본 healthdata_symptom_result.java의 suggest1~3 분기)
INSERT INTO disease_food_ (disease_id, food_item_id, rank_no)
SELECT d.id, f.id, v.rank_no FROM disease_ d JOIN (
SELECT 1 AS rank_no, 'watermelon' AS fcode
 UNION ALL SELECT 2 AS rank_no, 'bam' AS fcode
 UNION ALL SELECT 3 AS rank_no, 'blueberry' AS fcode
) v JOIN food_item_ f ON f.code = v.fcode WHERE d.code = 'DANG';
INSERT INTO disease_food_ (disease_id, food_item_id, rank_no)
SELECT d.id, f.id, v.rank_no FROM disease_ d JOIN (
SELECT 1 AS rank_no, 'nut' AS fcode
 UNION ALL SELECT 2 AS rank_no, 'blueberry' AS fcode
 UNION ALL SELECT 3 AS rank_no, 'apple' AS fcode
) v JOIN food_item_ f ON f.code = v.fcode WHERE d.code = 'GOJI';
INSERT INTO disease_food_ (disease_id, food_item_id, rank_no)
SELECT d.id, f.id, v.rank_no FROM disease_ d JOIN (
SELECT 1 AS rank_no, 'blueberry' AS fcode
 UNION ALL SELECT 2 AS rank_no, 'tomato' AS fcode
 UNION ALL SELECT 3 AS rank_no, 'apple' AS fcode
) v JOIN food_item_ f ON f.code = v.fcode WHERE d.code = 'HIGHBLOOD';
INSERT INTO disease_food_ (disease_id, food_item_id, rank_no)
SELECT d.id, f.id, v.rank_no FROM disease_ d JOIN (
SELECT 1 AS rank_no, 'watermelon' AS fcode
 UNION ALL SELECT 2 AS rank_no, 'peach' AS fcode
 UNION ALL SELECT 3 AS rank_no, 'blueberry' AS fcode
) v JOIN food_item_ f ON f.code = v.fcode WHERE d.code = 'COPD';
INSERT INTO disease_food_ (disease_id, food_item_id, rank_no)
SELECT d.id, f.id, v.rank_no FROM disease_ d JOIN (
SELECT 1 AS rank_no, 'watermelon' AS fcode
 UNION ALL SELECT 2 AS rank_no, 'nut' AS fcode
 UNION ALL SELECT 3 AS rank_no, 'bam' AS fcode
) v JOIN food_item_ f ON f.code = v.fcode WHERE d.code = 'SIMHYAL';
