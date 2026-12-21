/*
===============================================================================
SQL & 데이터베이스 통합 개인과제

Part 5. 윈도우 함수를 활용한 영업부서 및 제품별 판매 실적 분석
===============================================================================

[과제 개요 및 실무 시나리오]
개별 거래를 유지하면서 부서 평균과 전체 판매금액 및 거래 비중을 분석합니다.

[과제 목표]
윈도우 함수, CASE WHEN 및 비즈니스 지표 해석

[사용 환경]
- PostgreSQL, DBeaver

[데이터베이스 준비 안내]
Part 0 SQL을 실행하여 관계형 테이블을 준비하세요.
분석 기간: 2025-04-01 이상, 2025-07-01 미만
반품을 제외한 모든 판매 거래를 분석합니다. 결제 상태는 제한하지 않습니다.
할인 등이 반영된 sale_amount를 사용하며 기존 테이블을 수정하거나 삭제하지 않습니다.

[사용 데이터]
- 원본 파일: 제약회사_제품판매_데이터.csv
- 스키마: part5 (작업 스키마), part4 (분석 원본 View의 스키마)
- 테이블: sales, products, product_groups, customers, sales_departments
- 분석 데이터: part4.base_sales (Part 4에서 생성한 View)

[주요 컬럼]
- base_sales:
  sale_id, sale_date, sales_dept_id, sales_dept_name,
  product_name, sale_amount

- 분석 생성 컬럼:
  · dept_avg_sales: 부서 평균 거래 판매금액
  · dept_total_sales: 부서 전체 판매금액
  · sales_diff: 개별 거래 판매금액과 부서 평균의 차이
  · sales_ratio: 부서 전체 판매금액 대비 개별 거래 비중(%)
  · sales_level: 평균 초과, 평균 동일, 평균 미만

[제출 결과물]
- 문제별 SQL 코드, 실행 결과 또는 화면 캡처
- 검증 결과 및 판단 근거, 필수 설명(주석)
- 기존 Part 1~3과 동일한 GitHub 저장소에 제출

[실행 전 확인]
Part 4를 먼저 완료하고 base_sales View가 존재하는지 확인하세요.
part5 스키마를 작업 환경으로 설정하고 part4.base_sales View를 직접 사용한다.
Part 4에서 기간 및 반품 제외 조건을 적용했으므로 해당 View를 그대로 분석한다.
===============================================================================
*/

CREATE SCHEMA Part5;

SET search_path TO Part5;

SHOW search_path;

-- Part 4의 View 존재 여부 및 거래 건수를 확인
SELECT to_regclass('part4.base_sales') AS base_sales_view;

SELECT COUNT(*) AS base_sales_count
FROM part4.base_sales;

/* ============================================================================
문제 5-1. 윈도우 함수를 활용한 영업부서 및 제품별 판매 실적 분석
===============================================================================
[필수 요구사항]
1. Part 4에서 생성한 base_sales View를 사용하세요.
2. AVG(), SUM() 윈도우 함수로 다음 값을 계산하세요.
   dept_avg_sales: 부서 평균 거래 판매금액
   dept_total_sales: 부서 전체 판매금액
   sales_diff = sale_amount - dept_avg_sales
   sales_ratio = (sale_amount / dept_total_sales) * 100
3. CASE WHEN으로 sales_level을 생성하세요.
   평균 초과: 개별 금액 > 부서 평균
   평균 동일: 개별 금액 = 부서 평균
   평균 미만: 개별 금액 < 부서 평균
4. 다음 10개 컬럼을 출력하세요.
   sale_id, sale_date, sales_dept_name, product_name, sale_amount,
   dept_avg_sales, dept_total_sales, sales_diff, sales_ratio, sales_level
5. 평균, 차이, 비중은 소수점 둘째 자리까지 표시하세요.
   평균 초과 여부는 반올림 전 값으로 판단하세요.
6. sales_dept_id 오름차순, sale_amount 내림차순, sale_id 오름차순으로 정렬하세요.
7. 결과 행 수가 base_sales 행 수와 동일한지 확인하세요.

[유의사항]
정수 나눗셈 및 분모가 0인 경우를 고려하세요.
===============================================================================
*/

-- 5-1. 개별 거래의 영업부서 평균 대비 판매 실적 분석 SQL 작성

WITH dept_sales AS (
    SELECT
		b.sale_id,
		b.sale_date,
		b.sales_dept_id,
		b.sales_dept_name,
		b.product_name,
		b.sale_amount,
		AVG(b.sale_amount) OVER (PARTITION BY b.sales_dept_id) AS dept_avg_sales,
		SUM(b.sale_amount) OVER (PARTITION BY b.sales_dept_id) AS dept_total_sales
	FROM part4.base_sales AS b
)
SELECT
	sale_id,
	sale_date,
	sales_dept_name,
	product_name,
	sale_amount,
	ROUND(dept_avg_sales, 2) AS dept_avg_sales,
	dept_total_sales,
	ROUND(sale_amount - dept_avg_sales, 2) AS sales_diff,
	ROUND(100.0 * sale_amount / NULLIF(dept_total_sales, 0), 2) AS sales_ratio,
	CASE
		WHEN sale_amount > dept_avg_sales THEN '평균 초과'
		WHEN sale_amount = dept_avg_sales THEN '평균 동일'
		WHEN sale_amount < dept_avg_sales THEN '평균 미만'
		ELSE NULL
	END AS sales_level
FROM dept_sales
ORDER BY sales_dept_id ASC, sale_amount DESC, sale_id ASC;

-- 분석 결과와 base_sales의 행 수 비교 SQL 작성

WITH dept_sales AS (
	SELECT
		b.sale_id,
		AVG(b.sale_amount) OVER (PARTITION BY b.sales_dept_id) AS dept_avg_sales,
		SUM(b.sale_amount) OVER (PARTITION BY b.sales_dept_id) AS dept_total_sales
	FROM part4.base_sales AS b
)
SELECT
	(
	SELECT 
		COUNT(*) FROM part4.base_sales) AS base_sales_count,
		COUNT(*) AS analysis_count,
		COUNT(*) - (SELECT COUNT(*) FROM part4.base_sales
	) AS row_count_difference
FROM dept_sales;

-- 해석에 필요한 추가 확인 SQL 작성 (필요한 경우)

-- 1. [부서별 실적 비교]
SELECT
	sales_dept_id,
	sales_dept_name,
	COUNT(*) AS transaction_count,
	ROUND(AVG(sale_amount), 2) AS dept_avg_sales,
	SUM(sale_amount) AS dept_total_sales
FROM part4.base_sales
GROUP BY sales_dept_id, sales_dept_name
ORDER BY AVG(sale_amount) DESC, sales_dept_id ASC;

-- 2. [충청영업팀 최대 판매 비중 거래]
WITH dept_sales AS (
	SELECT
		sale_id,
		sales_dept_name,
		product_name,
		sale_amount,
		SUM(sale_amount) OVER (PARTITION BY sales_dept_id) AS dept_total_sales
	FROM part4.base_sales
	WHERE sales_dept_id = 'D05'
)
SELECT
	sale_id,
	sales_dept_name,
	product_name,
	sale_amount,
	dept_total_sales,
	ROUND(100.0 * sale_amount / NULLIF(dept_total_sales, 0), 2) AS sales_ratio
FROM dept_sales
ORDER BY sale_amount DESC, sale_id ASC
LIMIT 1;

/* 출력 결과
	1. 평균 판매금액 최상위: 충청영업팀, 1,560,650.13원
	2. 평균 판매금액 최하위: 강원영업팀, 618,447.81원
	3. 전체 판매금액 최상위: 호남영업팀, 34,490,967원
	4. 충청영업팀 최대 거래: 인펙트주, 4,074,000원
	5. 충청영업팀 전체 판매금액 대비 해당 거래의 비중: 17.40%
*/


/* ============================================================================
[필수 설명 및 결과 해석]
1. 평균 거래 판매금액이 가장 높은 부서와 낮은 부서 및 각각의 평균을 제시하세요.
답변: 
	1. 평균 거래 판매금액이 가장 높은 부서는 충청영업팀이다.
		거래 건수: 15건
		평균 판매금액: 1,560,650.13원

	2. 평균 거래 판매금액이 가장 낮은 부서는 강원영업팀이다.
		거래 건수: 16건
		평균 판매금액: 618,447.81원

	3. 두 부서는 거래 건수가 1건 차이지만,
	평균 거래 판매금액은 충청영업팀이 강원영업팀보다 높다.

2. 한 부서를 선택하여 판매 비중이 가장 높은 거래의 비중과 의미를 설명하세요.
답변: 
	1. 충청영업팀을 분석 대상으로 선택하였다.
		판매 ID: S20250315
		제품명: 인펙트주
		개별 판매금액: 4,074,000원
		부서 전체 판매금액: 23,409,752원
		판매 비중: 17.40%

	2. 해당 거래 한 건이 충청영업팀의 2분기 정상 거래 판매금액 중
	약 17.40%를 차지한다. 따라서 해당 거래의 규모가 부서 실적에서
	상당한 비중을 차지하며, 주요 거래의 영향도를 확인할 수 있다.

3. 평균 거래 판매금액 1위 부서가 전체 판매금액도 1위인지 거래 건수와 관련지어 설명하세요.
답변: 
	1. 평균 거래 판매금액 1위는 충청영업팀이며,
	전체 판매금액 1위는 호남영업팀이다.
		충청영업팀: 15건, 평균 1,560,650.13원, 합계 23,409,752원
		호남영업팀: 26건, 평균 1,326,575.65원, 합계 34,490,967원

	2. 호남영업팀은 평균 판매금액이 충청영업팀보다 낮지만 거래 건수가
	11건 더 많으므로 전체 판매금액은 11,081,215원 더 높게 나타났다.
	따라서, 전체 판매금액은 평균 거래 규모와 거래 건수의 영향을 함께 받는다.

4. 평균 및 전체 판매금액만으로 업무 성과를 평가할 때의 한계를 설명하세요.
답변: 
	1. 평균 거래 판매금액과 전체 판매금액은 거래 규모 및 실적을
	비교할 수 있지만, 고가 제품이나 대형 거래의 영향을 크게 받을 수 있다.

	2. 실제 업무 성과를 평가하려면 다음 사항을 함께 고려해야 한다.
		부서별 거래 건수, 판매수량, 제품 구성,
		반품률, 판매 목표 달성률, 영업부서의 인력, 담당 시장 규모

	3. 이번 분석은 결제 상태 제한이 없고 원가 자료가 없으므로
	수익성이나 실제 대금 회수 성과는 이 지표만으로 판단하기 어렵다.

===============================================================================
*/

/*
[제출 전 확인]
[ ] AVG와 SUM을 윈도우 함수로 사용했다.
[ ] PARTITION BY 기준은 영업부서 ID이다.
[ ] 개별 거래 행을 유지하고 결과 행 수를 검증했다.
[ ] 판매 비중의 분모는 부서 전체 판매금액이다.
[ ] 차이, 분류, 반올림 및 정렬 조건을 충족했다.
[ ] 실제 수치로 지표와 성과 평가의 한계를 설명했다.
[ ] 실행 결과 또는 화면 캡처와 SQL 파일을 GitHub에 제출했다.
*/
