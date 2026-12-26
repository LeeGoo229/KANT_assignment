# KANT Data Science 2기 과제 저장소

KANT Data Science 2기 과정의 개인·통합 과제를 정리한 저장소입니다.  
최상위 폴더명은 Google Drive `3_Learning/KANT/[Assignment]` 구조와 동일하게 맞췄습니다.

## 폴더 구조

```text
KANT_assignment/
├── README.md
├── .gitignore
├── Assign1_Python_Basic/                           # Python 기초
│   ├── 과제 참고자료/
│   └── 제출자료/
├── Assign2_DataPreprocessing_Visualization/ # 데이터 전처리 · 시각화 (Hotel Bookings)
│   ├── 과제 참고자료/
│   └── 제출자료/
├── Assign3_ML_Basic_Statistics/              # 기초통계 & 머신러닝 (고객 구매 데이터)
│   ├── 과제 참고자료/
│   └── 제출 자료/
│       └── README.md
├── Assign4_SQL_Database_QueryOptimization/  # SQL & 데이터베이스 통합 과제 (제약회사 제품판매)
│   ├── 과제 참고자료/
│   └── 제출자료/
│       ├── README.md
│       └── SQL_Database_QueryOptimization_assignment_LEEHEEGOO/
└── Assign5_Inferential_Statistics/          # 추론 통계 & 실험 설계 (주택 가격 · 게임 A/B 테스트)
    ├── 과제 참고자료/
    ├── 제출자료/
    │   ├── README.md
    │   └── Inferential_Statistics_assignment_LEEHEEGOO/
    └── 심화자료/
        └── Inferential_Statistics_assignment_LEEHEEGOO_advanced/
```

---

## 과제 목록

| # | 폴더 | 주제 | 주요 제출물 | 안내 문서 |
| :---: | :--- | :--- | :--- | :---: |
| **1** | [`Assign1_Python_Basic`](./Assign1_Python_Basic) | Python 기초 | [1116_Python_Basics_Exercises_Assign.ipynb](./Assign1_Python_Basic/%EC%A0%9C%EC%B6%9C%EC%9E%90%EB%A3%8C/1116_Python_Basics_Exercises_Assign.ipynb) | [README](./Assign1_Python_Basic/%EC%A0%9C%EC%B6%9C%EC%9E%90%EB%A3%8C/README.md) |
| **2** | [`Assign2_DataPreprocessing_Visualization`](./Assign2_DataPreprocessing_Visualization) | 데이터 전처리 · 시각화 | [1125_Data_PreprocessingVisualization_HotelBooking_Assign.ipynb](./Assign2_DataPreprocessing_Visualization/%EC%A0%9C%EC%B6%9C%EC%9E%90%EB%A3%8C/1125_Data_PreprocessingVisualization_HotelBooking_Assign.ipynb) | [README](./Assign2_DataPreprocessing_Visualization/%EC%A0%9C%EC%B6%9C%EC%9E%90%EB%A3%8C/README.md) |
| **3** | [`Assign3_ML_Basic_Statistics`](./Assign3_ML_Basic_Statistics) | 기초통계 & 머신러닝 | `Statistics_assignment_LEEHEEGOO/` (Part 1~2) · `ML_assignment_LEEHEEGOO/` (Part 1~3) | [README](./Assign3_ML_Basic_Statistics/%EC%A0%9C%EC%B6%9C%20%EC%9E%90%EB%A3%8C/README.md) |
| **4** | [`Assign4_SQL_Database_QueryOptimization`](./Assign4_SQL_Database_QueryOptimization) | SQL & 데이터베이스 (PostgreSQL) | `SQL_Database_QueryOptimization_assignment_LEEHEEGOO/` (`Part00~06` `_Assign.sql`, 배치 파일, `data/`, `ref/`) | [README](./Assign4_SQL_Database_QueryOptimization/%EC%A0%9C%EC%B6%9C%EC%9E%90%EB%A3%8C/README.md) |
| **5** | [`Assign5_Inferential_Statistics`](./Assign5_Inferential_Statistics) | 추론 통계 · 실험 설계 | `Inferential_Statistics_assignment_LEEHEEGOO/` (`Part00~04` `_Assign.ipynb`, `의사결정_요약.md`, `data/`, `ref/`) · `심화자료/` (`ExtraA`/`ExtraB` 포함) | [README](./Assign5_Inferential_Statistics/%EC%A0%9C%EC%B6%9C%EC%9E%90%EB%A3%8C/README.md) |

---

## 환경 및 참고 사항

- **Python 과제 (Assign 1~3)**: Python 3.x, Pandas, NumPy, Matplotlib, Seaborn, SciPy, Scikit-learn
- **SQL 과제 (Assign 4)**: PostgreSQL, DBeaver
  - `Assign4_SQL_Database_QueryOptimization/제출자료/SQL_Database_QueryOptimization_assignment_LEEHEEGOO/copy_raw_data_to_public.bat`로 `raw_data.csv`를 `C:\Users\Public\raw_data.csv`로 복사한 뒤 `Part00 → Part06` 순서로 실행합니다.
- **`.gitignore`**: Windows/Google Drive 숨김 메타파일(`desktop.ini`)을 제외하도록 설정했습니다.
