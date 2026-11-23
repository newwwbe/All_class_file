# =========================================================
# 의사결정나무 (Decision Tree) - 다중분류 (A / B / C)
# 데이터: 데이터자료/3class.csv  (x1, x2, x3, class / 1,000행)
# 이분류 코드와 다른 곳: 7번 예측, 9번 ROC/AUC
# =========================================================

# setwd("F:/202224264_PSH/머신러닝 시험/의사결정나무")

library(caret)
library(rpart)
library(rpart.plot)
library(skimr)
library(pROC)

# 1~3. 불러오기, factor 변환, 8:2 분할
df <- read.csv("3class.csv")
skim(df)

df$class <- as.factor(df$class)

set.seed(123)
train_indices <- createDataPartition(df$class, p = 0.8, list = FALSE)
train_data <- df[train_indices, ]
test_data  <- df[-train_indices, ]

# 4~5. 하이퍼파라미터 + 모델 생성 (이분류와 동일)
control_params <- rpart.control(cp = 0.01, maxdepth = 5, minsplit = 10)
tree_model <- rpart(class ~ ., data = train_data, method = "class", control = control_params)

# 6. 모델 결과
summary(tree_model)
rpart.plot(tree_model)

# 7. 예측
#   [,1]로 자르지 않고 A, B, C 모든 확률을 받음 (행마다 확률 3개)
#   (강의자료의 "Predicted_probs"는 대문자 P 오타 -> R은 대소문자 구분이라 에러)
predicted_probs <- predict(tree_model, test_data, type = "prob")
predicted_probs

#   각 행에서 확률이 가장 큰 열의 이름(A/B/C)을 예측 클래스로
predicted_classes <- colnames(predicted_probs)[max.col(predicted_probs, ties.method = "first")]
predicted_classes <- factor(predicted_classes, levels = levels(test_data$class))
predicted_classes

# 8. 평가 - Confusion Matrix, Accuracy
confusion_matrix <- confusionMatrix(predicted_classes, test_data$class)
print(confusion_matrix)

# 9. 평가 - ROC, AUC
#   다중분류는 확률이 행렬이라 roc()가 아니라 multiclass.roc()를 써야 함
#   (클래스 쌍마다 AUC를 구해 평균낸 값, Hand & Till 방식)
roc_multi <- multiclass.roc(test_data$class, predicted_probs)
auc(roc_multi)

#   그림이 필요하면 클래스별로 "그 클래스 vs 나머지" ROC를 그림
roc_A <- roc(test_data$class == "A", predicted_probs[, "A"])
roc_B <- roc(test_data$class == "B", predicted_probs[, "B"])
roc_C <- roc(test_data$class == "C", predicted_probs[, "C"])
plot(roc_A, col = "red")
plot(roc_B, col = "blue", add = TRUE)
plot(roc_C, col = "darkgreen", add = TRUE)
legend("bottomright", legend = c("A", "B", "C"), col = c("red", "blue", "darkgreen"), lwd = 2)
