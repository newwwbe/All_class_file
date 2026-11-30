library(caret)
library(skimr)
library(pROC)
library(e1071)
library(rpart)
library(rpart.plot)
library(car)

df <- read.csv("WA_Fn-UseC_-Telco-Customer-Churn.csv", stringsAsFactors = TRUE)
skim(df)

df$customerID <- NULL

df$TotalCharges <- as.numeric(as.character(df$TotalCharges))
sum(is.na(df$TotalCharges))

df <- na.omit(df)

df$SeniorCitizen <- as.factor(df$SeniorCitizen)

levels(df$Churn)
table(df$Churn)

set.seed(123)
train_indices <- createDataPartition(df$Churn, p = 0.8, list = FALSE)
train_data <- df[train_indices, ]
test_data  <- df[-train_indices, ]

logit_null  <- glm(Churn ~ 1, data = train_data, family = "binomial")
logit_model <- glm(Churn ~ ., data = train_data, family = "binomial")

anova(logit_null, logit_model, test = "Chisq")

summary(logit_model)

logit_probs <- predict(logit_model, newdata = test_data, type = "response")
logit_classes <- factor(ifelse(logit_probs > 0.5, "Yes", "No"), levels = c("No", "Yes"))

logit_cm <- confusionMatrix(logit_classes, test_data$Churn, positive = "Yes")
print(logit_cm)

logit_roc <- roc(test_data$Churn, logit_probs)
plot(logit_roc, main = "ROC - Logistic")
auc(logit_roc)

svm_model <- svm(Churn ~ ., data = train_data,
                 type = "C-classification",
                 kernel = "polynomial",
                 cost = 1,
                 gamma = 0.1,
                 probability = TRUE)
summary(svm_model)

svm_pred <- predict(svm_model, test_data, probability = TRUE)
svm_probs <- attr(svm_pred, "probabilities")[, "Yes"]
svm_classes <- factor(ifelse(svm_probs > 0.5, "Yes", "No"), levels = c("No", "Yes"))

svm_cm <- confusionMatrix(svm_classes, test_data$Churn, positive = "Yes")
print(svm_cm)

svm_roc <- roc(test_data$Churn, svm_probs)
plot(svm_roc, main = "ROC - SVM")
auc(svm_roc)

control_params <- rpart.control(cp = 0.01, maxdepth = 5, minsplit = 10)

tree_model <- rpart(Churn ~ ., data = train_data, method = "class", control = control_params)
summary(tree_model)
rpart.plot(tree_model)

tree_probs <- predict(tree_model, test_data, type = "prob")[, "Yes"]
tree_classes <- factor(ifelse(tree_probs > 0.5, "Yes", "No"), levels = c("No", "Yes"))

tree_cm <- confusionMatrix(tree_classes, test_data$Churn, positive = "Yes")
print(tree_cm)

tree_roc <- roc(test_data$Churn, tree_probs)
plot(tree_roc, main = "ROC - Decision Tree")
auc(tree_roc)

result_q1 <- data.frame(
  Model    = c("Logistic", "SVM", "Decision Tree"),
  Accuracy = round(c(logit_cm$overall["Accuracy"],
                     svm_cm$overall["Accuracy"],
                     tree_cm$overall["Accuracy"]), 4),
  AUC      = round(c(auc(logit_roc), auc(svm_roc), auc(tree_roc)), 4)
)
print(result_q1)

plot(logit_roc, col = "red", main = "ROC 비교")
plot(svm_roc,   col = "blue", add = TRUE)
plot(tree_roc,  col = "darkgreen", add = TRUE)
legend("bottomright", legend = c("Logistic", "SVM", "Decision Tree"),
       col = c("red", "blue", "darkgreen"), lwd = 2)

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

pvals <- summary(result)$coefficients[, 4]
mm <- model.matrix(result)
sig_cols <- colnames(mm) %in% names(pvals)[pvals < 0.05]
sig_vars <- unique(attr(terms(result), "term.labels")[attr(mm, "assign")[sig_cols]])
sig_vars

cd <- cooks.distance(result)
summary(cd)
sum(cd > 0.5)
which(cd > 0.5)
influencePlot(result)

train_clean <- train2[cd <= 0.5, ]
nrow(train2); nrow(train_clean)

formula_sig <- as.formula(paste("Churn ~", paste(sig_vars, collapse = " + ")))
formula_sig

tree_model2 <- rpart(formula_sig, data = train_clean, method = "class", control = control_params)
summary(tree_model2)
rpart.plot(tree_model2)

tree2_probs <- predict(tree_model2, test2, type = "prob")[, "Yes"]
tree2_classes <- factor(ifelse(tree2_probs > 0.5, "Yes", "No"), levels = c("No", "Yes"))

tree2_cm <- confusionMatrix(tree2_classes, test2$Churn, positive = "Yes")
print(tree2_cm)

tree2_roc <- roc(test2$Churn, tree2_probs)
plot(tree2_roc, main = "ROC - Decision Tree (유의변수 + Cook's D 제거)")
auc(tree2_roc)

result_q2 <- data.frame(
  Model    = c("Decision Tree (전체 변수)", "Decision Tree (유의변수 + Cook's D 제거)"),
  Variables = c(ncol(train_data) - 1, length(sig_vars)),
  Accuracy = round(c(tree_cm$overall["Accuracy"], tree2_cm$overall["Accuracy"]), 4),
  AUC      = round(c(auc(tree_roc), auc(tree2_roc)), 4)
)
print(result_q2)
