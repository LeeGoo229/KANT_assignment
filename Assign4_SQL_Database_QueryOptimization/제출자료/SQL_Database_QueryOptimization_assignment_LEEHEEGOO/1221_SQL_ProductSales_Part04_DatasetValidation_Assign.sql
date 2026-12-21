/*
===============================================================================
SQL & 데이터베이스 통합 개인과제

Part 4. 판매 실적 분석을 위한 데이터셋 구성 및 검증
===============================================================================

[과제 개요 및 실무 시나리오]
판매 거래와 제품·제품군·거래처·영업부서 정보를 결합하고 분석용 View를 구성합니다.

[과제 목표]
복수 테이블 JOIN, View 생성 및 데이터 정합성 검증

[사용 환경]
- PostgreSQL, DBeaver

[데이터베이스 준비 안내]
Part 0 SQL을 실행하여 관계형 테이블을 준비하세요.
분석 기간: 2025-04-01 이상, 2025-07-01 미만
반품을 제외한 모든 판매 거래를 분석합니다. 결제 상태는 제한하지 않습니다.
할인 등이 반영된 sale_amount를 사용하며 기존 테이블을 수정하거나 삭제하지 않습니다.

[사용 데이터]
- 원본 파일: 제약회사_제품판매_데이터.csv
- 스키마: part4
- 테이블: 
  · sales
  · products
  · product_groups
  · customers
  · sales_departments

[주요 컬럼]
- sales:
  sale_id, sale_date, product_id, sales_dept_id,
  sales_type, quantity, sale_amount, customer_id, payment_status
- products:
  product_id, product_name, product_group_id
- product_groups:
  product_group_id, product_group_name
- customers:
  customer_id, customer_name, customer_type, customer_region
- sales_departments:
  sales_dept_id, sales_dept_name, sales_region

[제출 결과물]
- 문제별 SQL 코드, 실행 결과 또는 화면 캡처
- 검증 결과 및 판단 근거, 필수 설명(주석)
- 기존 Part 1~3과 동일한 GitHub 저장소에 제출

[실행 전 확인]
===============================================================================
*/

CREATE SCHEMA Part4;

CREATE TABLE part4.sales
	AS SELECT * 
	FROM public.sales;

CREATE TABLE part4.products
	AS SELECT * 
	FROM public.products;

CREATE TABLE part4.product_groups
	AS SELECT * 
	FROM public.product_groups;

CREATE TABLE part4.customers
	AS SELECT * 
	FROM public.customers;

CREATE TABLE part4.sales_departments
	AS SELECT * 
	FROM public.sales_departments;

SET search_path TO Part4;

SHOW search_path;


/* ============================================================================
문제 4-1. 판매 실적 분석을 위한 데이터셋 구성 및 검증
===============================================================================
[필수 요구사항]
1. sales를 기준으로 products, product_groups, customers, sales_departments를 결합하세요. 
PK와 FK를 확인하여 JOIN 조건을 작성하세요.
2. 공통 기간 및 반품 제외 조건을 적용하세요.
3. 다음 14개 컬럼을 출력하세요.
   sale_id, sale_date, product_id, product_name, product_group_name,
   sales_dept_id, sales_dept_name, customer_name, customer_type,
   customer_region, sales_type, quantity, sale_amount, payment_status
4. 조회 쿼리를 base_sales라는 View로 생성하세요.
5. View 조회 결과를 sale_date 오름차순, sale_id 오름차순으로 정렬하세요.
6. 아래 검증 항목을 SQL로 확인하세요.

[참고 SQL]
INNER JOIN, LEFT JOIN, WHERE, CREATE VIEW, COUNT(*), COUNT(DISTINCT ...), IS NULL, SUM()
===============================================================================
*/

-- 4-1. View 생성 SQL 작성
/*
== PRIMARY KEY ==
customers			: customer_id
product_groups		: product_group_id
products 			: product_id
    CONSTRAINT fk_products_group
        FOREIGN KEY (product_group_id)
        REFERENCES product_groups(product_group_id)
sales_departments	: sales_dept_id
sales				: sale_id
    CONSTRAINT fk_sales_product
        FOREIGN KEY (product_id)
        REFERENCES products(product_id),

    CONSTRAINT fk_sales_department
        FOREIGN KEY (sales_dept_id)
        REFERENCES sales_departments(sales_dept_id),

    CONSTRAINT fk_sales_customer
        FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)

== PK, FK 정리 ==
| FK |	->	| PK |
products->(product_group_id)->product_groups	N:1
sales	->(product_id)		->products			N:1
sales	->(customer_id)		->customers			N:1
sales	->(sales_dept_id)	->sales_departments	N:1
*/

CREATE OR REPLACE VIEW base_sales AS
SELECT
	s.sale_id,
	s.sale_date,
	s.product_id,
	p.product_name,
	pg.product_group_name,
	s.sales_dept_id,
	d.sales_dept_name,
	c.customer_name,
	c.customer_type,
	c.customer_region,
	s.sales_type,
	s.quantity,
	s.sale_amount,
	s.payment_status
FROM sales AS s
JOIN products AS p
	ON s.product_id = p.product_id
JOIN product_groups AS pg
	ON p.product_group_id = pg.product_group_id
JOIN customers AS c
	ON s.customer_id = c.customer_id
JOIN sales_departments AS d
	ON s.sales_dept_id = d.sales_dept_id
WHERE s.sale_date BETWEEN '2025-04-01' AND '2025-06-30'
	AND s.sales_type <> '반품';
	
-- View 조회 및 정렬 SQL 작성

SELECT *
FROM base_sales
ORDER BY sale_date ASC, sale_id ASC;

-- 검증 1. 결합 전 거래 건수 (동일 기간 및 반품 제외 조건)

SELECT COUNT (*) AS before_join_count
FROM sales AS s
WHERE s.sale_date BETWEEN '2025-04-01' AND '2025-06-30'
	AND s.sales_type <> '반품';

-- 검증 2. 결합 후 거래 건수

SELECT COUNT (*) AS after_join_count
FROM base_sales;

-- 검증 3. 전체 행 수와 고유 sale_id 개수 비교

SELECT
	COUNT (*) AS total_count,
	COUNT (DISTINCT sale_id) AS distinct_sale_count,
	COUNT (*) - COUNT (DISTINCT sale_id) AS duplicate_count
FROM base_sales;

-- 검증 4. 제품명, 제품군명, 거래처명, 영업부서명, 판매금액의 NULL 건수

SELECT
	COUNT (CASE WHEN product_name IS NULL THEN 1 END) AS null_product_name,
	COUNT (CASE WHEN product_group_name IS NULL THEN 1 END) AS null_product_group_name,
	COUNT (CASE WHEN customer_name IS NULL THEN 1 END) AS null_customer_name,
	COUNT (CASE WHEN sales_dept_name IS NULL THEN 1 END) AS null_sales_dept_name,
	COUNT (CASE WHEN sale_amount IS NULL THEN 1 END) AS null_sale_amount
FROM base_sales;

-- 검증 5. 동일 조건의 결합 전후 판매금액 합계 비교

WITH before_join AS (
	SELECT SUM (s.sale_amount) AS total_sales_amount
	FROM sales AS s
	WHERE s.sale_date BETWEEN '2025-04-01' AND '2025-06-30'
	AND s.sales_type <> '반품'
),
after_join AS (
	SELECT SUM(sale_amount) AS total_sales_amount
	FROM base_sales
)
SELECT 
	b.total_sales_amount AS before_join_amount,
	a.total_sales_amount AS after_join_amount,
	a.total_sales_amount - b.total_sales_amount AS amount_difference
FROM before_join AS b
JOIN after_join AS a
	ON b.total_sales_amount = a.total_sales_amount;

/* ============================================================================
[필수 설명 및 결과 해석]
1. 각 JOIN 키를 선택한 이유를 PK/FK 관계 중심으로 설명하세요.
답변: 
	1. 관계형 테이블에서 sales의 product_id, customer_id, sales_dept_id는
	각각 다음을 참조하는 FK이다.
		products			: product_id(PK)
		customers			: customer_id(PK)
		sales_departments	: sales_dept_id(PK) 

	2. 제품군은 products의 product_group_id(FK)가
	product_groups을 참조하므로 products를 통해 연결한다.
		product_groups		: product_group_id(PK)

	3. 원본의 각 참조 대상 PK는 고유하다. 
	
2. INNER JOIN 또는 LEFT JOIN 선택 이유와 분석 목적에 대한 적합성을 설명하세요.
답변: 
	1. 현재 SQL은 JOIN을 사용하였으며, JOIN은 INNER JOIN과 동일하다.
	INNER JOIN은 지정한 JOIN 키의 값이 일치하는 거래와 참조 정보만 결합한다.

	2. 이번 분석은 개별 판매 거래의 제품명, 제품군명, 거래처명 및
	영업부서명을 함께 활용하는 것을 목적으로 한다.
	Part 0에서 설정한 PK/FK의 N:1 관계를 기준으로 각 거래와 참조 정보를 연결한다.

	3. LEFT JOIN은 sales의 모든 거래를 유지하며, 연결할 참조 정보가
	없는 경우 해당 컬럼에 NULL이 표시된다.
	INNER JOIN은 연결 정보가 없는 거래가 누락될 수 있으므로 결합 전후
	거래 건수와 고유 sale_id 개수를 함께 검증해야 한다.

	4. 결합 전후 거래 건수가 모두 140건이고, 중복 거래가 0건이며 5개 검증 컬럼의 NULL도 0건이다.
	따라서, 이번 데이터에서는 INNER JOIN으로 필요한 정보를 결합해도
	거래가 누락되지 않아 분석 목적에 적합하다.

3. 반품 제외 이유와 반품 포함 시 판매금액의 의미를 설명하세요.
답변: 
	1. 이번 분석은 2025년 2분기 반품을 제외한 정상 판매 거래의
	판매 규모와 실적을 비교하는 것이 목적이다.
	sales_type <> '반품' 조건으로 음수 판매금액이 기록된 반품 거래를 제외하였다.

	2. 반품 거래를 포함하면 정상 거래의 판매금액에서 반품 금액이
	차감된 순판매금액을 분석하게 된다.
	2025년 2분기 거래 건수와 판매금액은 다음과 같다.
		반품 제외 거래(140건)	: 164,379,915원
		반품 거래(3건)		:  -1,161,700원
		반품 포함 거래(143건)	: 163,218,215원

	3. sale_amount에는 할인 등이 이미 반영되어 있으므로 그대로 집계하였다. 
	결제 상태에 따른 필터는 적용하지 않아 정상 거래 전체의
	판매 실적을 분석하며, 실제 회수된 결제금액과는 구분된다.

4. 실제 검증 수치를 근거로 거래 누락 및 중복 여부를 판단하세요.
답변: 
	1. 검증 1~2: 결합 전후 거래 건수 비교
	결합 전후 거래를 직접 비교하여 차이가 발생하지 않았다.
		before_join_count	: 140건
		after_join_count	: 140건
		거래 건수 차이		:   0건

	2. 검증 3: 중복 거래 여부
	전체 행 수와 고유 sale_id 개수가 같아 중복 거래가 발생하지 않았다.
		total_count			: 140건
		distinct_sale_count	: 140건
		duplicate_count		:   0건

	3. 검증 4: 주요 분석 컬럼의 NULL 건수
		null_product_name		: 0건
		null_product_group_name	: 0건
		null_customer_name		: 0건
		null_sales_dept_name	: 0건
		null_sale_amount		: 0건

	4. 검증 5: 결합 전후 판매금액 합계 비교
		before_join_amount	: 164,379,915원
		after_join_amount	: 164,379,915원
		amount_difference	:           0원

	5. 종합 판단
	결합 전후 거래 건수와 판매금액 합계가 일치하고,
	중복 거래와 검증 대상 컬럼의 NULL이 모두 0건이다.
	따라서, 테이블 결합 과정에서 거래 누락 및 중복이 발생하지 않았으며,
	하나의 행이 하나의 판매 거래를 나타내는 분석용 데이터셋이 구성되었다.

===============================================================================
*/

/*
[제출 전 확인]
[ ] 5개 테이블을 정확한 키로 결합했다.
[ ] 제품과 제품군의 연결 관계를 확인했다.
[ ] 기간 및 반품 제외 조건과 14개 컬럼을 충족했다.
[ ] base_sales를 생성하고 지정된 순서로 조회했다.
[ ] 거래 단위, 중복, NULL, 판매금액 합계를 검증했다.
[ ] 실제 수치와 JOIN 및 필터링 선택 근거를 설명했다.
[ ] 실행 결과 또는 화면 캡처와 SQL 파일을 GitHub에 제출했다.
*/
