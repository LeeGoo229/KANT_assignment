# [SQL & 데이터베이스] 통합 개인과제 (제약회사 제품판매 데이터)

## 제출 자료 구성 안내

```text
제출자료/
├── README.md
└── SQL_Database_QueryOptimization_assignment_LEEHEEGOO/
    ├── 1221_SQL_ProductSales_Part00_Schema_Assign.sql
    ├── 1221_SQL_ProductSales_Part01_TransactionFiltering_Assign.sql
    ├── 1221_SQL_ProductSales_Part02_SalesAggregation_Assign.sql
    ├── 1221_SQL_ProductSales_Part03_AboveAverageTransactions_Assign.sql
    ├── 1221_SQL_ProductSales_Part04_DatasetValidation_Assign.sql
    ├── 1221_SQL_ProductSales_Part05_WindowAnalysis_Assign.sql
    ├── 1221_SQL_ProductSales_Part06_TopProducts_Assign.sql
    ├── copy_raw_data_to_public.bat
    ├── data/
    │   ├── 1221_SQL_CleanedData.xlsx
    │   ├── Part2_data/
    │   │   ├── Fig1. Part2_TSA_P_1.png
    │   │   ├── Fig2. Part2_TSA_D_1.png
    │   │   ├── Fig3. Part2_TC_D_1.png
    │   │   ├── Fig4. Part2_TQ_D_1.png
    │   │   └── Fig5. Part2_AVG_D_1.png
    │   └── Raw_data/
    │       ├── raw_data.csv
    │       ├── product_groups.csv
    │       ├── products.csv
    │       ├── sales_departments.csv
    │       ├── customers.csv
    │       └── sales.csv
    └── ref/
        ├── SQL/         (Part0~6 제공 원본 SQL)
        ├── data/        (제약회사_제품판매_데이터.csv, Task.Table.Create.sql)
        └── docs/        (과제 PDF, 컬럼정의서.docx)
```

---

## 파트별 제출 파일

- **공통 준비**
  - [Part 0. 제약회사 제품판매 데이터 관계형 테이블 준비](./SQL_Database_QueryOptimization_assignment_LEEHEEGOO/1221_SQL_ProductSales_Part00_Schema_Assign.sql)
  - [raw_data.csv 복사 배치 파일 (`C:\Users\Public\raw_data.csv`)](./SQL_Database_QueryOptimization_assignment_LEEHEEGOO/copy_raw_data_to_public.bat)
- **기초 ~ 중급 조회 · 집계 · 서브쿼리**
  - [Part 1. 조건에 맞는 영업관리 대상 거래 조회](./SQL_Database_QueryOptimization_assignment_LEEHEEGOO/1221_SQL_ProductSales_Part01_TransactionFiltering_Assign.sql)
  - [Part 2. 제품별 및 영업 부서별 판매 실적 집계 및 비교](./SQL_Database_QueryOptimization_assignment_LEEHEEGOO/1221_SQL_ProductSales_Part02_SalesAggregation_Assign.sql)
  - [Part 3. JOIN과 서브쿼리를 활용한 평균 초과 우수 거래 분석](./SQL_Database_QueryOptimization_assignment_LEEHEEGOO/1221_SQL_ProductSales_Part03_AboveAverageTransactions_Assign.sql)
- **데이터셋 검증 · 윈도우 함수 심화**
  - [Part 4. 판매 실적 분석을 위한 데이터셋 구성 및 검증 (`part4.base_sales` View)](./SQL_Database_QueryOptimization_assignment_LEEHEEGOO/1221_SQL_ProductSales_Part04_DatasetValidation_Assign.sql)
  - [Part 5. 윈도우 함수를 활용한 영업부서 및 제품별 판매 실적 분석](./SQL_Database_QueryOptimization_assignment_LEEHEEGOO/1221_SQL_ProductSales_Part05_WindowAnalysis_Assign.sql)
  - [Part 6. 윈도우 함수를 활용한 영업부서별 판매 상위 제품 분석](./SQL_Database_QueryOptimization_assignment_LEEHEEGOO/1221_SQL_ProductSales_Part06_TopProducts_Assign.sql)
- **데이터 및 시각화 자료**
  - [1221_SQL_CleanedData.xlsx (Part 1~6 정리·차트 통합)](./SQL_Database_QueryOptimization_assignment_LEEHEEGOO/data/1221_SQL_CleanedData.xlsx)
  - Part 2 차트 (`Fig1 ~ Fig5`): `./SQL_Database_QueryOptimization_assignment_LEEHEEGOO/data/Part2_data/`
  - 원본 및 분리 CSV: `./SQL_Database_QueryOptimization_assignment_LEEHEEGOO/data/Raw_data/`

---

## 과제 개요 및 실행 순서

### 사용 환경
- **DBMS / 도구**: PostgreSQL, DBeaver
- **분석 기준**: 2025년 2분기 (`2025-04-01 <= sale_date < 2025-07-01`), 반품 제외(`sales_type <> '반품'`)

### 실행 순서
1. `copy_raw_data_to_public.bat`를 실행하여 `raw_data.csv`를 `C:\Users\Public\raw_data.csv`로 복사합니다.
2. `Part 0` SQL을 실행하여 원본 테이블 적재 및 5개 관계형 테이블(`product_groups`, `products`, `sales_departments`, `customers`, `sales`)을 생성합니다.
3. `Part 1` → `Part 2` → `Part 3` → `Part 4` 순서로 실행합니다.
4. **`Part 5`와 `Part 6`은 `Part 4`에서 생성한 `part4.base_sales` View에 의존**하므로 반드시 `Part 4` 완료 후 실행합니다.

---

## 핵심 검증 결과 요약 (2025 Q2, 반품 제외)

- **정상 판매 거래**: `140건` · **총판매금액**: `164,379,915원` · **평균 판매금액**: `1,174,142.25원`
- **반품 거래(제외)**: `3건` (`-1,161,700원`) · 포함 시 `143건` (`163,218,215원`)
- **Part 4 결합 검증**: 결합 전/후 `140건` 일치, 중복 `0건`, 주요 컬럼 `NULL` `0건`, 판매금액 합계 차이 `0원`

| 부서 | 거래 건수 | 판매 수량 | 총판매금액 (원) | 평균 판매금액 (원) |
| :--- | :---: | :---: | :---: | :---: |
| 호남영업팀 | 26 | 1,661 | 34,490,967 | 1,326,575.65 |
| 영남영업팀 | 25 | 1,611 | 32,079,491 | 1,283,179.64 |
| 온라인사업팀 | 25 | 1,695 | 27,143,482 | 1,085,739.28 |
| 수도권병원1팀 | 21 | 1,465 | 25,021,581 | 1,191,503.86 |
| 충청영업팀 | 15 | 1,143 | 23,409,752 | 1,560,650.13 |
| 수도권병원2팀 | 12 | 667 | 12,339,477 | 1,028,289.75 |
| 강원영업팀 | 16 | 595 | 9,895,165 | 618,447.81 |

---

## 참고 사항
- `Part 0`의 CSV Export(`COPY ... TO 'C:\Users\Public\export_data\*.csv'`) 실행 시에는 대상 폴더 생성 및 쓰기 권한이 필요합니다.
- `SQL_Database_QueryOptimization_assignment_LEEHEEGOO/ref/`의 원본 파일은 상위 `과제 참고자료/`와 동일한 참고용 사본입니다.
