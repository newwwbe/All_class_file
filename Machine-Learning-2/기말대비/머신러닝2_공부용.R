# ==============================================================
# 머신러닝2 기말 정리 - 공부용 (주석 포함)
# 시험장에는 이 파일을 가져가지 않는다. 주석이 하나라도 있으면 0점.
# 시험에는 "머신러닝2_시험용.R" (주석 0개)을 가져간다.
# 두 파일은 코드가 한 줄도 다르지 않고, 주석만 다르다.
#
# 데이터 경로: 코드에 setwd()나 C:/Users/... 같은 경로를 쓰지 않는다
# (학번, PC 이름이 드러남 = 특정할 수 있는 것).
# RStudio 메뉴 Session > Set Working Directory > Choose Directory 로
# 데이터가 있는 폴더를 고르면 read.csv("파일이름.csv") 만으로 읽힌다.
#
# 섹션마다 데이터를 새로 읽으니, 필요한 섹션만 따로 실행해도 된다.
# 1 다중회귀(Auto)  2 로지스틱(UniversalBank)  3 SVM+하이퍼파라미터(Student Depression)
# 4 의사결정나무(2class)  5 응용: 세 모델 비교(Telco)  6 응용: 회귀로 변수 선택 -> 남은 데이터로 트리
# ==============================================================


# ---------- 0. 패키지 ----------
# MASS는 library()로 붙이지 않는다. 붙이면 dplyr의 select()를 덮어써서 에러가 난다.
# 그래서 MASS::stepAIC 처럼 앞에 이름을 붙여 쓴다.
library(skimr)
library(dplyr)
library(car)
library(lmtest)
library(rstatix)
library(caret)
library(pROC)
library(e1071)
library(rpart)
library(rpart.plot)


# ==============================================================
# 1. 다중회귀분석 (Auto: mpg 예측) - 종속변수가 연속형 = 회귀
# ==============================================================

# stringsAsFactors = TRUE: 글자 열을 처음부터 요소형(factor)으로 읽는다
df <- read.csv("Auto.csv", stringsAsFactors = TRUE)
skim(df)

# origin, name은 쓰지 않는 열이라 뺀다
df <- dplyr::select(df, -c(origin, name))
# horsepower에 "?"가 섞여 글자로 읽힘 -> 숫자로 바꾸면 "?"는 NA가 된다 -> NA 행 삭제
df$horsepower <- as.numeric(as.character(df$horsepower))
df <- na.omit(df)

# 상수만 있는 모델(~1)과 전체 변수 모델을 anova로 비교
# p < 0.05 이면 "변수를 넣은 모델이 의미 있다" = 모델이 유의하다
result0 <- lm(mpg ~ 1, data = df)
result  <- lm(mpg ~ ., data = df)
anova(result0, result)
# summary에서 볼 것: 회귀계수(Estimate), 각 변수 p값, R-squared(설명력)
summary(result)
# VIF 10 이상 = 다중공선성(변수끼리 겹침) -> 빼야 할 후보
vif(result)

# 변수 선택: 후진(전부 넣고 하나씩 뺌), 전진(하나도 없이 시작해 하나씩 넣음). AIC가 낮을수록 좋은 모델
fit_bk <- MASS::stepAIC(result, direction = "backward", trace = FALSE)
fit_fw <- MASS::stepAIC(result0, direction = "forward", scope = formula(result), trace = FALSE)
summary(fit_bk)
summary(fit_fw)

# VIF가 높은 cylinders, displacement, horsepower와 유의하지 않은 acceleration을 빼고 weight, year만 남김
df2 <- dplyr::select(df, -c(cylinders, displacement, horsepower, acceleration))
final <- lm(mpg ~ ., data = df2)
summary(final)
coef(final)

# 다중회귀 5가지 검증 (시험에서는 위배돼도 결과만 적으면 된다고 하심)
# 1) 선형성: Residuals vs Fitted 그림에서 빨간 선이 0 근처로 평평한지
par(mfrow = c(2, 2))
plot(final)
par(mfrow = c(1, 1))
# 2) 등분산성: Breusch-Pagan, p > 0.05 이면 등분산 만족
bptest(final)
# 3) 독립성: Durbin-Watson, 2에 가까우면(p > 0.05) 잔차끼리 독립
durbinWatsonTest(final)
# 4) 정규성: Shapiro-Wilk, p > 0.05 이면 잔차가 정규분포
shapiro_test(resid(final))
# 5) 다중공선성: VIF 10 미만이면 OK
vif(final)

# 이상치(영향점): influencePlot 표의 CookD 열을 본다
# Cook's D 기준은 문제에서 주는 값으로 바꾼다 (수업: 0.5 이상 주의, 1 이상 영향점)
influencePlot(final, id = list(n = 3))
cd <- cooks.distance(final)
max(cd)
which(cd > 0.5)
# Cook's D가 기준 이하인 행만 남기고 다시 회귀
df3 <- df2[cd <= 0.5, ]
nrow(df2)
nrow(df3)
final2 <- lm(mpg ~ ., data = df3)
summary(final2)

# RMSE: 예측이 실제값에서 평균적으로 얼마나 벗어나는지 (작을수록 좋음)
# 학습 70% / 테스트 30%로 나눠 처음 보는 데이터로 평가
set.seed(123)
idx <- sample(1:nrow(df2), size = 0.7 * nrow(df2))
train <- df2[idx, ]
test  <- df2[-idx, ]
model_tr <- lm(mpg ~ ., data = train)
pred <- predict(model_tr, newdata = test)
sqrt(mean((test$mpg - pred)^2))


# ==============================================================
# 2. 로지스틱 회귀 (UniversalBank: 대출 여부 예측) - 종속변수가 범주형 = 분류
# 선형식 값을 시그모이드에 넣어 0~1 확률로 만들고, 임계값(threshold)보다 크면 yes
# ==============================================================

df <- read.csv("UniversalBank.csv", stringsAsFactors = TRUE)
skim(df)
# 종속변수 0/1 숫자 -> "no"/"yes" 요소형. 이걸 안 하면 glm이 분류로 동작하지 않는다
df$Personal.Loan <- factor(ifelse(df$Personal.Loan == 1, "yes", "no"), levels = c("no", "yes"))

# 학습 80% / 테스트 20%. createDataPartition은 yes/no 비율을 양쪽에 똑같이 맞춰 나눈다
set.seed(123)
trainIndex <- createDataPartition(df$Personal.Loan, p = 0.8, list = FALSE)
train_data <- df[trainIndex, ]
test_data  <- df[-trainIndex, ]

# 상수 모델 vs 전체 모델. 로지스틱은 test = "Chisq" 로 비교
result1 <- glm(Personal.Loan ~ 1, data = train_data, family = "binomial")
result2 <- glm(Personal.Loan ~ ., data = train_data, family = "binomial")
anova(result1, result2, test = "Chisq")
summary(result2)
# Age와 Experience의 VIF가 95 근처 = 거의 같은 변수 -> Experience를 뺀다
vif(result2)
durbinWatsonTest(result2)

# ID, ZIP.Code: 번호일 뿐 의미 없음 / Experience: 다중공선성 / CD.Account: 새 데이터에 없는 열
train_model <- dplyr::select(train_data, -ID, -ZIP.Code, -Experience, -CD.Account)
result <- glm(Personal.Loan ~ ., data = train_model, family = "binomial")
summary(result)
vif(result)
influencePlot(result)

# 임계값 조정 문제가 나오면 threshold 숫자만 바꾼다 (예: 0.3)
threshold <- 0.5
# type = "response": 확률(0~1)로 받는다. 빼면 시그모이드 전 값이 나와서 틀린다
test_prob  <- predict(result, newdata = test_data, type = "response")
test_class <- factor(ifelse(test_prob > threshold, "yes", "no"), levels = c("no", "yes"))

# 혼동행렬. positive = "yes" 를 꼭 넣는다 (안 넣으면 첫 번째 범주 "no"가 양성으로 계산됨)
# Accuracy  = (TP+TN)/전체      : 전체 중 맞힌 비율
# Precision = TP/(TP+FP)        : yes라고 예측한 것 중 진짜 yes (정밀도)
# Recall    = TP/(TP+FN)        : 진짜 yes 중 yes라고 맞힌 비율 (재현율 = Sensitivity)
# Kappa: 우연히 맞힌 것을 뺀 일치도, 1에 가까울수록 좋음
# McNemar p > 0.05 이면 두 종류 오류(FP, FN)가 비슷하게 나옴
cm <- confusionMatrix(test_class, test_data$Personal.Loan, positive = "yes")
cm
cm$byClass[c("Precision", "Recall", "F1")]

# ROC 곡선과 AUC: 임계값을 0~1로 다 바꿔봤을 때 성능. AUC가 1에 가까울수록 좋은 모델, 0.5면 동전 던지기
roc_curve <- roc(test_data$Personal.Loan, test_prob)
plot(roc_curve)
auc(roc_curve)

# 새 데이터 예측 (정답 열이 없는 데이터)
df_new    <- read.csv("UniversalBank_test.csv", stringsAsFactors = TRUE)
new_prob  <- predict(result, newdata = df_new, type = "response")
new_class <- ifelse(new_prob > threshold, "yes", "no")
head(data.frame(df_new, prob = round(new_prob, 3), Loan_pred = new_class))


# ==============================================================
# 3. SVM + 하이퍼파라미터 (Student Depression: 우울 여부 예측)
# 마진(두 집단 사이 빈 길)의 폭이 최대가 되는 경계선을 찾는다
# 파라미터: 모델이 학습하며 스스로 찾는 값 (w, b, 회귀계수)
# 하이퍼파라미터: 학습 전에 사람이 정해 주는 값 (kernel, cost, gamma, cp, maxdepth)
# ==============================================================

df <- read.csv("Student_Depression_Dataset.csv", stringsAsFactors = TRUE)
skim(df)
df$Depression <- factor(df$Depression, levels = c("No", "Yes"))

set.seed(123)
trainIndex <- createDataPartition(df$Depression, p = 0.8, list = FALSE)
train_data <- df[trainIndex, ]
test_data  <- df[-trainIndex, ]

# "하이퍼파라미터를 ~로 하여 하시오" 문제는 이 세 줄의 값만 바꾼다
# kernel: "linear"(직선) "polynomial"(다항) "radial"(RBF, 곡선) "sigmoid"
# cost(C): 클수록 오분류를 강하게 벌함 -> 마진 좁아짐, 과적합 위험 / 작을수록 마진 넓고 오분류 허용
# gamma: 클수록 점 하나의 영향 범위가 좁아짐 -> 경계가 구불구불, 과적합 위험
kernel_type <- "polynomial"
cost_value  <- 1
gamma_value <- 0.1
threshold   <- 0.5

# type = "C-classification": 소프트 마진 분류 / probability = TRUE: 확률도 계산하게 함 (ROC에 필요)
svm_model <- svm(Depression ~ ., data = train_data, type = "C-classification",
                 kernel = kernel_type, cost = cost_value, gamma = gamma_value,
                 probability = TRUE)
summary(svm_model)

# 로지스틱과 다른 점: SVM은 predict 결과의 "속성(attr)"에 확률이 숨어 있다
# attr(..., "probabilities")로 꺼내고 [, "Yes"] 로 Yes일 확률 열만 고른다
svm_pred  <- predict(svm_model, test_data, probability = TRUE)
svm_probs <- attr(svm_pred, "probabilities")[, "Yes"]
svm_class <- factor(ifelse(svm_probs > threshold, "Yes", "No"), levels = c("No", "Yes"))

svm_cm <- confusionMatrix(svm_class, test_data$Depression, positive = "Yes")
svm_cm
svm_cm$byClass[c("Precision", "Recall", "F1")]

svm_roc <- roc(test_data$Depression, svm_probs)
plot(svm_roc)
auc(svm_roc)

# cost 값을 여러 개 넣어 AUC 비교 ("어떤 C가 가장 좋은가" 문제). 값 목록만 문제에 맞게 바꾼다
for (c_value in c(0.1, 1, 10)) {
  m <- svm(Depression ~ ., data = train_data, type = "C-classification",
           kernel = kernel_type, cost = c_value, gamma = gamma_value, probability = TRUE)
  p <- attr(predict(m, test_data, probability = TRUE), "probabilities")[, "Yes"]
  print(c(cost = c_value, AUC = as.numeric(auc(roc(test_data$Depression, p, quiet = TRUE)))))
}


# ==============================================================
# 4. 의사결정나무 (2class: A/B 분류) - CART 알고리즘, 지니계수로 불순도 계산
# 5단계: 변수 선택 -> 나무 성장 -> 가지치기 -> 타당성 평가 -> 해석 및 예측
# ("타당성 검증" 아님. "타당성 평가")
# ==============================================================

df <- read.csv("2class.csv", stringsAsFactors = TRUE)
skim(df)
df$class <- as.factor(df$class)

set.seed(123)
trainIndex <- createDataPartition(df$class, p = 0.8, list = FALSE)
train_data <- df[trainIndex, ]
test_data  <- df[-trainIndex, ]

# 나무의 하이퍼파라미터
# cp: 이만큼도 불순도를 못 줄이는 분할은 안 함 (클수록 작은 나무 = 가지치기 강함)
# maxdepth: 나무 최대 깊이 / minsplit: 노드에 이 개수 이상 있어야 더 나눔
control_params <- rpart.control(cp = 0.01, maxdepth = 5, minsplit = 10)
tree_model <- rpart(class ~ ., data = train_data, method = "class", control = control_params)
summary(tree_model)
# 노드 읽는 법: 맨 위 글자 = 예측 클래스, 가운데 숫자 = 두 번째 클래스(B)일 확률, 아래 % = 전체 중 비율
rpart.plot(tree_model)

threshold <- 0.5
# type = "prob": 클래스별 확률 표. [, "A"] 로 A일 확률만 꺼낸다
tree_probs <- predict(tree_model, test_data, type = "prob")[, "A"]
tree_class <- factor(ifelse(tree_probs > threshold, "A", "B"), levels = levels(test_data$class))

tree_cm <- confusionMatrix(tree_class, test_data$class, positive = "A")
tree_cm

tree_roc <- roc(test_data$class, tree_probs)
plot(tree_roc)
auc(tree_roc)


# ==============================================================
# 5. 응용 A: 같은 데이터에 로지스틱 / SVM / 의사결정나무 비교 (Telco: 고객 이탈 Churn)
# ==============================================================

df <- read.csv("WA_Fn-UseC_-Telco-Customer-Churn.csv", stringsAsFactors = TRUE)
skim(df)
# 고객 번호는 예측에 의미 없음
df$customerID <- NULL
# TotalCharges에 빈칸이 있어 글자로 읽힘 -> 숫자로 바꾸고 NA 행 삭제
df$TotalCharges <- as.numeric(as.character(df$TotalCharges))
df <- na.omit(df)
# SeniorCitizen은 0/1 숫자지만 실제로는 범주 -> 요소형
df$SeniorCitizen <- as.factor(df$SeniorCitizen)
df$Churn <- factor(df$Churn, levels = c("No", "Yes"))
table(df$Churn)

set.seed(123)
trainIndex <- createDataPartition(df$Churn, p = 0.8, list = FALSE)
train_data <- df[trainIndex, ]
test_data  <- df[-trainIndex, ]
threshold  <- 0.5

logit_null  <- glm(Churn ~ 1, data = train_data, family = "binomial")
logit_model <- glm(Churn ~ ., data = train_data, family = "binomial")
anova(logit_null, logit_model, test = "Chisq")
summary(logit_model)
logit_probs <- predict(logit_model, newdata = test_data, type = "response")
logit_class <- factor(ifelse(logit_probs > threshold, "Yes", "No"), levels = c("No", "Yes"))
logit_cm  <- confusionMatrix(logit_class, test_data$Churn, positive = "Yes")
logit_cm
logit_roc <- roc(test_data$Churn, logit_probs)

svm_model <- svm(Churn ~ ., data = train_data, type = "C-classification",
                 kernel = "polynomial", cost = 1, gamma = 0.1, probability = TRUE)
svm_probs <- attr(predict(svm_model, test_data, probability = TRUE), "probabilities")[, "Yes"]
svm_class <- factor(ifelse(svm_probs > threshold, "Yes", "No"), levels = c("No", "Yes"))
svm_cm  <- confusionMatrix(svm_class, test_data$Churn, positive = "Yes")
svm_cm
svm_roc <- roc(test_data$Churn, svm_probs)

control_params <- rpart.control(cp = 0.01, maxdepth = 5, minsplit = 10)
tree_model <- rpart(Churn ~ ., data = train_data, method = "class", control = control_params)
rpart.plot(tree_model)
tree_probs <- predict(tree_model, test_data, type = "prob")[, "Yes"]
tree_class <- factor(ifelse(tree_probs > threshold, "Yes", "No"), levels = c("No", "Yes"))
tree_cm  <- confusionMatrix(tree_class, test_data$Churn, positive = "Yes")
tree_cm
tree_roc <- roc(test_data$Churn, tree_probs)

# 세 모델의 정확도와 AUC를 표 하나로. AUC가 가장 큰 모델이 가장 좋은 모델
result_q1 <- data.frame(
  Model    = c("Logistic", "SVM", "Decision Tree"),
  Accuracy = round(c(logit_cm$overall["Accuracy"], svm_cm$overall["Accuracy"],
                     tree_cm$overall["Accuracy"]), 4),
  AUC      = round(c(auc(logit_roc), auc(svm_roc), auc(tree_roc)), 4)
)
result_q1

# ROC 곡선 세 개를 한 그림에 겹쳐 그리기 (add = TRUE)
plot(logit_roc, col = "red")
plot(svm_roc,   col = "blue", add = TRUE)
plot(tree_roc,  col = "darkgreen", add = TRUE)
legend("bottomright", legend = c("Logistic", "SVM", "Decision Tree"),
       col = c("red", "blue", "darkgreen"), lwd = 2)


# ==============================================================
# 6. 응용 B: 회귀분석으로 변수 선택 + Cook's D 이상치 제거 -> 남은 데이터로 의사결정나무
# (교수님: 회귀분석은 변수를 고르고 데이터를 처리하는 데 쓰고, 남은 데이터로 다른 프로세스를 돌린다)
# 5번 섹션의 train_data, test_data, control_params, tree_cm, tree_roc 를 이어서 쓴다
# ==============================================================

# "No internet service", "No phone service"를 "No"로 합친다
# 안 합치면 인터넷 관련 변수들이 서로 완전히 겹쳐서 계수가 NA가 되고 vif가 에러 난다
fix_cols <- c("MultipleLines", "OnlineSecurity", "OnlineBackup", "DeviceProtection",
              "TechSupport", "StreamingTV", "StreamingMovies")
fix_no <- function(d) {
  for (cc in fix_cols) {
    d[[cc]] <- factor(ifelse(d[[cc]] %in% c("No internet service", "No phone service"),
                             "No", as.character(d[[cc]])))
  }
  d
}
train2 <- fix_no(train_data)
test2  <- fix_no(test_data)

result_null <- glm(Churn ~ 1, data = train2, family = "binomial")
result      <- glm(Churn ~ ., data = train2, family = "binomial")
anova(result_null, result, test = "Chisq")
summary(result)
vif(result)

# 유의한 변수(p < 0.05) 이름 뽑기
# 범주형 변수는 summary에 "ContractOne year"처럼 범주별로 쪼개져 나오므로,
# model.matrix의 assign 정보로 원래 변수 이름(Contract)으로 되돌린다
pvals <- summary(result)$coefficients[, 4]
mm <- model.matrix(result)
sig_cols <- colnames(mm) %in% names(pvals)[pvals < 0.05]
sig_vars <- unique(attr(terms(result), "term.labels")[attr(mm, "assign")[sig_cols]])
sig_vars

# Cook's D가 기준(0.5)보다 큰 행을 학습 데이터에서 뺀다. 기준은 문제에서 주는 값으로
cd <- cooks.distance(result)
summary(cd)
sum(cd > 0.5)
influencePlot(result)
train_clean <- train2[cd <= 0.5, ]
nrow(train2)
nrow(train_clean)

# 유의한 변수만으로 식을 만든다: Churn ~ 변수1 + 변수2 + ...
formula_sig <- as.formula(paste("Churn ~", paste(sig_vars, collapse = " + ")))
formula_sig

tree_model2 <- rpart(formula_sig, data = train_clean, method = "class", control = control_params)
rpart.plot(tree_model2)
tree2_probs <- predict(tree_model2, test2, type = "prob")[, "Yes"]
tree2_class <- factor(ifelse(tree2_probs > threshold, "Yes", "No"), levels = c("No", "Yes"))
tree2_cm  <- confusionMatrix(tree2_class, test2$Churn, positive = "Yes")
tree2_cm
tree2_roc <- roc(test2$Churn, tree2_probs)
plot(tree2_roc)
auc(tree2_roc)

# 전체 변수 나무 vs 유의변수+이상치 제거 나무 비교
result_q2 <- data.frame(
  Model     = c("Tree (all vars)", "Tree (sig vars, CookD removed)"),
  Variables = c(ncol(train_data) - 1, length(sig_vars)),
  Accuracy  = round(c(tree_cm$overall["Accuracy"], tree2_cm$overall["Accuracy"]), 4),
  AUC       = round(c(auc(tree_roc), auc(tree2_roc)), 4)
)
result_q2
