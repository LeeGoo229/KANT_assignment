# Inferential Statistics & Experiment Design Assignment (`LEEHEEGOO`)

- **과제 일정**: `2026-12-23 ~ 2026-12-28`
- **제출 저장소**: *(Public GitHub 레포지토리 링크 기입)*

## 폴더 구조

```text
Inferential_Statistics_assignment_LEEHEEGOO/
├── 1228_Stats_HousingGame_Part00_DataInspection_Assign.ipynb
├── 1228_Stats_AmesHousing_Part01_TwoGroupTTest_Assign.ipynb
├── 1228_Stats_AmesHousing_Part02_AnovaTukey_Assign.ipynb
├── 1228_Stats_AmesHousing_Part03_SimpleRegression_Assign.ipynb
├── 1228_Stats_CookieCats_Part04_ABTest_Assign.ipynb
├── 1228_Stats_AmesHousing_ExtraA_AdditionalQueries_Assign.ipynb    # 선택사항
├── 1228_Stats_CookieCats_ExtraB_ExperimentSchedule_Assign.ipynb    # 선택사항
├── 의사결정_요약.md
├── README.md
├── data/                             # 실행용 데이터 및 통합 참고자료 (./data/...)
│   ├── ames_housing.csv
│   ├── cookie_cats.csv
│   └── Ref_추론통계_통합참고자료.xlsx
└── ref/                              # 원본 참고 및 템플릿 보관 (파일명 수정 X)
    ├── code/                         # 설명·주석 템플릿 노트북 사본
    │   ├── Part0_데이터인수점검.ipynb
    │   ├── Part1_주방품질_두집단비교.ipynb
    │   ├── Part2_주방품질_다집단비교.ipynb
    │   ├── Part3_건축연도_회귀분석.ipynb
    │   ├── Part4_게임_AB테스트.ipynb
    │   ├── 추가연습_A_주택추가질의.ipynb
    │   └── 추가연습_B_후속실험일정.ipynb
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
6. *(선택)* `1228_Stats_AmesHousing_ExtraA_AdditionalQueries_Assign.ipynb`, `1228_Stats_CookieCats_ExtraB_ExperimentSchedule_Assign.ipynb`

> 모든 노트북은 커널 재시작 후 위에서 아래로 실행 가능하도록 작성하며, `./data/` 상대 경로를 사용합니다.

## 실행 환경 및 버전
- OS: Windows 11
- Python: `3.15.1`
- 주요 라이브러리: `pandas 3.1.1`, `numpy 2.5.5`, `scipy 1.18.1`, `statsmodels 0.15.0`, `matplotlib 3.11.2`, `seaborn 0.13.2`
- 시각화 한글 폰트: `Malgun Gothic` (`axes.unicode_minus = False`)
- 참고: 모든 노트북은 `./data/` 상대 경로를 사용합니다 (`jupyter.notebookFileRoot: "${fileDirname}"` 권장).

## 데이터 출처
- `ames_housing.csv`, `cookie_cats.csv` (교육과정 제공 자료)
