# =========================================================
# 의사결정나무 (Decision Tree) - 이분류 (A / B)
# 데이터: 데이터자료/2class.csv  (x1, x2, x3, class / 1,000행)
# 알고리즘: CART (rpart 패키지, 지니 계수 기준 분할)
# =========================================================

# 0. 작업 폴더를 csv가 있는 곳으로 지정 (본인 경로로 바꾸기)
# setwd("F:/202224264_PSH/머신러닝 시험/의사결정나무")

library(caret)       # 데이터 분할, confusionMatrix
library(rpart)       # CART 모델
library(rpart.plot)  # 트리 그림
library(skimr)       # 데이터 요약
library(pROC)        # ROC, AUC

# 1. 데이터 불러오기 + 확인
df <- read.csv("2class.csv")
skim(df)

# 2. 종속변수를 범주형(factor)으로 -> 분류나무가 됨
df$class <- as.factor(df$class)

# 3. 학습 80% / 테스트 20% 분할 (클래스 비율 유지)
set.seed(123)
train_indices <- createDataPartition(df$class, p = 0.8, list = FALSE)
train_data <- df[train_indices, ]
test_data  <- df[-train_indices, ]

# 4. 하이퍼파라미터
#   cp       : 분할할 때마다 최소 1%는 개선되어야 분할 (Complexity Parameter)
#   maxdepth : 트리 최대 깊이
#   minsplit : 노드를 나누려면 최소 10개 관측치가 있어야 함
control_params <- rpart.control(cp = 0.01, maxdepth = 5, minsplit = 10)

# 5. 모델 생성 (method = "class" -> 분류나무)
tree_model <- rpart(class ~ ., data = train_data, method = "class", control = control_params)

# 6. 모델 결과
#   CP 표: nsplit(몇 번 나눴는지), xerror(교차검증 에러, 작을수록 좋은 나눔)
#   Variable importance: 값이 클수록 분할에 많이/중요하게 쓰인 변수
#   Node 정보: 왼쪽 -> 오른쪽 순으로 각 노드에서 쓰인 변수와 분할 기준
summary(tree_model)
rpart.plot(tree_model)

# 7. 예측
#   type = "prob" -> 클래스별 확률, [,1] = 첫 번째 레벨(A)일 확률
predicted_probs <- predict(tree_model, test_data, type = "prob")[, 1]
predicted_probs

#   A일 확률이 0.5보다 크면 A, 아니면 B
predicted_classes <- ifelse(predicted_probs > 0.5, "A", "B")
predicted_classes <- factor(predicted_classes, levels = levels(test_data$class))
predicted_classes

# 8. 평가 - Confusion Matrix, Accuracy
confusion_matrix <- confusionMatrix(predicted_classes, test_data$class)
print(confusion_matrix)

# 9. 평가 - ROC Curve, AUC
#   (강의자료에는 "#ROC Curveroc_curve <- ..." 처럼 주석과 코드가 한 줄로 붙어 있어서
#    roc_curve가 안 만들어짐 -> 줄을 나눠야 함)
roc_curve <- roc(test_data$class, predicted_probs)
plot(roc_curve)
auc(roc_curve)
