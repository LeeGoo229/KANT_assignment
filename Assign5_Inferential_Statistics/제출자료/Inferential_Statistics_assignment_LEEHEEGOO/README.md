# Inferential Statistics & Experiment Design Assignment (`LEEHEEGOO`)

- **과제 일정**: `2026-12-23 ~ 2026-12-28`
- **제출 저장소**: *(Public GitHub 레포지토리 링크 기입)*

## 과제 개요

주택 분석 컨설팅(`ames_housing.csv`)과 모바일 게임 A/B 테스트(`cookie_cats.csv`) 데이터를 대상으로 **Part 0 ~ Part 4**의 업무 요청을 수행하고, 코드·실행 결과·통계적 해석·의사결정 근거를 정리한 제출 폴더입니다.

| Part | 파일 | 해결 업무 | 핵심 결과 요약 |
| :---: | :--- | :--- | :--- |
| **Part 0** | `1228_Stats_HousingGame_Part00_DataInspection_Assign.ipynb` | 분석 자료 인수 및 점검 | 주택 `1,460행 × 10열`, 게임 `90,189행 × 5열`, 결측 `0`·중복 `0` 확인 |
| **Part 1** | `1228_Stats_AmesHousing_Part01_TwoGroupTTest_Assign.ipynb` | 주방 품질 `Gd` vs `TA` 가격 비교 | `Welch t = 23.9812` (`p = 4.9330e-99`), `Gd − TA = +$72,153.51`, Cohen's `d = 1.3991` *(인과 해석 금지)* |
| **Part 2** | `1228_Stats_AmesHousing_Part02_AnovaTukey_Assign.ipynb` | `Ex` · `Gd` · `TA` 세 등급 비교 (`n=20`) | ANOVA `F = 54.8000` (`p = 5.3052e-14`), Tukey HSD 세 쌍 모두 유의 (`Ex > Gd > TA`) |
| **Part 3** | `1228_Stats_AmesHousing_Part03_SimpleRegression_Assign.ipynb` | `YearBuilt` → `SalePrice` 단순 회귀 | `R² = 0.2734`, 2000년 예측값 `$220,438.69`, 이분산·이상치로 단독 가격 안내 도구 **부적합** |
| **Part 4** | `1228_Stats_CookieCats_Part04_ABTest_Assign.ipynb` | `gate_30` vs `gate_40` A/B 테스트 | 7일 유지율 `-0.8201%p` (`χ² = 10.0132`, `p = 0.0016`), 조건부 SRM 경고 → **판단 보류 / 추가 실험** |

> 상세 수치와 심화 수행 근거는 [`의사결정_요약.md`](./의사결정_요약.md)에 정리되어 있습니다.

## 폴더 구조

```text
Inferential_Statistics_assignment_LEEHEEGOO/
├── 1228_Stats_HousingGame_Part00_DataInspection_Assign.ipynb
├── 1228_Stats_AmesHousing_Part01_TwoGroupTTest_Assign.ipynb
├── 1228_Stats_AmesHousing_Part02_AnovaTukey_Assign.ipynb
├── 1228_Stats_AmesHousing_Part03_SimpleRegression_Assign.ipynb
├── 1228_Stats_CookieCats_Part04_ABTest_Assign.ipynb
├── 의사결정_요약.md
├── README.md
├── data/                             # 실행용 데이터 및 통합 참고자료 (./data/...)
│   ├── ames_housing.csv
│   ├── cookie_cats.csv
│   └── Ref_추론통계_통합참고자료.xlsx
└── ref/                              # 원본 참고 및 템플릿 보관 (파일명 수정 X)
    ├── code/                         # 설명·주석 템플릿 노트북 사본 (Part 0~4)
    │   ├── Part0_데이터인수점검.ipynb
    │   ├── Part1_주방품질_두집단비교.ipynb
    │   ├── Part2_주방품질_다집단비교.ipynb
    │   ├── Part3_건축연도_회귀분석.ipynb
    │   └── Part4_게임_AB테스트.ipynb
    └── data/
        ├── ames_housing.csv
        ├── ames_housing 컬럼정의서.xlsx
        ├── cookie_cats.csv
        └── cookie_cats 컬럼정의서.xlsx
```

## 실행 순서

1. `1228_Stats_HousingGame_Part00_DataInspection_Assign.ipynb`
2. `1228_Stats_AmesHousing_Part01_TwoGroupTTest_Assign.ipynb`
3. `1228_Stats_AmesHousing_Part02_AnovaTukey_Assign.ipynb`
4. `1228_Stats_AmesHousing_Part03_SimpleRegression_Assign.ipynb`
5. `1228_Stats_CookieCats_Part04_ABTest_Assign.ipynb`

> 모든 노트북은 커널 재시작 후 위에서 아래로 실행 가능하도록 작성했으며, `./data/` 상대 경로를 사용합니다 (`jupyter.notebookFileRoot: "${fileDirname}"` 권장).

## 실행 환경 및 버전

- OS: Windows 11
- Python: `3.14.11`
- 주요 라이브러리: `pandas 3.1.2`, `numpy 2.5.5`, `scipy 1.18.1`, `statsmodels 0.15.0`, `matplotlib 3.11.2`, `seaborn 0.13.2`
- 시각화 한글 폰트: `Malgun Gothic` (`axes.unicode_minus = False`)

## 데이터 출처

- `ames_housing.csv`, `cookie_cats.csv` (교육과정 제공 자료)
- 두 데이터셋은 서로 다른 관측 단위(주택 판매 관측 vs 게임 사용자 관측)이므로 **결합하지 않습니다**.
