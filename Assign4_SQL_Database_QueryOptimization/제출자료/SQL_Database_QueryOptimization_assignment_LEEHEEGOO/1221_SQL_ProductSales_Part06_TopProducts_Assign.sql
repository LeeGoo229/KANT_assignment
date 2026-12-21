/*
===============================================================================
SQL & 데이터베이스 통합 개인과제

Part 6. 윈도우 함수를 활용한 영업부서별 판매 상위 제품 분석
===============================================================================

[과제 개요 및 실무 시나리오]
부서별 제품 판매 실적과 순위, 판매 비중을 분석하여 주요 관리 제품을 파악합니다.

[과제 목표]
GROUP BY, DENSE_RANK, 윈도우 SUM 및 CTE 또는 서브쿼리 활용

[사용 환경]
- PostgreSQL, DBeaver

[데이터베이스 준비 안내]
Part 0 SQL을 실행하여 관계형 테이블을 준비하세요.
분석 기간: 2025-04-01 이상, 2025-07-01 미만
반품을 제외한 모든 판매 거래를 분석합니다. 결제 상태는 제한하지 않습니다.
할인 등이 반영된 sale_amount를 사용하며 기존 테이블을 수정하거나 삭제하지 않습니다.

[사용 데이터]
- 원본 파일: 제약회사_제품판매_데이터.csv
- 스키마: Part6
- 테이블: sales, products, product_groups, customers, sales_departments
- 분석 데이터: part4.base_sales (Part 4에서 생성한 View)

[주요 컬럼]
- base_sales:
  sales_dept_id, sales_dept_name, product_id, product_name, sale_amount

- 분석 생성 컬럼:
  · product_sales: 영업부서별·제품별 판매금액 합계
  · dept_total_sales: 해당 영업부서의 전체 판매금액 (판매 비중 계산용)
  · product_rank: 영업부서별 제품 판매금액 순위
  · product_sales_ratio: 부서 전체 판매금액 대비 제품 판매 비중(%)

[제출 결과물]
- 문제별 SQL 코드, 실행 결과 또는 화면 캡처
- 검증 결과 및 판단 근거, 필수 설명(주석)
- 기존 Part 1~3과 동일한 GitHub 저장소에 제출

[실행 전 확인]
Part 4를 먼저 완료하고 base_sales View가 존재하는지 확인하세요.
Part6 스키마를 작업 환경으로 설정하고 part4.base_sales를 직접 참조한다.
Part 4에서 분석 기간 및 반품 제외 조건을 적용한 데이터를 사용한다.
===============================================================================
*/

CREATE SCHEMA IF NOT EXISTS Part6;

SET search_path TO Part6;

SHOW search_path;

-- Part 4의 View 존재 여부 및 거래 건수를 확인
SELECT to_regclass('part4.base_sales') AS base_sales_view;

SELECT COUNT(*) AS base_sales_count
FROM part4.base_sales;

/* ============================================================================
문제 6-1. 윈도우 함수를 활용한 영업부서별 판매 상위 제품 분석
===============================================================================
[필수 요구사항]
1. base_sales View를 사용하세요.
2. GROUP BY로 영업부서별·제품별 판매금액 합계(product_sales)를 계산하세요.
3. DENSE_RANK()로 부서별 독립 순위(product_rank)를 계산하세요.
   판매금액 내림차순으로 순위를 부여하고 동점은 동일 순위로 처리하세요.
4. SUM() 윈도우 함수로 제품별 판매 비중을 계산하세요.
   product_sales_ratio = (부서별 제품 판매금액 / 부서 전체 판매금액) * 100
5. CTE 또는 서브쿼리로 순위 3위 이내 제품만 조회하세요. 공동 순위는 모두 포함하세요.
6. 다음 7개 컬럼을 출력하세요.
   sales_dept_id, sales_dept_name, product_id, product_name,
   product_sales, product_rank, product_sales_ratio
7. 판매 비중은 소수점 둘째 자리까지 표시하세요.
8. sales_dept_id, product_rank, product_id 순으로 모두 오름차순 정렬하세요.

[참고 SQL]
GROUP BY, SUM(), DENSE_RANK() OVER (...), PARTITION BY, WITH ... AS (...)
===============================================================================
*/

-- 6-1. 영업부서별 판매 상위 제품 분석 SQL 작성

WITH product_sales_by_dept AS (
	SELECT
		b.sales_dept_id,
		b.sales_dept_name,
		b.product_id,
		b.product_name,
		SUM (b.sale_amount) AS product_sales
	FROM part4.base_sales AS b
	GROUP BY b.sales_dept_id, b.sales_dept_name, b.product_id, b.product_name
),
ranked_products AS (
	SELECT
		sales_dept_id,
		sales_dept_name,
		product_id,
		product_name,
		product_sales,
		DENSE_RANK() OVER (
			PARTITION BY sales_dept_id
			ORDER BY product_sales DESC
		) AS product_rank,
		SUM (product_sales) OVER (
			PARTITION BY sales_dept_id
		) AS dept_total_sales
	FROM product_sales_by_dept
)
SELECT
	sales_dept_id,
	sales_dept_name,
	product_id,
	product_name,
	product_sales,
	product_rank,
	ROUND (100.0 * product_sales / NULLIF(dept_total_sales, 0), 2) AS product_sales_ratio
FROM ranked_products
WHERE product_rank <= 3
ORDER BY sales_dept_id ASC, product_rank ASC, product_id ASC;

-- 해석에 필요한 추가 확인 SQL 작성 (필요한 경우)

/*
1. [부서별 1위 제품 및 판매 비중 비교]
필수 설명에 필요한 각 부서의 1위 제품과 판매 비중을 비교 필요.

2. [두 개 이상의 부서에서 3위 이내에 포함된 제품]
3위 이내에 여러 부서에서 반복 등장한 제품을 확인 필요.

*/

-- 1. [부서별 1위 제품 및 판매 비중 비교]
WITH product_sales_by_dept AS (
	SELECT
		sales_dept_id,
		sales_dept_name,
		product_id,
		product_name,
		SUM(sale_amount) AS product_sales
	FROM part4.base_sales
	GROUP BY sales_dept_id, sales_dept_name, product_id, product_name
),
ranked_products AS (
	SELECT
		*,
		DENSE_RANK() OVER (
			PARTITION BY sales_dept_id ORDER BY product_sales DESC
		) AS product_rank,
		SUM (product_sales) OVER (
			PARTITION BY sales_dept_id
		) AS dept_total_sales
	FROM product_sales_by_dept
)
SELECT
	sales_dept_id,
	sales_dept_name,
	product_id,
	product_name,
	product_sales,
	dept_total_sales,
	ROUND (100.0 * product_sales / NULLIF(dept_total_sales, 0), 2) AS product_sales_ratio
FROM ranked_products
WHERE product_rank = 1
ORDER BY 100.0 * product_sales / NULLIF(dept_total_sales, 0) DESC,
		sales_dept_id ASC, product_id ASC;

-- 2. [두 개 이상의 부서에서 3위 이내에 포함된 제품]
WITH product_sales_by_dept AS (
    SELECT
        sales_dept_id,
        sales_dept_name,
        product_id,
        product_name,
        SUM(sale_amount) AS product_sales
    FROM part4.base_sales
    GROUP BY sales_dept_id, sales_dept_name, product_id, product_name
),
ranked_products AS (
    SELECT
        *,
        DENSE_RANK() OVER (
            PARTITION BY sales_dept_id ORDER BY product_sales DESC
        ) AS product_rank
    FROM product_sales_by_dept
),
repeated_products AS (
    SELECT
        product_id,
        COUNT(DISTINCT sales_dept_id) AS top_dept_count
    FROM ranked_products
    WHERE product_rank <= 3
    GROUP BY product_id
    HAVING COUNT(DISTINCT sales_dept_id) >= 2
)
SELECT
    r.product_id,
    r.product_name,
    p.top_dept_count,
    r.sales_dept_id,
    r.sales_dept_name,
    r.product_rank,
    r.product_sales
FROM ranked_products AS r
JOIN repeated_products AS p
    ON r.product_id = p.product_id
WHERE r.product_rank <= 3
ORDER BY p.top_dept_count DESC, r.product_id ASC,
         r.product_rank ASC, r.sales_dept_id ASC;

/* 출력 결과
	1. [부서별 1위 제품 및 판매 비중 비교]
	제품 판매 비중 최상위	: 온라인사업팀
	제품 명				: 리피다운정 20mg 
	제품 판매 금액		: 7,622,472원
	부서 총 판매 금액		: 27,143,482원
	제품 판매 비중		: 28.08%

	2. [두 개 이상의 부서에서 3위 이내에 포함된 제품]
	리피다운정 20mg	(4개 부서)
	인펙트주			(3개 부서)
	브레스온흡입액	(2개 부서)	
*/

/* ============================================================================
[필수 설명 및 결과 해석]
1. 각 영업부서에서 판매금액이 가장 높은 제품을 제시하세요.
답변: 
	1. 영업부서별 판매 순위 1위 제품 및 총판매금액은 다음과 같다.

		영업부서             제품명                 판매금액(원)     비중(%)
		수도권병원1팀        인펙트주                3,455,625        13.81
		수도권병원2팀        프로바이오캡슐          2,995,655        24.28
		영남영업팀           글루코밸런스정          6,620,504        20.64
		호남영업팀           인펙트주                4,092,915        11.87
		충청영업팀           인펙트주                4,074,000        17.40
		강원영업팀           리피다운정 20mg         1,887,600        19.08
		온라인사업팀         리피다운정 20mg         7,622,472        28.08

	2. 부서별 순위는 같은 부서 안에서 제품별 판매금액을 비교한 결과이며,
	각 부서의 1위 제품을 주요 관리 제품으로 파악할 수 있다.

2. 여러 부서에서 높은 순위를 나타내는 동일 제품과 판매 특성을 설명하세요.
답변: 
	1. 리피다운정 20mg(P004)은 총 4개 부서에서 3위 이내에 해당한다.
		영남영업팀: 2위, 4,221,074원
		호남영업팀: 3위, 3,414,554원
		강원영업팀: 1위, 1,887,600원
		온라인사업팀: 1위, 7,622,472원
	여러 부서에서 높은 판매금액을 보이며, 온라인사업팀과 강원영업팀에서는
	해당 부서의 1위 제품이다.

	2. 인펙트주(P020)는 수도권병원1팀, 호남영업팀, 충청영업팀에서
	모두 1위이며 판매금액은 각각 3,455,625원, 4,092,915원,
	4,074,000원이다. 세 부서 모두에서 1건의 거래로 해당 금액을 기록하여
	개별 대형 거래의 영향이 큰 제품임을 확인할 수 있다.

	3. 브레스온흡입액(P011)은 수도권병원2팀과 강원영업팀에서
	모두 2위를 기록하였다. 여러 부서에서 높은 순위를 나타내지만,
	지속적인 수요 여부는 다른 기간의 거래 추이까지 확인해야 한다.

3. 1위 제품 판매 비중이 가장 높은 부서를 확인하고 판매 집중도 관점에서 설명하세요.
답변: 
	1. 1위 제품의 판매 비중이 가장 높은 부서는 온라인사업팀(D07)이다.
		제품: 리피다운정 20mg(P004)
		제품 판매금액: 7,622,472원
		부서 전체 판매금액: 27,143,482원
		제품 판매 비중: 28.08%

	2. 온라인사업팀 전체 판매금액에서 해당 제품 한 종류가 약 28.08%를
	차지한다. 다른 부서의 1위 제품과 비교해 단일 제품에 대한 판매금액
	집중도가 가장 높으며, 해당 제품의 판매 실적 변동이 부서 전체
	판매 실적에 상대적으로 큰 영향을 줄 수 있다.

4. 판매금액이 높은 제품을 수익성이 높다고 판단할 수 있는지와 필요한 추가 데이터를 설명하세요.
답변: 
	1. 판매금액만으로 제품의 수익성이 높다고 판단하기 어렵다.
	판매금액이 높더라도 제조원가, 매입원가, 유통비용 및 판촉비 등의
	비용이 높으면 실제 수익성이 낮을 수 있다.

	2. 수익성 평가를 위해 제품별 원가, 판매수량, 할인 및 반품 내역,
	유통·물류비, 판촉비 등 비용 정보를 추가로 확보해야 한다.

	3. 반품과 비용까지 반영한 순판매금액 및 매출총이익, 매출총이익률
	등을 계산하여 판매 규모와 수익성을 함께 비교하는 것이 적절하다.

===============================================================================
*/

/*
[제출 전 확인]
[ ] 부서 및 제품 기준으로 집계했다.
[ ] 부서별 순위를 윈도우 함수로 계산하고 동점은 동일 순위로 처리했다.
[ ] 윈도우 함수 계산 후 3위 이내 제품을 추출했다.
[ ] 판매 비중의 분모는 상위 제품만이 아닌 부서 전체 판매금액이다.
[ ] 출력 컬럼, 반올림 및 정렬 조건을 충족했다.
[ ] 실제 지표를 근거로 해석하고 활용 조건과 한계를 설명했다.
[ ] 실행 결과 또는 화면 캡처와 SQL 파일을 GitHub에 제출했다.
*/
