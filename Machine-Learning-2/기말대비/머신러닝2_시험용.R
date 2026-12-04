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


df <- read.csv("Auto.csv", stringsAsFactors = TRUE)
skim(df)

df <- dplyr::select(df, -c(origin, name))
df$horsepower <- as.numeric(as.character(df$horsepower))
df <- na.omit(df)

result0 <- lm(mpg ~ 1, data = df)
result  <- lm(mpg ~ ., data = df)
anova(result0, result)
summary(result)
vif(result)

fit_bk <- MASS::stepAIC(result, direction = "backward", trace = FALSE)
fit_fw <- MASS::stepAIC(result0, direction = "forward", scope = formula(result), trace = FALSE)
summary(fit_bk)
summary(fit_fw)

df2 <- dplyr::select(df, -c(cylinders, displacement, horsepower, acceleration))
final <- lm(mpg ~ ., data = df2)
summary(final)
coef(final)

par(mfrow = c(2, 2))
plot(final)
par(mfrow = c(1, 1))
bptest(final)
durbinWatsonTest(final)
shapiro_test(resid(final))
vif(final)

influencePlot(final, id = list(n = 3))
cd <- cooks.distance(final)
max(cd)
which(cd > 0.5)
df3 <- df2[cd <= 0.5, ]
nrow(df2)
nrow(df3)
final2 <- lm(mpg ~ ., data = df3)
summary(final2)

set.seed(123)
idx <- sample(1:nrow(df2), size = 0.7 * nrow(df2))
train <- df2[idx, ]
test  <- df2[-idx, ]
model_tr <- lm(mpg ~ ., data = train)
pred <- predict(model_tr, newdata = test)
sqrt(mean((test$mpg - pred)^2))


df <- read.csv("UniversalBank.csv", stringsAsFactors = TRUE)
skim(df)
df$Personal.Loan <- factor(ifelse(df$Personal.Loan == 1, "yes", "no"), levels = c("no", "yes"))

set.seed(123)
trainIndex <- createDataPartition(df$Personal.Loan, p = 0.8, list = FALSE)
train_data <- df[trainIndex, ]
test_data  <- df[-trainIndex, ]

result1 <- glm(Personal.Loan ~ 1, data = train_data, family = "binomial")
result2 <- glm(Personal.Loan ~ ., data = train_data, family = "binomial")
anova(result1, result2, test = "Chisq")
summary(result2)
vif(result2)
durbinWatsonTest(result2)

train_model <- dplyr::select(train_data, -ID, -ZIP.Code, -Experience, -CD.Account)
result <- glm(Personal.Loan ~ ., data = train_model, family = "binomial")
summary(result)
vif(result)
influencePlot(result)

threshold <- 0.5
test_prob  <- predict(result, newdata = test_data, type = "response")
test_class <- factor(ifelse(test_prob > threshold, "yes", "no"), levels = c("no", "yes"))

cm <- confusionMatrix(test_class, test_data$Personal.Loan, positive = "yes")
cm
cm$byClass[c("Precision", "Recall", "F1")]

roc_curve <- roc(test_data$Personal.Loan, test_prob)
plot(roc_curve)
auc(roc_curve)

df_new    <- read.csv("UniversalBank_test.csv", stringsAsFactors = TRUE)
new_prob  <- predict(result, newdata = df_new, type = "response")
new_class <- ifelse(new_prob > threshold, "yes", "no")
head(data.frame(df_new, prob = round(new_prob, 3), Loan_pred = new_class))


df <- read.csv("Student_Depression_Dataset.csv", stringsAsFactors = TRUE)
skim(df)
df$Depression <- factor(df$Depression, levels = c("No", "Yes"))

set.seed(123)
trainIndex <- createDataPartition(df$Depression, p = 0.8, list = FALSE)
train_data <- df[trainIndex, ]
test_data  <- df[-trainIndex, ]

kernel_type <- "polynomial"
cost_value  <- 1
gamma_value <- 0.1
threshold   <- 0.5

svm_model <- svm(Depression ~ ., data = train_data, type = "C-classification",
                 kernel = kernel_type, cost = cost_value, gamma = gamma_value,
                 probability = TRUE)
summary(svm_model)

svm_pred  <- predict(svm_model, test_data, probability = TRUE)
svm_probs <- attr(svm_pred, "probabilities")[, "Yes"]
svm_class <- factor(ifelse(svm_probs > threshold, "Yes", "No"), levels = c("No", "Yes"))

svm_cm <- confusionMatrix(svm_class, test_data$Depression, positive = "Yes")
svm_cm
svm_cm$byClass[c("Precision", "Recall", "F1")]

svm_roc <- roc(test_data$Depression, svm_probs)
plot(svm_roc)
auc(svm_roc)

for (c_value in c(0.1, 1, 10)) {
  m <- svm(Depression ~ ., data = train_data, type = "C-classification",
           kernel = kernel_type, cost = c_value, gamma = gamma_value, probability = TRUE)
  p <- attr(predict(m, test_data, probability = TRUE), "probabilities")[, "Yes"]
  print(c(cost = c_value, AUC = as.numeric(auc(roc(test_data$Depression, p, quiet = TRUE)))))
}


df <- read.csv("2class.csv", stringsAsFactors = TRUE)
skim(df)
df$class <- as.factor(df$class)

set.seed(123)
trainIndex <- createDataPartition(df$class, p = 0.8, list = FALSE)
train_data <- df[trainIndex, ]
test_data  <- df[-trainIndex, ]

control_params <- rpart.control(cp = 0.01, maxdepth = 5, minsplit = 10)
tree_model <- rpart(class ~ ., data = train_data, method = "class", control = control_params)
summary(tree_model)
rpart.plot(tree_model)

threshold <- 0.5
tree_probs <- predict(tree_model, test_data, type = "prob")[, "A"]
tree_class <- factor(ifelse(tree_probs > threshold, "A", "B"), levels = levels(test_data$class))

tree_cm <- confusionMatrix(tree_class, test_data$class, positive = "A")
tree_cm

tree_roc <- roc(test_data$class, tree_probs)
plot(tree_roc)
auc(tree_roc)


df <- read.csv("WA_Fn-UseC_-Telco-Customer-Churn.csv", stringsAsFactors = TRUE)
skim(df)
df$customerID <- NULL
df$TotalCharges <- as.numeric(as.character(df$TotalCharges))
df <- na.omit(df)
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

result_q1 <- data.frame(
  Model    = c("Logistic", "SVM", "Decision Tree"),
  Accuracy = round(c(logit_cm$overall["Accuracy"], svm_cm$overall["Accuracy"],
                     tree_cm$overall["Accuracy"]), 4),
  AUC      = round(c(auc(logit_roc), auc(svm_roc), auc(tree_roc)), 4)
)
result_q1

plot(logit_roc, col = "red")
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
influencePlot(result)
train_clean <- train2[cd <= 0.5, ]
nrow(train2)
nrow(train_clean)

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

result_q2 <- data.frame(
  Model     = c("Tree (all vars)", "Tree (sig vars, CookD removed)"),
  Variables = c(ncol(train_data) - 1, length(sig_vars)),
  Accuracy  = round(c(tree_cm$overall["Accuracy"], tree2_cm$overall["Accuracy"]), 4),
  AUC       = round(c(auc(tree_roc), auc(tree2_roc)), 4)
)
result_q2
