# 과제: Telco Customer Churn – 로지스틱 · SVM · 의사결정나무 비교

강의자료 [머신러닝2_지도학습(Decision Tree).pdf](<../강의자료/머신러닝2_지도학습(Decision Tree).pdf>) 마지막 장 과제

- **문제 1.** 새로운 데이터(R 내장 X)로 로지스틱 회귀(변수 처리 X), SVM, Decision Tree의 Confusion Matrix, Accuracy, AUC 도출
- **문제 2.** 로지스틱 회귀로 95% 신뢰수준에서 유의한 변수 선정 → Cook's D > 0.5 데이터 제거 → Decision Tree의 Confusion Matrix, Accuracy, AUC 도출

## 코드
- [telco_analysis.R](telco_analysis.R): 단계별 주석이 달린 공부용
- [telco_analysis_exam.R](telco_analysis_exam.R): 제출용 (주석 없음)
- 필요 패키지: `caret`, `skimr`, `pROC`, `e1071`, `rpart`, `rpart.plot`, `car`

## 데이터
- Kaggle **blastchar/telco-customer-churn** → `WA_Fn-UseC_-Telco-Customer-Churn.csv` (로그인 후 다운로드, R 파일과 같은 폴더에 두기)
- 7,043행 × 21열, 종속변수 `Churn` (Yes = 이탈 / No = 유지, 약 27% : 73%)
- 강의의 "홈쇼핑 충성고객 vs 이탈고객" 예시와 같은 주제, `gender`·`Partner`처럼 범주형 변수가 많아 트리 해석에 좋음

## 전처리 (실행에 꼭 필요한 것만)
| 처리 | 이유 |
|---|---|
| `customerID` 제거 | 고객 번호라 예측에 의미 없음 |
| `TotalCharges` 숫자 변환 + `na.omit` | 공백 11개 때문에 문자로 읽힘 → 7,032행 |
| `SeniorCitizen` → factor | 0/1이지만 범주(고령자 여부) |
| `set.seed(123)` 후 8:2 분할 | 세 모델을 같은 데이터로 공정하게 비교 |

## 주의할 점
- 수식은 `Churn ~ .` (열 이름만). `train_data$Churn ~ .`처럼 쓰면 Churn 자체가 독립변수로 들어감
- 확률은 모두 **"Yes"(이탈) 열**로 뽑음. 트리의 `[, 1]`은 "No" 확률이라 주의
- `confusionMatrix(..., positive = "Yes")` → Sensitivity = 실제 이탈 고객을 잡은 비율
- 문제 1 로지스틱에서 **NA 계수**가 나오는 건 정상: `"No internet service"` 더미들이 `InternetService = No`와 완전히 겹침(완전 공선성). 예측 시 `rank-deficient` 경고도 무시 가능
- 문제 2에서는 `"No internet service"`, `"No phone service"`를 `"No"`로 합쳐서 공선성을 없앰 → `vif()` 실행 가능
- 범주형 변수는 더미마다 p값이 나옴 → 하나라도 p < 0.05면 그 변수 전체 선택
- 로지스틱은 Cook's D > 0.5인 점이 **0개**일 수도 있음 → 그대로 "제거 0건"으로 보고
- SVM은 `probability = TRUE` + 5,600행이라 몇십 초~몇 분 걸림

## 결과 정리 양식
| 모델 | Accuracy | AUC |
|---|---|---|
| 로지스틱 | | |
| SVM | | |
| Decision Tree | | |
| Decision Tree (유의변수 + Cook's D 제거) | | |

코드 마지막의 `result_q1`, `result_q2` 출력값을 그대로 옮기면 됨
